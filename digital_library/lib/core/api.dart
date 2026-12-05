import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;

/// Excepción controlada para respuestas HTTP o errores de red.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Cliente HTTP con token en memoria y URL base configurable por entorno.
class ApiClient {
  static const String _envApiUrl = String.fromEnvironment('API_URL');
  static const Duration _timeout = Duration(seconds: 10);

  static String get defaultBaseUrl {
    if (_envApiUrl.isNotEmpty) {
      return _envApiUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3333';
    }
    return 'http://localhost:3333';
  }

  final String baseUrl;
  final http.Client client;
  String? _token;

  ApiClient({String? baseUrl, http.Client? client})
    : baseUrl = _normalizeBaseUrl(baseUrl ?? defaultBaseUrl),
      client = client ?? http.Client();

  static String _normalizeBaseUrl(String raw) {
    return raw.trim().replaceAll(RegExp(r'/+$'), '');
  }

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
    final detail = _translateServerDetail(serverMessage?.trim());
    switch (statusCode) {
      case 400:
        return detail ?? 'La solicitud contiene datos inválidos.';
      case 401:
        return detail ?? 'Tu sesión expiró o las credenciales no son válidas.';
      case 403:
        return detail ?? 'No tienes permisos para realizar esta acción.';
      case 404:
        return detail ?? 'No encontramos el recurso solicitado.';
      case 409:
        return detail ??
            'Conflicto: la operación ya existe o no hay copias disponibles.';
      case 422:
        return detail ?? 'Revisa los campos ingresados e inténtalo de nuevo.';
      case 502:
      case 503:
        return detail ??
            'El proveedor externo de libros no está disponible en este momento.';
      default:
        return detail ?? 'Ocurrió un error inesperado (código $statusCode).';
    }
  }

  static String? _translateServerDetail(String? detail) {
    if (detail == null || detail.isEmpty) return null;
    switch (detail) {
      case 'Active request already exists':
        return 'Ya tienes una solicitud o préstamo activo para este libro.';
      case 'No copies available':
        return 'No hay copias disponibles en este momento.';
      case 'Book not found':
        return 'Libro no encontrado.';
      case 'Loan not found':
        return 'Préstamo no encontrado.';
      case 'Invalid loan transition':
        return 'Esta transición de préstamo no es válida.';
      case 'Student required':
        return 'Solo los estudiantes pueden solicitar préstamos.';
      case 'Administrator required':
        return 'Se requiere cuenta de administrador para esta acción.';
      default:
        return detail;
    }
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    final uri = buildUri(path, queryParameters);
    final headers = buildHeaders(jsonBody: body != null);
    final encodedBody = body != null ? jsonEncode(body) : null;

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await client.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          response = await client
              .post(uri, headers: headers, body: encodedBody)
              .timeout(_timeout);
          break;
        case 'PATCH':
          response = await client
              .patch(uri, headers: headers, body: encodedBody)
              .timeout(_timeout);
          break;
        case 'PUT':
          response = await client
              .put(uri, headers: headers, body: encodedBody)
              .timeout(_timeout);
          break;
        case 'DELETE':
          response = await client
              .delete(uri, headers: headers)
              .timeout(_timeout);
          break;
        default:
          throw ApiException(500, 'Método HTTP no soportado: $method');
      }
    } on TimeoutException {
      throw ApiException(
        503,
        'Tiempo de espera agotado al conectar con $baseUrl.',
      );
    } on http.ClientException {
      throw ApiException(
        0,
        'No se pudo conectar con la API en $baseUrl. Verifica que el servidor esté encendido.',
      );
    } catch (error) {
      if (error is ApiException) rethrow;
      throw ApiException(
        0,
        'Error de red al conectar con $baseUrl.',
      );
    }

    dynamic decoded;
    if (response.body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMessage = _extractErrorMessage(decoded);
      throw ApiException(
        response.statusCode,
        friendlyError(response.statusCode, serverMessage),
      );
    }

    return decoded;
  }

  static String? _extractErrorMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final direct = decoded['error'] ?? decoded['message'];
      if (direct is String && direct.trim().isNotEmpty) {
        return direct.trim();
      }
      final errors = decoded['errors'];
      if (errors is List && errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map<String, dynamic> && first['message'] is String) {
          return (first['message'] as String).trim();
        }
      }
    }
    return null;
  }

  static dynamic _unwrapData(dynamic decoded) {
    if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
      return decoded['data'];
    }
    return decoded;
  }

  // --- Auth & Users ---

  Future<LibraryUser> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.trim().isEmpty) {
      throw const ApiException(
        422,
        'Ingresa tu correo electrónico y contraseña.',
      );
    }
    final decoded = await _request(
      'POST',
      '/api/auth/login',
      body: {'email': normalizedEmail, 'password': password},
    );
    return _handleAuthPayload(decoded);
  }

  Future<LibraryUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final cleanName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (cleanName.length < 2) {
      throw const ApiException(
        422,
        'Ingresa tu nombre completo (mínimo 2 caracteres).',
      );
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
    final decoded = await _request(
      'POST',
      '/api/auth/register',
      body: {
        'fullName': cleanName,
        'email': normalizedEmail,
        'password': password,
      },
    );
    return _handleAuthPayload(decoded);
  }

  LibraryUser _handleAuthPayload(dynamic decoded) {
    final data = _unwrapData(decoded);
    if (data is! Map<String, dynamic>) {
      throw const ApiException(500, 'Respuesta inesperada al iniciar sesión.');
    }
    final tokenObj = data['token'];
    String? tokenValue;
    if (tokenObj is String) {
      tokenValue = tokenObj;
    } else if (tokenObj is Map<String, dynamic>) {
      tokenValue = tokenObj['value'] as String? ?? tokenObj['token'] as String?;
    }
    if (tokenValue != null && tokenValue.isNotEmpty) {
      setToken(tokenValue);
    }
    final userMap = data['user'];
    if (userMap is! Map<String, dynamic>) {
      throw const ApiException(500, 'No se recibieron los datos del usuario.');
    }
    return LibraryUser.fromJson(userMap);
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) {
        await _request('POST', '/api/auth/logout');
      }
    } finally {
      clearToken();
    }
  }

  Future<LibraryUser> getMe() async {
    final decoded = await _request('GET', '/api/users/me');
    final data = _unwrapData(decoded);
    return LibraryUser.fromJson(data as Map<String, dynamic>);
  }

  Future<List<LibraryUser>> getUsers() async {
    final decoded = await _request('GET', '/api/users');
    final list = _unwrapData(decoded) as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LibraryUser.fromJson)
        .toList();
  }

  // --- Books & Open Library ---

  Future<List<LibraryBook>> getBooks({String? query}) async {
    final q = query?.trim();
    final decoded = await _request(
      'GET',
      '/api/books',
      queryParameters: (q != null && q.isNotEmpty) ? {'q': q} : null,
    );
    final list = _unwrapData(decoded) as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LibraryBook.fromJson)
        .toList();
  }

  Future<LibraryBook> createBook({
    required String title,
    required String author,
    required int copies,
    String? coverUrl,
  }) async {
    final cleanTitle = title.trim();
    final cleanAuthor = author.trim();
    if (cleanTitle.isEmpty || cleanAuthor.isEmpty) {
      throw const ApiException(422, 'El título y el autor son obligatorios.');
    }
    if (copies < 0) {
      throw const ApiException(
        422,
        'La cantidad de copias no puede ser negativa.',
      );
    }
    final cleanCover = coverUrl?.trim();
    final decoded = await _request(
      'POST',
      '/api/books',
      body: {
        'title': cleanTitle,
        'author': cleanAuthor,
        'copies': copies,
        if (cleanCover != null && cleanCover.isNotEmpty) 'coverUrl': cleanCover,
      },
    );
    return LibraryBook.fromJson(_unwrapData(decoded) as Map<String, dynamic>);
  }

  Future<LibraryBook> updateBookCopies(int bookId, int copies) async {
    if (copies < 0) {
      throw const ApiException(
        422,
        'La cantidad de copias no puede ser negativa.',
      );
    }
    final decoded = await _request(
      'PATCH',
      '/api/books/$bookId',
      body: {'copies': copies},
    );
    return LibraryBook.fromJson(_unwrapData(decoded) as Map<String, dynamic>);
  }

  Future<void> deleteBook(int bookId) async {
    await _request('DELETE', '/api/books/$bookId');
  }

  Future<List<ExternalBookResult>> searchExternalBooks(String query) async {
    final q = query.trim();
    if (q.length < 2) {
      throw const ApiException(
        422,
        'Escribe al menos 2 caracteres para buscar en Open Library.',
      );
    }
    final decoded = await _request(
      'GET',
      '/api/external-books/search',
      queryParameters: {'q': q},
    );
    final list = _unwrapData(decoded) as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ExternalBookResult.fromJson)
        .toList();
  }

  Future<LibraryBook> importExternalBook(
    ExternalBookResult external, {
    int copies = 2,
  }) async {
    final decoded = await _request(
      'POST',
      '/api/external-books/import',
      body: {
        'externalKey': external.externalKey,
        'title': external.title,
        'author': external.author,
        'copies': copies,
        if (external.coverUrl != null && external.coverUrl!.trim().isNotEmpty)
          'coverUrl': external.coverUrl,
      },
    );
    return LibraryBook.fromJson(_unwrapData(decoded) as Map<String, dynamic>);
  }

  // --- Loans & Dashboard ---

  Future<List<LibraryLoan>> getMyLoans() async {
    final decoded = await _request('GET', '/api/loans/me');
    final list = _unwrapData(decoded) as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LibraryLoan.fromJson)
        .toList();
  }

  Future<List<LibraryLoan>> getAllLoans() async {
    final decoded = await _request('GET', '/api/loans');
    final list = _unwrapData(decoded) as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LibraryLoan.fromJson)
        .toList();
  }

  Future<void> requestLoan(int bookId) async {
    await _request('POST', '/api/loans', body: {'bookId': bookId});
  }

  Future<void> approveLoan(int loanId) async {
    await _request('PATCH', '/api/loans/$loanId/approve');
  }

  Future<void> rejectLoan(int loanId) async {
    await _request('PATCH', '/api/loans/$loanId/reject');
  }

  Future<void> returnLoan(int loanId) async {
    await _request('PATCH', '/api/loans/$loanId/return');
  }

  Future<DashboardStats> getDashboard({int totalCopies = 0}) async {
    final decoded = await _request('GET', '/api/dashboard');
    final data = _unwrapData(decoded);
    if (data is Map<String, dynamic>) {
      return DashboardStats.fromJson(data, totalCopies: totalCopies);
    }
    return const DashboardStats(
      totalBooks: 0,
      totalCopies: 0,
      activeLoans: 0,
      pendingLoans: 0,
      totalUsers: 0,
    );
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

  factory LibraryUser.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] ?? 'student').toString().toLowerCase();
    final rawName =
        (json['fullName'] ?? json['full_name'] ?? json['email'] ?? 'Usuario')
            .toString();
    return LibraryUser(
      id: _toInt(json['id']),
      fullName: rawName,
      email: (json['email'] ?? '').toString(),
      role: rawRole == 'admin' ? UserRole.admin : UserRole.student,
    );
  }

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

  const LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    this.externalKey,
    this.coverUrl,
    required this.copies,
  });

  factory LibraryBook.fromJson(Map<String, dynamic> json) {
    return LibraryBook(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? 'Autor desconocido').toString(),
      externalKey: (json['externalKey'] ?? json['external_key']) as String?,
      coverUrl: (json['coverUrl'] ?? json['cover_url']) as String?,
      copies: _toInt(json['copies']),
    );
  }

  String get sourceLabel =>
      externalKey != null && externalKey!.isNotEmpty ? 'Open Library' : 'Local';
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

  factory ExternalBookResult.fromJson(Map<String, dynamic> json) {
    final yearRaw = json['firstPublishYear'] ?? json['first_publish_year'];
    return ExternalBookResult(
      externalKey: (json['externalKey'] ?? json['key'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? 'Autor desconocido').toString(),
      firstPublishYear: yearRaw == null ? null : _toInt(yearRaw),
      coverUrl: (json['coverUrl'] ?? json['cover_url']) as String?,
    );
  }
}

