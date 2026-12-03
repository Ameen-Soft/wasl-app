import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasl_app/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('التطبيق يعمل ويعرض شاشة وين طلبي؟', (WidgetTester tester) async {
    await tester.pumpWidget(const WaslApp());
    expect(find.text('وين طلبي؟'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
