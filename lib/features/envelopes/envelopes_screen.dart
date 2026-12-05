import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/icon_well.dart';
import '../../core/widgets/sheet.dart';

import '../../core/ids.dart';
import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/amount_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transactions/transactions_store.dart';
import 'envelopes_store.dart';

/// Cash envelopes with what is left in each. Tap one to rename it, change
/// the cash in it, or delete it.
class EnvelopesScreen extends ConsumerWidget {
  const EnvelopesScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, Envelope? e) async {
    final result = await showDialog<_Result>(
      context: context,
      builder: (_) => _EnvelopeDialog(e),
    );
    if (result == null) return; // cancelled
    final store = ref.read(envelopesProvider.notifier);
    if (result.delete) return store.delete(e!.id);
    await store.save(
      Envelope(
        id: e?.id ?? newId(),
        name: result.name,
        millimes: result.millimes,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final all = ref.watch(transactionsProvider).value ?? const [];
    final envelopes = ref.watch(envelopesProvider).value ?? const [];
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.envelopes)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addEnvelope,
        onPressed: () => _edit(context, ref, null),
        child: const Icon(Icons.add),
      ),
      body: Sheet(
        child: envelopes.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l.noEnvelopes, textAlign: TextAlign.center),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88), // clear of the FAB
                children: [
                  for (final e in envelopes)
                    Builder(
                      builder: (context) {
                        final left = envelopeLeft(e, all);
                        return ListTile(
                          leading: const IconWell(Icons.payments_outlined),
                          title: Text(e.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.xs),
                              LinearProgressIndicator(
                                value: e.millimes == 0
                                    ? 0
                                    : (left / e.millimes)
                                          .clamp(0, 1)
                                          .toDouble(),
                                color: left < 0 ? scheme.error : null,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l.envelopeLeftOf(
                                  formatAmount(left, lang),
                                  formatAmount(e.millimes, lang),
                                ),
                              ),
                            ],
                          ),
                          trailing: AmountText(left), // red below zero
                          onTap: () => _edit(context, ref, e),
                        );
                      },
                    ),
                ],
              ),
      ),
    );
  }
}

class _Result {
  const _Result(this.name, this.millimes, {this.delete = false});

  final String name;
  final int millimes;
  final bool delete;
}

/// Asks for a name and the cash in the envelope.
class _EnvelopeDialog extends StatefulWidget {
  const _EnvelopeDialog(this.current);

  final Envelope? current;

  @override
  State<_EnvelopeDialog> createState() => _EnvelopeDialogState();
}

class _EnvelopeDialogState extends State<_EnvelopeDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.current?.name);
  late final _amount = TextEditingController(
    text: widget.current == null
        ? ''
        : (widget.current!.millimes / 1000).toString().replaceFirst(
            RegExp(r'\.0$'),
            '',
          ),
  );

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context)
        .pop(_Result(_name.text.trim(), parseMillimes(_amount.text)!));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.current == null ? l.addEnvelope : l.editEnvelope),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l.envelopeName,
                hintText: l.envelopeNameHint,
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l.envelopeNameRequired : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _amount,
              decoration: InputDecoration(
                labelText: l.envelopeCash,
                suffixText: appCurrency,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) =>
                  (parseMillimes(v ?? '') ?? 0) > 0 ? null : l.amountInvalid,
            ),
          ],
        ),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(const _Result('', 0, delete: true)),
            child: Text(l.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
