// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:shared_preferences/shared_preferences.dart';



import 'package:mockito/mockito.dart';
import 'package:nuuance/presentation/providers/app_model.dart';

class MockAppModel extends Mock implements AppModel {
  @override
  bool get isLoading => false;
  @override
  bool get isUserOnboarded => false;
  @override
  bool get hasCompletedQCM => false;
  @override
  bool get hasCompletedCompatibilityCheck => false;
  @override
  bool get showAnalysisResult => false;

  @override
  void completeOnboarding() { /* Do nothing for test */ }
}

void main() {
  SharedPreferences.setMockInitialValues({}); // Mock SharedPreferences for tests
  /*
  testWidgets('Nuuance app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    final mockAppModel = MockAppModel();


    await tester.pumpWidget(
      ChangeNotifierProvider<AppModel>.value(
        value: mockAppModel,
        child: const NuuanceApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify that our app title is displayed
    // Verify that the 'Nuuance' text is displayed on the splash screen.
    expect(find.text('Bienvenue chez Nuuance !'), findsOneWidget);
  });
  */
}
