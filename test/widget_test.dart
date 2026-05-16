import 'package:flutter_test/flutter_test.dart';

import 'package:filesync/main.dart';

void main() {
  testWidgets('App renders with title', (WidgetTester tester) async {
    await tester.pumpWidget(const FileSyncApp());
    expect(find.text('FileSync'), findsOneWidget);
  });
}
