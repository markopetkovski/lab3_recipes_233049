import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:recipes_app/widgets/search_field.dart';

void main() {
  testWidgets('Полето за пребарување го прикажува текстот', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchField(hint: 'Пребарај категорија...', onChanged: (_) {}),
        ),
      ),
    );

    expect(find.text('Пребарај категорија...'), findsOneWidget);
  });
}
