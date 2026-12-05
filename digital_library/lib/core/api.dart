import 'package:http/http.dart' as http;

/// Excepción controlada para respuestas HTTP o validaciones de dominio.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Cliente HTTP con token en memoria y URL base configurable por entorno.
class ApiClient {
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3333',
  );

  final String baseUrl;
  final http.Client client;
  String? _token;

  ApiClient({String? baseUrl, http.Client? client})
    : baseUrl = (baseUrl ?? defaultBaseUrl).replaceAll(RegExp(r'/+$'), ''),
      client = client ?? http.Client();

  String? get token => _token;

  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  void setToken(String? value) {
    final trimmed = value?.trim();
    _token = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  void clearToken() {
    _token = null;
  }

  Map<String, String> buildHeaders({bool jsonBody = true}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (isAuthenticated) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  static String friendlyError(int statusCode, [String? serverMessage]) {
    final detail = serverMessage?.trim();
    switch (statusCode) {
      case 400:
        return detail != null && detail.isNotEmpty
            ? detail
            : 'La solicitud contiene datos inválidos.';
      case 401:
        return 'Tu sesión expiró o las credenciales no son válidas.';
      case 403:
        return 'No tienes permisos para realizar esta acción.';
      case 404:
        return 'No encontramos el recurso solicitado.';
      case 409:
        return detail != null && detail.isNotEmpty
            ? detail
            : 'Conflicto: la operación ya existe o no hay copias disponibles.';
      case 422:
        return detail != null && detail.isNotEmpty
            ? detail
            : 'Revisa los campos ingresados e inténtalo de nuevo.';
      case 503:
        return 'El proveedor externo de libros no está disponible en este momento.';
      default:
        if (detail != null && detail.isNotEmpty) {
          return detail;
        }
        return 'Ocurrió un error inesperado (código $statusCode).';
    }
  }
}

enum UserRole { student, admin }

enum LoanStatus { pending, approved, rejected, returned }

class LibraryUser {
  final int id;
  final String fullName;
  final String email;
  final UserRole role;

  const LibraryUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  String get roleLabel =>
      role == UserRole.admin ? 'Administrador' : 'Estudiante';

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class LibraryBook {
  final int id;
  final String title;
  final String author;
  final String? externalKey;
  final String? coverUrl;
  final int copies;
  final String category;

  const LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    this.externalKey,
    this.coverUrl,
    required this.copies,
    this.category = 'General',
  });

  LibraryBook copyWith({
    int? id,
    String? title,
    String? author,
    String? externalKey,
    String? coverUrl,
    int? copies,
    String? category,
  }) {
    return LibraryBook(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      externalKey: externalKey ?? this.externalKey,
      coverUrl: coverUrl ?? this.coverUrl,
      copies: copies ?? this.copies,
      category: category ?? this.category,
    );
  }
}

class ExternalBookResult {
  final String externalKey;
  final String title;
  final String author;
  final int? firstPublishYear;
  final String? coverUrl;

  const ExternalBookResult({
    required this.externalKey,
    required this.title,
    required this.author,
    this.firstPublishYear,
    this.coverUrl,
  });
}

class LibraryLoan {
  final int id;
  final int userId;
  final int bookId;
  final LoanStatus status;
  final DateTime? dueAt;
  final DateTime? returnedAt;
  final DateTime createdAt;

  const LibraryLoan({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.status,
    this.dueAt,
    this.returnedAt,
    required this.createdAt,
  });

  LibraryLoan copyWith({
    LoanStatus? status,
    DateTime? dueAt,
    DateTime? returnedAt,
  }) {
    return LibraryLoan(
      id: id,
      userId: userId,
      bookId: bookId,
      status: status ?? this.status,
      dueAt: dueAt ?? this.dueAt,
      returnedAt: returnedAt ?? this.returnedAt,
      createdAt: createdAt,
    );
  }
}

class DashboardStats {
  final int totalBooks;
  final int totalCopies;
  final int activeLoans;
  final int pendingLoans;
  final int totalUsers;

  const DashboardStats({
    required this.totalBooks,
    required this.totalCopies,
    required this.activeLoans,
    required this.pendingLoans,
    required this.totalUsers,
  });
}

/// Almacén local en memoria con datos semilla basados en el backend AdonisJS.
class MockLibraryStore {
  final List<LibraryUser> _users;
  final Map<String, String> _passwords;
  final List<LibraryBook> _books;
  final List<LibraryLoan> _loans;
  final List<ExternalBookResult> _externalCatalog;
  int _nextUserId;
  int _nextBookId;
  int _nextLoanId;

