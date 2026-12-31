import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/main.dart';

void main() {
  testWidgets('SptmApp renders the placeholder home screen', (tester) async {
    await tester.pumpWidget(const SptmApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Smart Personal Task Manager');
    expect(find.text('SPTM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
