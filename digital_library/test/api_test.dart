import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:digital_library/core/api.dart';
import 'package:digital_library/main.dart';

ApiClient _createMockApi({bool rejectDuplicateLoan = true}) {
  final mockClient = MockClient((request) async {
    final path = request.url.path;
    final method = request.method;

    if (method == 'POST' && path == '/api/auth/login') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final email = body['email'] as String?;
      if (email == 'admin@library.test') {
        return http.Response(
          jsonEncode({
            'data': {
              'user': {
                'id': 1,
                'fullName': 'Demo Administrator',
                'email': 'admin@library.test',
                'role': 'admin',
              },
              'token': {'type': 'bearer', 'value': 'oat_admin_token'},
            },
          }),
          200,
        );
      }
      if (email == 'student@library.test') {
        return http.Response(
          jsonEncode({
            'data': {
              'user': {
                'id': 2,
                'fullName': 'Demo Student',
                'email': 'student@library.test',
                'role': 'student',
              },
              'token': {'type': 'bearer', 'value': 'oat_student_token'},
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({'error': 'Correo o contraseña incorrectos'}),
        401,
      );
    }

    if (method == 'POST' && path == '/api/auth/logout') {
      return http.Response(
        jsonEncode({'message': 'Sesión cerrada correctamente'}),
        200,
      );
    }

    if (method == 'GET' && path == '/api/books') {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 1,
              'title': 'Atomic Habits',
              'author': 'James Clear',
              'externalKey': '/works/OL17930368W',
              'coverUrl': null,
              'copies': 4,
            },
            {
              'id': 2,
              'title': 'The Hobbit',
              'author': 'J.R.R. Tolkien',
              'externalKey': '/works/OL262758W',
              'coverUrl': null,
              'copies': 2,
            },
          ],
        }),
        200,
      );
    }

    if (method == 'GET' && (path == '/api/loans/me' || path == '/api/loans')) {
      return http.Response(
        jsonEncode([
          {
            'id': 10,
            'user_id': 2,
            'book_id': 2,
            'status': 'pending',
            'title': 'The Hobbit',
            'due_at': null,
            'returned_at': null,
          },
        ]),
        200,
      );
    }

    if (method == 'POST' && path == '/api/loans') {
      if (rejectDuplicateLoan) {
        return http.Response(
          jsonEncode({'message': 'Active request already exists'}),
          409,
        );
      }
      return http.Response(jsonEncode({'id': 11, 'status': 'pending'}), 201);
    }

    if (method == 'GET' && path == '/api/users') {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': 1,
              'fullName': 'Demo Administrator',
              'email': 'admin@library.test',
              'role': 'admin',
            },
            {
              'id': 2,
              'fullName': 'Demo Student',
              'email': 'student@library.test',
              'role': 'student',
            },
          ],
        }),
        200,
      );
    }

    if (method == 'GET' && path == '/api/dashboard') {
      return http.Response(
        jsonEncode({
          'books': 2,
          'users': 2,
          'loans': [
            {'status': 'pending', 'total': 1},
            {'status': 'approved', 'total': 0},
          ],
        }),
        200,
      );
    }

    return http.Response(jsonEncode({'error': 'Not found'}), 404);
  });

  return ApiClient(baseUrl: 'http://localhost:3333', client: mockClient);
}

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

    test('parses backend JSON responses and translates domain errors', () async {
      final api = _createMockApi();
      final user = await api.login(
        email: 'admin@library.test',
        password: 'DemoAdmin123!',
      );
      expect(user.role, UserRole.admin);
      expect(api.token, 'oat_admin_token');

      final books = await api.getBooks();
      expect(books, hasLength(2));
      expect(books.first.title, 'Atomic Habits');

      final stats = await api.getDashboard(totalCopies: 6);
      expect(stats.totalBooks, 2);
      expect(stats.pendingLoans, 1);

      expect(
        ApiClient.friendlyError(409, 'Active request already exists'),
        'Ya tienes una solicitud o préstamo activo para este libro.',
      );
      expect(
        ApiClient.friendlyError(409, 'No copies available'),
        'No hay copias disponibles en este momento.',
      );
    });
  });

  group('Auth & Catalog UI (API Integration)', () {
    Future<void> signIn(
      WidgetTester tester, {
      required String email,
      required String password,
    }) async {
      await tester.enterText(find.byKey(const Key('auth_email_field')), email);
      await tester.enterText(
        find.byKey(const Key('auth_password_field')),
        password,
      );
      await tester.ensureVisible(find.byKey(const Key('auth_submit_button')));
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();
    }

    testWidgets('supports login/register toggle, login, search and logout', (
      WidgetTester tester,
    ) async {
      final api = _createMockApi();
      await tester.pumpWidget(DigitalLibraryApp(api: api));

      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);
      expect(find.text('Acceso rápido con cuentas demo'), findsNothing);

      await tester.tap(find.text('Crear cuenta'));
      await tester.pump();
      expect(find.byKey(const Key('auth_name_field')), findsOneWidget);

      await tester.tap(find.text('Iniciar sesión'));
      await tester.pump();

      await signIn(
        tester,
        email: 'student@library.test',
        password: 'DemoStudent123!',
      );

      expect(api.isAuthenticated, isTrue);
      expect(find.text('Tu Biblioteca'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsWidgets);

      await tester.enterText(
        find.byKey(const Key('catalog_search_field')),
        'Hobbit',
      );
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
      await tester.pumpWidget(DigitalLibraryApp(api: _createMockApi()));

      await tester.ensureVisible(find.byKey(const Key('auth_submit_button')));
      await tester.tap(find.byKey(const Key('auth_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Ingresa tu correo electrónico y contraseña.'),
        findsOneWidget,
      );
    });

    testWidgets('student sees request loan button and duplicate API error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(DigitalLibraryApp(api: _createMockApi()));

      await signIn(
        tester,
        email: 'student@library.test',
        password: 'DemoStudent123!',
      );

      expect(find.byKey(const Key('add_book_fab')), findsNothing);
      expect(find.byKey(const Key('nav_panel')), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Atomic Habits').first);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('request_loan_button')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('request_loan_button')));
      await tester.tap(find.byKey(const Key('request_loan_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Ya tienes una solicitud o préstamo activo para este libro.'),
        findsOneWidget,
      );
    });

    testWidgets('admin sees add book button, dashboard panel and loan actions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(DigitalLibraryApp(api: _createMockApi()));

      await signIn(
        tester,
        email: 'admin@library.test',
        password: 'DemoAdmin123!',
      );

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