  MockLibraryStore()
    : _users = [
        const LibraryUser(
          id: 1,
          fullName: 'Demo Administrator',
          email: 'admin@library.test',
          role: UserRole.admin,
        ),
        const LibraryUser(
          id: 2,
          fullName: 'Demo Student',
          email: 'student@library.test',
          role: UserRole.student,
        ),
        const LibraryUser(
          id: 3,
          fullName: 'Sofía Ramírez',
          email: 'sofia.ramirez@library.test',
          role: UserRole.student,
        ),
        const LibraryUser(
          id: 4,
          fullName: 'Mateo Hernández',
          email: 'mateo.hernandez@library.test',
          role: UserRole.student,
        ),
      ],
      _passwords = {
        'admin@library.test': 'DemoAdmin123!',
        'student@library.test': 'DemoStudent123!',
        'sofia.ramirez@library.test': 'DemoStudent123!',
        'mateo.hernandez@library.test': 'DemoStudent123!',
      },
      _books = [
        const LibraryBook(
          id: 1,
          title: 'Atomic Habits',
          author: 'James Clear',
          externalKey: '/works/OL17930368W',
          coverUrl: 'https://covers.openlibrary.org/b/id/14548063-M.jpg',
          copies: 4,
          category: 'Productividad',
        ),
        const LibraryBook(
          id: 2,
          title: 'Clean Architecture',
          author: 'Robert C. Martin',
          externalKey: '/works/OL19684439W',
          coverUrl: 'https://covers.openlibrary.org/b/id/8312151-M.jpg',
          copies: 3,
          category: 'Ingeniería',
        ),
        const LibraryBook(
          id: 3,
          title: 'The Hobbit',
          author: 'J.R.R. Tolkien',
          externalKey: '/works/OL262758W',
          coverUrl: 'https://covers.openlibrary.org/b/id/8406786-M.jpg',
          copies: 2,
          category: 'Fantasía',
        ),
        const LibraryBook(
          id: 4,
          title: 'The Design of Everyday Things',
          author: 'Don Norman',
          externalKey: '/works/OL1519231W',
          coverUrl: 'https://covers.openlibrary.org/b/id/8231990-M.jpg',
          copies: 1,
          category: 'Diseño',
        ),
        const LibraryBook(
          id: 5,
          title: 'Deep Work',
          author: 'Cal Newport',
          externalKey: '/works/OL17352668W',
          coverUrl: 'https://covers.openlibrary.org/b/id/8259442-M.jpg',
          copies: 2,
          category: 'Productividad',
        ),
        const LibraryBook(
          id: 6,
          title: 'Refactoring',
          author: 'Martin Fowler',
          externalKey: '/works/OL2634572W',
          coverUrl: 'https://covers.openlibrary.org/b/id/8228691-M.jpg',
          copies: 0,
          category: 'Ingeniería',
        ),
      ],
      _loans = [
        LibraryLoan(
          id: 1,
          userId: 2,
          bookId: 1,
          status: LoanStatus.approved,
          dueAt: DateTime(2026, 12, 18),
          createdAt: DateTime(2026, 12, 1),
        ),
        LibraryLoan(
          id: 2,
          userId: 2,
          bookId: 3,
          status: LoanStatus.pending,
          createdAt: DateTime(2026, 12, 3),
        ),
        LibraryLoan(
          id: 3,
          userId: 2,
          bookId: 5,
          status: LoanStatus.returned,
          dueAt: DateTime(2026, 11, 25),
          returnedAt: DateTime(2026, 11, 24),
          createdAt: DateTime(2026, 11, 10),
        ),
        LibraryLoan(
          id: 4,
          userId: 3,
          bookId: 4,
          status: LoanStatus.approved,
          dueAt: DateTime(2026, 12, 14),
          createdAt: DateTime(2026, 11, 29),
        ),
        LibraryLoan(
          id: 5,
          userId: 4,
          bookId: 2,
          status: LoanStatus.rejected,
          createdAt: DateTime(2026, 11, 28),
        ),
      ],
      _externalCatalog = const [
        ExternalBookResult(
          externalKey: '/works/OL27448W',
          title: 'The Lord of the Rings',
          author: 'J.R.R. Tolkien',
          firstPublishYear: 1954,
          coverUrl: 'https://covers.openlibrary.org/b/id/14625765-M.jpg',
        ),
        ExternalBookResult(
          externalKey: '/works/OL5735363W',
          title: 'The Pragmatic Programmer',
          author: 'Andrew Hunt, David Thomas',
          firstPublishYear: 1999,
          coverUrl: 'https://covers.openlibrary.org/b/id/10142524-M.jpg',
        ),
        ExternalBookResult(
          externalKey: '/works/OL15435473W',
          title: 'Design Patterns',
          author: 'Erich Gamma',
          firstPublishYear: 1994,
          coverUrl: 'https://covers.openlibrary.org/b/id/8235081-M.jpg',
        ),
        ExternalBookResult(
          externalKey: '/works/OL262758W',
          title: 'The Hobbit',
          author: 'J.R.R. Tolkien',
          firstPublishYear: 1937,
          coverUrl: 'https://covers.openlibrary.org/b/id/8406786-M.jpg',
        ),
        ExternalBookResult(
          externalKey: '/works/OL19684439W',
          title: 'Clean Architecture',
          author: 'Robert C. Martin',
          firstPublishYear: 2017,
          coverUrl: 'https://covers.openlibrary.org/b/id/8312151-M.jpg',
        ),
        ExternalBookResult(
          externalKey: '/works/OL17930368W',
          title: 'Atomic Habits',
          author: 'James Clear',
          firstPublishYear: 2018,
          coverUrl: 'https://covers.openlibrary.org/b/id/14548063-M.jpg',
        ),
      ],
      _nextUserId = 5,
      _nextBookId = 7,
      _nextLoanId = 6;

