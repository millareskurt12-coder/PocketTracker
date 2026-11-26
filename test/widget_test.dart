import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_tracker/screens/login_screen.dart';
import 'package:pocket_tracker/screens/transaction_form_screen.dart';
import 'package:pocket_tracker/models/user.dart';

void main() {
  testWidgets('login and sign-up forms validate required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);
  });

  testWidgets('transaction form validates title and amount', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionFormScreen(
          user: AppUser(
            id: 1,
            fullName: 'Test User',
            email: 'test@example.com',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a title for this transaction.'), findsOneWidget);
    expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
  });
}
