// This is a basic Flutter widget test for HeyFriend.
import 'package:flutter_test/flutter_test.dart';
import 'package:heyfriend/main.dart';

void main() {
  testWidgets('App renders setup dashboard', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HeyFriendApp(
      isAppInitialized: false,
      isSupabaseInitialized: false,
      isGroqConfigured: false,
      isGeminiConfigured: false,
      isElevenLabsConfigured: false,
      initErrorMessage: 'Test Error',
      supabaseUrl: '',
    ));

    // Verify that the title 'HeyFriend' is displayed.
    expect(find.text('HeyFriend'), findsOneWidget);

    // Verify that system setup status is shown.
    expect(find.text('PHASE 1: SYSTEM SETUP STATUS'), findsOneWidget);
    expect(find.text('Supabase Not Configured'), findsOneWidget);
  });
}
