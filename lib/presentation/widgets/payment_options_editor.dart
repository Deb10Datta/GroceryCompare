import 'package:flutter/material.dart';

import '../../data/models/payment_method.dart';

/// The payment-methods form shared by onboarding and the account screen:
/// tick the methods you have, then the providers (UPI apps, banks, card
/// issuers…) under each. Emits a fresh copy of the whole map on every
/// change so parents can just replace their state.
class PaymentOptionsEditor extends StatelessWidget {
  const PaymentOptionsEditor({
    super.key,
    required this.payments,
    required this.onChanged,
  });

  final Map<PaymentMethod, Set<String>> payments;
  final ValueChanged<Map<PaymentMethod, Set<String>>> onChanged;

  Map<PaymentMethod, Set<String>> _copy() =>
      {for (final e in payments.entries) e.key: {...e.value}};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final method in PaymentMethod.values) _buildTile(context, method),
      ],
    );
  }

  Widget _buildTile(BuildContext context, PaymentMethod method) {
    final selected = payments.containsKey(method);
    final chosenProviders = payments[method] ?? const <String>{};

    return Card(
      child: Column(
        children: [
          CheckboxListTile(
            value: selected,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('${method.emoji}  ${method.label}'),
            onChanged: (checked) {
              final next = _copy();
              checked == true ? next[method] = <String>{} : next.remove(method);
              onChanged(next);
            },
          ),
          if (selected && method.providers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.providerPrompt,
                      style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: method.providers.map((provider) {
                      return FilterChip(
                        label: Text(provider),
                        selected: chosenProviders.contains(provider),
                        onSelected: (picked) {
                          final next = _copy();
                          picked
                              ? next[method]!.add(provider)
                              : next[method]!.remove(provider);
                          onChanged(next);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
