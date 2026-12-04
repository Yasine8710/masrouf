import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:masrouf/app.dart';

void main() {
  testWidgets('app boots to the dashboard', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MasroufApp()));
    await tester.pumpAndSettle();
    expect(find.text('Masrouf'), findsOneWidget);
  });
}
