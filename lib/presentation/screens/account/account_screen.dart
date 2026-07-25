import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:convert';

import '../../../blocs/cart_bloc.dart';
import '../../../blocs/category_filter_cubit.dart';
import '../../../blocs/profile_bloc.dart';
import '../../../core/utils/contact_validators.dart';
import '../../../data/models/payment_method.dart';
import '../../../data/models/profile_choices.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../../data/services/pincode_service.dart';
import '../../../data/services/platform_session_manager.dart';
import '../../widgets/app_icon_tile.dart';
import '../../widgets/payment_options_editor.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/vibe_celebration.dart';

/// Everything the user told us during onboarding, editable in one place:
/// identity, vibe, contact details, delivery area, favourite category and
/// payment options — plus an avatar that can be an uploaded photo or the
/// vibe's own symbol. Changing the vibe throws a little 3-second party.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _location;
  late final TextEditingController _pincode;

  late String _sex;
  late String _tribe;
  late String _avatarEmoji;
  late String _avatarImageBase64;
  late String _categoryId;
  late Map<PaymentMethod, Set<String>> _payments;

  /// Non-null while a vibe-change celebration is playing.
  String? _celebrationTribe;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state;
    _name = TextEditingController(text: profile.name);
    _email = TextEditingController(text: profile.email);
    _phone = TextEditingController(text: profile.phoneNumber);
    _location = TextEditingController(text: profile.location);
    _pincode = TextEditingController(text: profile.pincode);
    _sex = profile.sex;
    _tribe = profile.tribe;
    _avatarEmoji = profile.avatarEmoji;
    _avatarImageBase64 = profile.avatarImageBase64;
    _categoryId = profile.preferredCategoryId;
    _payments = {
      for (final e in profile.paymentOptions.entries) e.key: {...e.value},
    };
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _location.dispose();
    _pincode.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _email.text.trim().isNotEmpty &&
      emailError(_email.text) == null &&
      _phone.text.trim().isNotEmpty &&
      phoneError(_phone.text) == null &&
      _pincode.text.trim().length == 6 &&
      pincodeError(_pincode.text) == null &&
      _payments.isNotEmpty;

  Future<void> _pickPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      // The profile lives in hydrated storage (localStorage on web), so an
      // oversized photo could blow the quota for everything else.
      if (bytes.lengthInBytes > 400 * 1024) {
        messenger.showSnackBar(const SnackBar(
          content: Text('That photo is a bit heavy — try a smaller one 🐘'),
        ));
        return;
      }
      if (!mounted) return;
      setState(() => _avatarImageBase64 = base64Encode(bytes));
    } on Exception {
      messenger.showSnackBar(const SnackBar(
        content: Text("Couldn't open the photo picker on this device."),
      ));
    }
  }

  void _onTribeSelected(String label, String emoji) {
    if (label == _tribe) return;
    setState(() {
      _tribe = label;
      // The vibe's emoji doubles as the fallback avatar, same as onboarding.
      _avatarEmoji = emoji;
      _celebrationTribe = label;
    });
  }

  void _save() {
    final old = context.read<ProfileBloc>().state;
    final updated = old.copyWith(
      name: _name.text.trim(),
      sex: _sex,
      email: _email.text.trim(),
      phoneNumber: _phone.text.trim(),
      avatarEmoji: _avatarEmoji,
      avatarImageBase64: _avatarImageBase64,
      tribe: _tribe,
      location: _location.text.trim(),
      pincode: _pincode.text.trim(),
      preferredCategoryId: _categoryId,
      paymentOptions: {
        for (final e in _payments.entries) e.key: e.value.toList(),
      },
    );
    context.read<ProfileBloc>().add(ProfileUpdated(updated));

    // A new delivery area means a new set of serviceable stores — reopen
    // the hidden sessions for exactly those, mirroring the current cart.
    if (updated.pincode != old.pincode || updated.location != old.location) {
      final manager = context.read<PlatformSessionManager>();
      manager.startSessions(
        pincode: updated.pincode,
        location: updated.location,
      );
      manager.syncCart(context.read<CartBloc>().state);
    }
    if (updated.preferredCategoryId != old.preferredCategoryId) {
      context.read<CategoryFilterCubit>().select(_categoryId);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated ✅')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Your Account')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // ── Avatar ────────────────────────────────────────────────
              Row(
                children: [
                  ProfileAvatar(
                    imageBase64: _avatarImageBase64,
                    emoji: _avatarEmoji,
                    size: 88,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _pickPhoto,
                              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                              label: const Text('Upload photo'),
                            ),
                            if (_avatarImageBase64.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () =>
                                    setState(() => _avatarImageBase64 = ''),
                                icon: const Icon(Icons.face_retouching_natural, size: 18),
                                label: const Text('Use vibe symbol'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _avatarImageBase64.isEmpty
                              ? 'Showing your vibe symbol — upload a photo any time.'
                              : 'Photo stays on this device only.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Identity ──────────────────────────────────────────────
              Text('About you', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Your name'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Text('How do you identify?', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: sexChoices.map((choice) {
                  final (label, emoji) = choice;
                  return ChoiceChip(
                    avatar: Text(emoji, style: const TextStyle(fontSize: 16)),
                    label: Text(label),
                    selected: label == _sex,
                    onSelected: (_) => setState(() => _sex = label),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Your vibe', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                'Change it any time — every vibe deserves great deals.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: tribeChoices.map((choice) {
                  final (label, emoji) = choice;
                  return ChoiceChip(
                    avatar: Text(emoji, style: const TextStyle(fontSize: 18)),
                    label: Text(label),
                    selected: label == _tribe,
                    onSelected: (_) => _onTribeSelected(label, emoji),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ── Contact ───────────────────────────────────────────────
              Text('Contact details', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Kept only in our records — never shared with the stores.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email (required)',
                  prefixIcon: const Icon(Icons.alternate_email),
                  errorText: emailError(_email.text),
                  errorMaxLines: 3,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone number (required)',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: phoneError(_phone.text),
                  errorMaxLines: 3,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // ── Delivery area ─────────────────────────────────────────
              Text('Delivery area', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Store coverage re-checks automatically after you save.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pincode,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'PIN code',
                  counterText: '',
                  prefixIcon: const Icon(Icons.pin_drop_outlined),
                  errorText: pincodeError(_pincode.text),
                  errorMaxLines: 3,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _location,
                decoration: const InputDecoration(
                  labelText: 'Locality',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // ── Favourite category ────────────────────────────────────
              Text('Usually stocking up on', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: catalog.categories.map((category) {
                  return ChoiceChip(
                    avatar: AppIconTile(
                      icon: category.icon,
                      color: category.color,
                      size: 26,
                    ),
                    label: Text(category.name),
                    selected: category.id == _categoryId,
                    onSelected: (_) => setState(() => _categoryId = category.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ── Payment options ───────────────────────────────────────
              Text('Payment options', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Used only to match offers to what you can pay with.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              PaymentOptionsEditor(
                payments: _payments,
                onChanged: (next) => setState(() => _payments = next),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _valid ? _save : null,
                  child: const Text('Save changes'),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),

          // Vibe-change celebration rides on top, taps pass through.
          if (_celebrationTribe != null)
            VibeCelebration(
              key: ValueKey(_celebrationTribe),
              tribe: _celebrationTribe!,
              onDone: () {
                if (mounted) setState(() => _celebrationTribe = null);
              },
            ),
        ],
      ),
    );
  }
}
