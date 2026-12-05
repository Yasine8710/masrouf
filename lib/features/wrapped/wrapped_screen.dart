import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sheet.dart';

import 'package:share_plus/share_plus.dart';

import '../../core/money.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transactions/categories.dart';
import '../transactions/transactions_store.dart';
import 'wrapped.dart';

/// Swipeable recap of this month; the visible page can be shared as an image.
class WrappedScreen extends ConsumerStatefulWidget {
  const WrappedScreen({super.key});

  @override
  ConsumerState<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends ConsumerState<WrappedScreen> {
  final _boundaries = <int, GlobalKey>{};
  int _page = 0;

  Future<void> _share() async {
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size; // iPad needs it
    final boundary =
        _boundaries[_page]!.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes!.buffer.asUint8List(), mimeType: 'image/png'),
        ],
        fileNameOverrides: ['masrouf.png'],
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final w = wrap(
      ref.watch(transactionsProvider).value ?? const [],
      DateTime.now(),
    );
    String money(int m) => formatAmount(m, lang);
    final pages = <(String, String)>[
      if (w.topCategory case final top?)
        (
          l.wrappedTopCategory,
          '${categoryLabel(l, top)}\n${money(w.topCategoryMillimes)}',
        ),
      if (w.biggest case final b?)
        (
          l.wrappedBiggest,
          '${categoryLabel(l, b.category)}\n${money(b.millimes)}',
        ),
      (l.wrappedSaved, money(w.saved)),
      (l.wrappedQuietDays, '${w.daysWithoutSpending}'),
      (l.wrappedEntries, '${w.entries}'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.wrapped),
        actions: [
          if (w.entries > 0)
            IconButton(
              tooltip: l.share,
              icon: const Icon(Icons.share_outlined),
              onPressed: _share,
            ),
        ],
      ),
      body: Sheet(
        child: w.entries == 0
            ? Center(child: Text(l.noTransactions))
            : PageView.builder(
                itemCount: pages.length,
                onPageChanged: (i) => _page = i,
                itemBuilder: (context, i) => RepaintBoundary(
                  key: _boundaries.putIfAbsent(i, GlobalKey.new),
                  child: ColoredBox(
                    color: theme.colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            pages[i].$1,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            pages[i].$2,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displaySmall,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(l.appTitle, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
