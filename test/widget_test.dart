import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leafdoc/data/scan_store.dart';
import 'package:leafdoc/main.dart';

void main() {
  setUp(() => ScanStore.instance.reset());

  testWidgets('starts on Home and opens Detail, Edit and back', (tester) async {
    await tester.pumpWidget(const LeafDocApp());

    expect(find.text('LeafDoc'), findsOneWidget);
    expect(find.text('Tomato - Early Blight'), findsOneWidget);

    await tester.tap(find.text('Tomato - Early Blight'));
    await tester.pumpAndSettle();

    expect(find.text('Scan Detail'), findsOneWidget);

    final editButton = find.text('Edit note / crop');

    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.text('Edit Scan'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Scan Detail'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Sort: Newest first'), findsOneWidget);
  });

  testWidgets('empty crop name shows an error', (tester) async {
    await tester.pumpWidget(const LeafDocApp());

    await tester.tap(find.text('Tomato - Early Blight'));
    await tester.pumpAndSettle();

    final editButton = find.text('Edit note / crop');

    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    final cropField = find.byType(TextField).first;

    await tester.ensureVisible(cropField);
    await tester.enterText(cropField, '');

    final saveButton = find.text('Save');

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Crop name is required.'), findsOneWidget);
  });

  testWidgets('tabs switch between Home, Stats and Settings', (tester) async {
    await tester.pumpWidget(const LeafDocApp());

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();

    expect(find.text('TOTAL SCANS'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Confidence threshold'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Sort: Newest first'), findsOneWidget);
  });

  testWidgets('Scan screen displays camera and gallery controls',
      (tester) async {
    await tester.pumpWidget(const LeafDocApp());

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(find.text('Scan Leaf'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);

    // No image is selected, so Analyze should not appear yet.
    expect(find.text('Analyze Leaf'), findsNothing);
  });
}