class LibraryLoan {
  final int id;
  final int userId;
  final int bookId;
  final String? bookTitle;
  final LoanStatus status;
  final DateTime? dueAt;
  final DateTime? returnedAt;
  final DateTime? createdAt;

  const LibraryLoan({
    required this.id,
    required this.userId,
    required this.bookId,
    this.bookTitle,
    required this.status,
    this.dueAt,
    this.returnedAt,
    this.createdAt,
  });

  factory LibraryLoan.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'pending').toString().toLowerCase();
    final status = switch (rawStatus) {
      'approved' => LoanStatus.approved,
      'rejected' => LoanStatus.rejected,
      'returned' => LoanStatus.returned,
      _ => LoanStatus.pending,
    };

    return LibraryLoan(
      id: _toInt(json['id']),
      userId: _toInt(json['userId'] ?? json['user_id']),
      bookId: _toInt(json['bookId'] ?? json['book_id']),
      bookTitle: (json['title'] ?? json['bookTitle']) as String?,
      status: status,
      dueAt: _toDate(json['dueAt'] ?? json['due_at']),
      returnedAt: _toDate(json['returnedAt'] ?? json['returned_at']),
      createdAt: _toDate(json['createdAt'] ?? json['created_at']),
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

  factory DashboardStats.fromJson(
    Map<String, dynamic> json, {
    int totalCopies = 0,
  }) {
    int active = 0;
    int pending = 0;
    final loansList = json['loans'];
    if (loansList is List) {
      for (final entry in loansList) {
        if (entry is Map<String, dynamic>) {
          final status = (entry['status'] ?? '').toString().toLowerCase();
          final total = _toInt(entry['total']);
          if (status == 'approved') active = total;
          if (status == 'pending') pending = total;
        }
      }
    }
    return DashboardStats(
      totalBooks: _toInt(json['books']),
      totalCopies: totalCopies,
      activeLoans: active,
      pendingLoans: pending,
      totalUsers: _toInt(json['users']),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _toDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}