  List<LibraryUser> get users => List.unmodifiable(_users);
  List<LibraryBook> get books => List.unmodifiable(_books);
  List<LibraryLoan> get loans => List.unmodifiable(_loans);

  LibraryUser? findUserById(int id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  LibraryBook? findBookById(int id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  int approvedLoansForBook(int bookId) {
    return _loans
        .where((l) => l.bookId == bookId && l.status == LoanStatus.approved)
        .length;
  }

  int availableCopies(LibraryBook book) {
    final remaining = book.copies - approvedLoansForBook(book.id);
    return remaining < 0 ? 0 : remaining;
  }

  List<LibraryLoan> loansForUser(int userId) {
    return _loans.where((l) => l.userId == userId).toList();
  }

  List<ExternalBookResult> searchExternal(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return List.unmodifiable(_externalCatalog);
    }
    if (q.length < 2) {
      throw const ApiException(
        422,
        'Escribe al menos 2 caracteres para buscar en Open Library.',
      );
    }
    return _externalCatalog
        .where(
          (item) =>
              item.title.toLowerCase().contains(q) ||
              item.author.toLowerCase().contains(q) ||
              item.externalKey.toLowerCase().contains(q),
        )
        .toList();
  }

  LibraryUser login({required String email, required String password}) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.trim().isEmpty) {
      throw const ApiException(
        422,
        'Ingresa tu correo electrónico y contraseña.',
      );
    }
    if (!normalized.contains('@')) {
      throw const ApiException(
        422,
        'El formato del correo electrónico no es válido.',
      );
    }
    final storedPassword = _passwords[normalized];
    if (storedPassword == null || storedPassword != password) {
      throw const ApiException(
        401,
        'Correo o contraseña incorrectos. Prueba con las cuentas demo.',
      );
    }
    return _users.firstWhere((u) => u.email.toLowerCase() == normalized);
  }

  LibraryUser register({
    required String fullName,
    required String email,
    required String password,
  }) {
    final cleanName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) {
      throw const ApiException(422, 'Ingresa tu nombre completo.');
    }
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      throw const ApiException(422, 'Ingresa un correo electrónico válido.');
    }
    if (password.length < 6) {
      throw const ApiException(
        422,
        'La contraseña debe tener al menos 6 caracteres.',
      );
    }
    final exists = _users.any(
      (u) => u.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      throw const ApiException(
        409,
        'Ya existe una cuenta registrada con ese correo.',
      );
    }
    final user = LibraryUser(
      id: _nextUserId++,
      fullName: cleanName,
      email: normalizedEmail,
      role: UserRole.student,
    );
    _users.add(user);
    _passwords[normalizedEmail] = password;
    return user;
  }

  LibraryLoan requestLoan({
    required LibraryUser user,
    required LibraryBook book,
  }) {
    if (user.role != UserRole.student) {
      throw const ApiException(
        403,
        'Solo los estudiantes pueden solicitar préstamos.',
      );
    }
    final duplicate = _loans.any(
      (l) =>
          l.userId == user.id &&
          l.bookId == book.id &&
          (l.status == LoanStatus.pending || l.status == LoanStatus.approved),
    );
    if (duplicate) {
      throw const ApiException(
        409,
        'Ya tienes una solicitud o préstamo activo para este libro.',
      );
    }
    if (availableCopies(book) <= 0) {
      throw const ApiException(
        409,
        'No hay copias disponibles en este momento.',
      );
    }
    final loan = LibraryLoan(
      id: _nextLoanId++,
      userId: user.id,
      bookId: book.id,
      status: LoanStatus.pending,
      createdAt: DateTime.now(),
    );
    _loans.insert(0, loan);
    return loan;
  }

  void approveLoan(int loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index == -1) {
      throw const ApiException(404, 'Préstamo no encontrado.');
    }
    final loan = _loans[index];
    if (loan.status != LoanStatus.pending) {
      throw const ApiException(409, 'Solo se pueden aprobar préstamos pendientes.');
    }
    final book = findBookById(loan.bookId);
    if (book == null || availableCopies(book) <= 0) {
      throw const ApiException(
        409,
        'No hay copias disponibles para aprobar este préstamo.',
      );
    }
    _loans[index] = loan.copyWith(
      status: LoanStatus.approved,
      dueAt: DateTime.now().add(const Duration(days: 14)),
    );
  }

  void rejectLoan(int loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index == -1) {
      throw const ApiException(404, 'Préstamo no encontrado.');
    }
    final loan = _loans[index];
    if (loan.status != LoanStatus.pending) {
      throw const ApiException(
        409,
        'Solo se pueden rechazar préstamos pendientes.',
      );
    }
    _loans[index] = loan.copyWith(status: LoanStatus.rejected);
  }

  void returnLoan(int loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index == -1) {
      throw const ApiException(404, 'Préstamo no encontrado.');
    }
    final loan = _loans[index];
    if (loan.status != LoanStatus.approved) {
      throw const ApiException(
        409,
        'Solo se pueden devolver préstamos aprobados.',
      );
    }
    _loans[index] = loan.copyWith(
      status: LoanStatus.returned,
      returnedAt: DateTime.now(),
    );
  }

  LibraryBook addBook({
    required String title,
    required String author,
    required int copies,
    String? coverUrl,
    String category = 'General',
  }) {
    final cleanTitle = title.trim();
    final cleanAuthor = author.trim();
    if (cleanTitle.isEmpty || cleanAuthor.isEmpty) {
      throw const ApiException(
        422,
        'El título y el autor son obligatorios.',
      );
    }
    if (copies < 0) {
      throw const ApiException(
        422,
        'La cantidad de copias no puede ser negativa.',
      );
    }
    final book = LibraryBook(
      id: _nextBookId++,
      title: cleanTitle,
      author: cleanAuthor,
      coverUrl: (coverUrl != null && coverUrl.trim().isNotEmpty)
          ? coverUrl.trim()
          : null,
      copies: copies,
      category: category,
    );
    _books.insert(0, book);
    return book;
  }

  void updateBookCopies(int bookId, int copies) {
    if (copies < 0) {
      throw const ApiException(
        422,
        'La cantidad de copias no puede ser negativa.',
      );
    }
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index == -1) {
      throw const ApiException(404, 'Libro no encontrado.');
    }
    final activeLoans = approvedLoansForBook(bookId);
    if (copies < activeLoans) {
      throw ApiException(
        409,
        'No puedes bajar de $activeLoans copias porque hay préstamos activos.',
      );
    }
    _books[index] = _books[index].copyWith(copies: copies);
  }

  LibraryBook importExternalBook(
    ExternalBookResult external, {
    int copies = 2,
  }) {
    final alreadyImported = _books.any(
      (b) => b.externalKey == external.externalKey,
    );
    if (alreadyImported) {
      throw const ApiException(
        409,
        'Este libro ya existe en el catálogo local.',
      );
    }
    final book = LibraryBook(
      id: _nextBookId++,
      title: external.title,
      author: external.author,
      externalKey: external.externalKey,
      coverUrl: external.coverUrl,
      copies: copies,
      category: 'Open Library',
    );
    _books.insert(0, book);
    return book;
  }

  DashboardStats get dashboardStats {
    final totalCopies = _books.fold<int>(0, (sum, b) => sum + b.copies);
    final activeLoans =
        _loans.where((l) => l.status == LoanStatus.approved).length;
    final pendingLoans =
        _loans.where((l) => l.status == LoanStatus.pending).length;
    return DashboardStats(
      totalBooks: _books.length,
      totalCopies: totalCopies,
      activeLoans: activeLoans,
      pendingLoans: pendingLoans,
      totalUsers: _users.length,
    );
  }
}
