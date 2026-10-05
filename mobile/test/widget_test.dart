import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('WasteAIApp initial load smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WasteAIApp());

    // Verify that the title appears
    expect(find.text('WasteAI Mobile'), findsOneWidget);
  });
}
