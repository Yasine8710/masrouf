import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';

const shareChannel = MethodChannel('masrouf/share');

/// Opens a new transaction, with the message as its note, when text is shared
/// to the app. Nothing is saved until the user confirms the form.
// shortcut: no parsing of amount, merchant or date until we have real bank,
// D17 and Flouci messages (#18).
class ShareListener extends ConsumerStatefulWidget {
  const ShareListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShareListener> createState() => _ShareListenerState();
}

class _ShareListenerState extends ConsumerState<ShareListener> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _take);
    WidgetsBinding.instance.addPostFrameCallback((_) => _take());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _take() async {
    String? text;
    try {
      text = await shareChannel.invokeMethod<String>('take');
    } on MissingPluginException {
      return; // iOS and tests have no share channel
    }
    if (!mounted || text == null || text.trim().isEmpty) return;
    ref.read(routerProvider).push('/transactions/new', extra: text.trim());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
