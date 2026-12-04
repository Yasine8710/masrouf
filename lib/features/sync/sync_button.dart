import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'sync.dart';

/// Cloud icon for the app bar: tap to see the sync status and retry.
class SyncButton extends ConsumerWidget {
  const SyncButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(syncProvider).value;
    if (s == null) return const SizedBox.shrink();
    final (icon, message) = !s.online
        ? (Icons.cloud_off_outlined, l.syncLocalOnly)
        : s.pending > 0
        ? (Icons.cloud_upload_outlined, l.syncPending(s.pending))
        : (Icons.cloud_done_outlined, l.syncDone);
    return IconButton(
      tooltip: message,
      icon: Icon(icon),
      onPressed: () {
        ref.read(syncProvider.notifier).sync();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
    );
  }
}
