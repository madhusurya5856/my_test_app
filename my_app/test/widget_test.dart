import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:my_app/providers/task_provider.dart';
import 'package:my_app/providers/theme_provider.dart';
import 'package:my_app/screens/login_screen.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('App starts with LoginScreen', (WidgetTester tester) async {
    // Wrap TaskFlowApp with required providers (skip DB init for tests)
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => TaskProvider()),
        ],
        child: const TaskFlowApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify that the login screen is displayed
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('TASKFLOW PRO'), findsOneWidget);
  });
}
