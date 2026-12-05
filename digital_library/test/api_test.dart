import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digital_library/core/api.dart';
import 'package:digital_library/main.dart';

void main() {
  group('ApiClient', () {
    test('uses configurable defaultBaseUrl and strips trailing slashes', () {
      final defaultClient = ApiClient();
      expect(defaultClient.baseUrl, isNotEmpty);
      expect(defaultClient.isAuthenticated, isFalse);

      final customClient = ApiClient(baseUrl: 'http://10.0.2.2:3333/');
      expect(customClient.baseUrl, 'http://10.0.2.2:3333');
      expect(
        customClient.buildUri('/api/books', {'q': 'hobbit'}).toString(),
        'http://10.0.2.2:3333/api/books?q=hobbit',
      );
    });

    test('stores token in memory and attaches Bearer header', () {
      final api = ApiClient();
      expect(api.buildHeaders().containsKey('Authorization'), isFalse);

      api.setToken('oat_demo_token_123');
      expect(api.isAuthenticated, isTrue);
      expect(api.token, 'oat_demo_token_123');
      expect(api.buildHeaders()['Authorization'], 'Bearer oat_demo_token_123');

      api.clearToken();
      expect(api.isAuthenticated, isFalse);
      expect(api.buildHeaders().containsKey('Authorization'), isFalse);
    });

    test('returns readable Spanish error messages for HTTP status codes', () {
      expect(ApiClient.friendlyError(401), contains('sesión'));
      expect(ApiClient.friendlyError(403), contains('permisos'));
      expect(ApiClient.friendlyError(409), contains('Conflicto'));
      expect(
        ApiClient.friendlyError(422, 'Campo requerido'),
        'Campo requerido',
      );
      expect(ApiClient.friendlyError(503), contains('proveedor externo'));
    });
  });

  group('MockLibraryStore', () {
    test('calculates available copies and prevents duplicate loan requests', () {
      final store = MockLibraryStore();
      final student = store.login(
        email: 'student@library.test',
        password: 'DemoStudent123!',
      );
      final cleanArch = store.books.firstWhere(
        (b) => b.title == 'Clean Architecture',
      );

      final initialAvailable = store.availableCopies(cleanArch);
      expect(initialAvailable, 3);

      final loan = store.requestLoan(user: student, book: cleanArch);
      expect(loan.status, LoanStatus.pending);

      expect(
        () => store.requestLoan(user: student, book: cleanArch),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('Auth & Catalog UI', () {
    testWidgets('supports login/register toggle, demo login, search and logout', (
      WidgetTester tester,
    ) async {
      final api = ApiClient();
      await tester.pumpWidget(DigitalLibraryApp(api: api));

      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);

      await tester.tap(find.text('Crear cuenta'));
      await tester.pump();
      expect(find.byKey(const Key('auth_name_field')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('demo_student_button')));
      await tester.tap(find.byKey(const Key('demo_student_button')));
      await tester.pumpAndSettle();

      expect(api.isAuthenticated, isTrue);
      expect(find.text('Tu Biblioteca'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'Hobbit');
      await tester.pump();
      expect(find.text('The Hobbit'), findsWidgets);
      expect(find.text('Atomic Habits'), findsNothing);

      await tester.tap(find.byKey(const Key('nav_account')));
      await tester.pumpAndSettle();
      expect(find.text('Demo Student'), findsOneWidget);

      await tester.tap(find.byKey(const Key('logout_button')));
      await tester.pumpAndSettle();
      expect(api.isAuthenticated, isFalse);
      expect(find.byKey(const Key('auth_submit_button')), findsOneWidget);
    });

    testWidgets('shows readable error on invalid login', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const DigitalLibraryApp());

      await tester.ensureVisible(find.byKey(const Key('auth_submit_button')));
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pump();

      expect(
        find.text('Ingresa tu correo electrónico y contraseña.'),
        findsOneWidget,
      );
    });

    testWidgets('student sees request loan button and no admin controls', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const DigitalLibraryApp());

      await tester.ensureVisible(find.byKey(const Key('demo_student_button')));
      await tester.tap(find.byKey(const Key('demo_student_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('add_book_fab')), findsNothing);
      expect(find.byKey(const Key('nav_panel')), findsNothing);

      // Atomic Habits already has an approved loan for Demo Student -> triggers readable duplicate error
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Atomic Habits').first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('request_loan_button')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('request_loan_button')));
      await tester.tap(find.byKey(const Key('request_loan_button')));
      await tester.pump();

      expect(
        find.text('Ya tienes una solicitud o préstamo activo para este libro.'),
        findsOneWidget,
      );
    });

    testWidgets('admin sees add book button, dashboard panel and loan actions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const DigitalLibraryApp());

      await tester.ensureVisible(find.byKey(const Key('demo_admin_button')));
      await tester.tap(find.byKey(const Key('demo_admin_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('add_book_fab')), findsOneWidget);
      expect(find.byKey(const Key('nav_panel')), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_panel')));
      await tester.pumpAndSettle();
      expect(find.text('Panel Administrativo'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Demo Administrator'), 200);
      expect(find.text('Demo Administrator'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_loans')));
      await tester.pumpAndSettle();
      expect(find.text('Gestión de préstamos'), findsOneWidget);
      expect(find.text('Aprobar'), findsWidgets);
    });
  });
}
