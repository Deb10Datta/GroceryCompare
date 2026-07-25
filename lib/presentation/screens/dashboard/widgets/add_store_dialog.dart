import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/custom_platforms_cubit.dart';
import '../../../../data/models/custom_platform.dart';

/// Two-step "add a store by hand": a small form, then an explicit
/// confirmation spelling out that the store carries no prices. Nothing is
/// persisted until the user confirms.
Future<void> showAddStoreDialog(BuildContext context) async {
  final cubit = context.read<CustomPlatformsCubit>();
  final messenger = ScaffoldMessenger.of(context);

  final draft = await showDialog<_StoreDraft>(
    context: context,
    builder: (_) => const _AddStoreForm(),
  );
  if (draft == null) return;

  final existing = cubit.state
      .any((p) => p.name.trim().toLowerCase() == draft.name.toLowerCase());
  if (existing) {
    messenger.showSnackBar(
      SnackBar(content: Text('${draft.name} is already on your list.')),
    );
    return;
  }

  if (!context.mounted) return;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Add this store?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            draft.name,
            style: Theme.of(dialogContext)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (draft.websiteUrl.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              draft.websiteUrl,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            "We hold no prices for this store, so it won't be scored against "
            'the others in your cart. It will show up in the comparison with '
            'a note to check it yourself.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Add store'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;
  cubit.add(CustomPlatform.create(
    name: draft.name,
    websiteUrl: draft.websiteUrl,
  ));
  messenger.showSnackBar(
    SnackBar(content: Text('${draft.name} added to your store list.')),
  );
}

class _StoreDraft {
  const _StoreDraft({required this.name, required this.websiteUrl});
  final String name;
  final String websiteUrl;
}

class _AddStoreForm extends StatefulWidget {
  const _AddStoreForm();

  @override
  State<_AddStoreForm> createState() => _AddStoreFormState();
}

class _AddStoreFormState extends State<_AddStoreForm> {
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  String? _urlError;

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final rawUrl = _urlController.text.trim();
    final normalized = normalizeStoreUrl(rawUrl);
    // Reject anything we can't turn into a plain http(s) address rather than
    // storing a string we'd later hand to the browser unchecked.
    if (rawUrl.isNotEmpty && normalized.isEmpty) {
      setState(() => _urlError = "That doesn't look like a website address.");
      return;
    }
    Navigator.of(context).pop(_StoreDraft(name: name, websiteUrl: normalized));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a grocery store'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Know a store that delivers to you but isn't listed? Add it here.",
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Store name',
              hintText: 'DMart Ready',
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: 'Website (optional)',
              hintText: 'dmart.in',
              errorText: _urlError,
            ),
            onChanged: (_) {
              if (_urlError != null) setState(() => _urlError = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Text(
            manualCheckMessage,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _nameController.text.trim().isEmpty ? null : _submit,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
