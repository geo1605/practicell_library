import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:digital_library/core/api.dart';

/// Paleta verde inspirada en la referencia del sistema de biblioteca digital.
class LibraryPalette {
  const LibraryPalette._();

  static const Color background = Color(0xFFF8F7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primaryDark = Color(0xFF1F4E3D);
  static const Color secondarySage = Color(0xFF7FA963);
  static const Color softMint = Color(0xFFE8F0E4);
  static const Color shelfTint = Color(0xFFCDE0C2);
  static const Color shelfTintAlt = Color(0xFFB7D3A8);
  static const Color border = Color(0xFFDCE4D8);
  static const Color textPrimary = Color(0xFF1A241E);
  static const Color textMuted = Color(0xFF637067);
  static const Color errorBg = Color(0xFFFDECEC);
  static const Color errorText = Color(0xFF9B2C2C);
  static const Color warningBg = Color(0xFFFEF6E4);
  static const Color warningText = Color(0xFF8C5A08);
}

ThemeData buildLibraryTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: LibraryPalette.background,
    colorScheme: const ColorScheme.light(
      primary: LibraryPalette.primaryDark,
      onPrimary: Colors.white,
      secondary: LibraryPalette.secondarySage,
      onSecondary: Colors.white,
      surface: LibraryPalette.surface,
      onSurface: LibraryPalette.textPrimary,
      error: LibraryPalette.errorText,
      onError: Colors.white,
    ),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: LibraryPalette.background,
      foregroundColor: LibraryPalette.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: LibraryPalette.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: LibraryPalette.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LibraryPalette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      hintStyle: const TextStyle(color: LibraryPalette.textMuted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: LibraryPalette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: LibraryPalette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(
          color: LibraryPalette.primaryDark,
          width: 1.5,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: LibraryPalette.primaryDark,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LibraryPalette.primaryDark,
        side: const BorderSide(color: LibraryPalette.border),
        backgroundColor: LibraryPalette.surface,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
  );
}

enum _CatalogFilter { all, available, openLibrary }

/// Pantalla de bienvenida, inicio de sesión y registro estilo Readly.
class AuthPage extends StatefulWidget {
  final ApiClient api;
  final MockLibraryStore store;
  final ValueChanged<LibraryUser> onAuthenticated;

  const AuthPage({
    super.key,
    required this.api,
    required this.store,
    required this.onAuthenticated,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isRegister = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorMessage = null);
    try {
      final user = _isRegister
          ? widget.store.register(
              fullName: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : widget.store.login(
              email: _emailController.text,
              password: _passwordController.text,
            );
      widget.api.setToken(
        'mock_${user.role.name}_${user.id}_${DateTime.now().millisecondsSinceEpoch}',
      );
      widget.onAuthenticated(user);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.message);
    }
  }

  void _quickLogin({required String email, required String password}) {
    setState(() {
      _isRegister = false;
      _errorMessage = null;
      _emailController.text = email;
      _passwordController.text = password;
    });
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final previewBooks = widget.store.books.take(3).toList();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildHeroStack(previewBooks),
                  const SizedBox(height: 18),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        height: 1.1,
                      ),
                      children: [
                        TextSpan(
                          text: 'Digital Library\n',
                          style: TextStyle(color: LibraryPalette.primaryDark),
                        ),
                        TextSpan(
                          text: 'Management System',
                          style: TextStyle(color: LibraryPalette.secondarySage),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Explora el catálogo local, busca en Open Library y gestiona tus préstamos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: LibraryPalette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: LibraryPalette.surface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: LibraryPalette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildModeToggle(),
                        const SizedBox(height: 16),
                        if (_errorMessage != null) ...[
                          _ErrorBanner(
                            message: _errorMessage!,
                            onDismiss: () =>
                                setState(() => _errorMessage = null),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (_isRegister) ...[
                          TextField(
                            key: const Key('auth_name_field'),
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: 'Nombre completo',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: LibraryPalette.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          key: const Key('auth_email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'Correo electrónico',
                            prefixIcon: Icon(
                              Icons.mail_outline_rounded,
                              color: LibraryPalette.primaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const Key('auth_password_field'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: 'Contraseña',
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: LibraryPalette.primaryDark,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: LibraryPalette.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          key: const Key('auth_submit_button'),
                          onPressed: _submit,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_isRegister ? 'Crear cuenta' : 'Continuar'),
                              const SizedBox(width: 6),
                              const Icon(Icons.chevron_right_rounded, size: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Acceso rápido con cuentas demo',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: LibraryPalette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('demo_student_button'),
                        onPressed: () => _quickLogin(
                          email: 'student@library.test',
                          password: 'DemoStudent123!',
                        ),
                        icon: const Icon(Icons.school_outlined, size: 17),
                        label: const Text('Entrar como Estudiante'),
                      ),
                      OutlinedButton.icon(
                        key: const Key('demo_admin_button'),
                        onPressed: () => _quickLogin(
                          email: 'admin@library.test',
                          password: 'DemoAdmin123!',
                        ),
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 17,
                        ),
                        label: const Text('Entrar como Administrador'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStack(List<LibraryBook> books) {
    return Container(
      height: 158,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.9,
          colors: [
            LibraryPalette.secondarySage.withValues(alpha: 0.28),
            LibraryPalette.softMint.withValues(alpha: 0.45),
            LibraryPalette.background,
          ],
        ),
      ),
      child: Center(
        child: SizedBox(
          width: 210,
          height: 132,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (books.length > 1)
                Positioned(
                  left: 14,
                  top: 18,
                  child: Transform.rotate(
                    angle: -0.14,
                    child: SizedBox(
                      width: 78,
                      height: 106,
                      child: BookCoverArt(
                        title: books[1].title,
                        author: books[1].author,
                        coverUrl: books[1].coverUrl,
                        tight: true,
                      ),
                    ),
                  ),
                ),
              if (books.length > 2)
                Positioned(
                  right: 14,
                  top: 18,
                  child: Transform.rotate(
                    angle: 0.14,
                    child: SizedBox(
                      width: 78,
                      height: 106,
                      child: BookCoverArt(
                        title: books[2].title,
                        author: books[2].author,
                        coverUrl: books[2].coverUrl,
                        tight: true,
                      ),
                    ),
                  ),
                ),
              if (books.isNotEmpty)
                Positioned(
                  top: 6,
                  child: SizedBox(
                    width: 88,
                    height: 120,
                    child: BookCoverArt(
                      title: books[0].title,
                      author: books[0].author,
                      coverUrl: books[0].coverUrl,
                      tight: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: LibraryPalette.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: LibraryPalette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'Iniciar sesión',
              selected: !_isRegister,
              onTap: () => setState(() {
                _isRegister = false;
                _errorMessage = null;
              }),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'Crear cuenta',
              selected: _isRegister,
              onTap: () => setState(() {
                _isRegister = true;
                _errorMessage = null;
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? LibraryPalette.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : LibraryPalette.textMuted,
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const _ErrorBanner({required this.message, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: LibraryPalette.errorBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: LibraryPalette.errorText.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: LibraryPalette.errorText,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: LibraryPalette.errorText,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onDismiss != null)
            InkWell(
              onTap: onDismiss,
              child: const Icon(
                Icons.close_rounded,
                size: 16,
                color: LibraryPalette.errorText,
              ),
            ),
        ],
      ),
    );
  }
}

class LibraryPage extends StatefulWidget {
  final ApiClient api;
  final MockLibraryStore store;
  final LibraryUser? currentUser;
  final VoidCallback? onLogout;
  final ValueChanged<LibraryUser>? onSwitchUser;

  const LibraryPage({
    super.key,
    required this.api,
    required this.store,
    this.currentUser,
    this.onLogout,
    this.onSwitchUser,
  });

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  _CatalogFilter _filter = _CatalogFilter.all;
  String _searchQuery = '';
  int _tabIndex = 0;
  String? _bannerError;

  LibraryUser get _activeUser =>
      widget.currentUser ?? widget.store.users[1];

  bool get _isAdmin => _activeUser.role == UserRole.admin;

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: LibraryPalette.primaryDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _runStoreAction(VoidCallback action, String successMessage) {
    setState(() => _bannerError = null);
    try {
      action();
      setState(() {});
      _showSuccess(successMessage);
    } on ApiException catch (e) {
      setState(() => _bannerError = e.message);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LibraryBook> get _filteredLocalBooks {
    final q = _searchQuery.trim().toLowerCase();
    return widget.store.books.where((book) {
      if (_filter == _CatalogFilter.available &&
          widget.store.availableCopies(book) <= 0) {
        return false;
      }
      if (q.isEmpty) return true;
      return book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q) ||
          book.category.toLowerCase().contains(q);
    }).toList();
  }

  List<ExternalBookResult> get _filteredExternalBooks {
    final q = _searchQuery.trim();
    if (q.length == 1) {
      return const [];
    }
    try {
      return widget.store.searchExternal(q);
    } on ApiException {
      return const [];
    }
  }

  void _openBookDetails(LibraryBook book) {
    int draftCopies = book.copies;
    String? sheetError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LibraryPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final currentBook = widget.store.findBookById(book.id) ?? book;
            final available = widget.store.availableCopies(currentBook);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: LibraryPalette.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 96,
                          height: 136,
                          child: BookCoverArt(
                            title: currentBook.title,
                            author: currentBook.author,
                            coverUrl: currentBook.coverUrl,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: LibraryPalette.softMint,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  currentBook.category,
                                  style: const TextStyle(
                                    color: LibraryPalette.primaryDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentBook.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: LibraryPalette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currentBook.author,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: LibraryPalette.textMuted,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _AvailabilityBadge(
                                available: available,
                                total: currentBook.copies,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (currentBook.externalKey != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: LibraryPalette.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: LibraryPalette.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.public,
                              size: 16,
                              color: LibraryPalette.primaryDark,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Open Library: ${currentBook.externalKey}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: LibraryPalette.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (sheetError != null) ...[
                      const SizedBox(height: 14),
                      _ErrorBanner(
                        message: sheetError!,
                        onDismiss: () =>
                            setSheetState(() => sheetError = null),
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (_isAdmin) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: LibraryPalette.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: LibraryPalette.border),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Editar copias en inventario',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: LibraryPalette.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              key: const Key('decrease_copies_button'),
                              onPressed: draftCopies > 0
                                  ? () => setSheetState(() => draftCopies--)
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                              color: LibraryPalette.primaryDark,
                            ),
                            Text(
                              '$draftCopies',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: LibraryPalette.primaryDark,
                              ),
                            ),
                            IconButton(
                              key: const Key('increase_copies_button'),
                              onPressed: () =>
                                  setSheetState(() => draftCopies++),
                              icon: const Icon(Icons.add_circle_outline),
                              color: LibraryPalette.primaryDark,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('save_copies_button'),
                          onPressed: () {
                            try {
                              widget.store.updateBookCopies(
                                currentBook.id,
                                draftCopies,
                              );
                              setState(() {});
                              Navigator.of(sheetContext).pop();
                              _showSuccess(
                                'Inventario actualizado para "${currentBook.title}".',
                              );
                            } on ApiException catch (e) {
                              setSheetState(() => sheetError = e.message);
                            }
                          },
                          child: const Text('Guardar copias'),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('request_loan_button'),
                          onPressed: () {
                            try {
                              widget.store.requestLoan(
                                user: _activeUser,
                                book: currentBook,
                              );
                              setState(() {});
                              Navigator.of(sheetContext).pop();
                              _showSuccess(
                                'Solicitud de préstamo enviada para "${currentBook.title}".',
                              );
                            } on ApiException catch (e) {
                              setSheetState(() => sheetError = e.message);
                            }
                          },
                          child: const Text('Solicitar préstamo'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Cerrar'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAddBookSheet() {
    showModalBottomSheet<LibraryBook>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LibraryPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _AddBookSheet(store: widget.store),
    ).then((created) {
      if (created != null && mounted) {
        setState(() {});
        _showSuccess('"${created.title}" agregado al catálogo.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final effectiveTab = (!_isAdmin && _tabIndex == 3) ? 0 : _tabIndex;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: switch (effectiveTab) {
              0 => _buildCatalogTab(),
              1 => _buildLoansTab(),
              2 => _buildAccountTab(),
              _ => _buildDashboardTab(),
            },
          ),
        ),
      ),
      floatingActionButton: (_isAdmin && effectiveTab == 0)
          ? FloatingActionButton.extended(
              key: const Key('add_book_fab'),
              onPressed: _openAddBookSheet,
              backgroundColor: LibraryPalette.primaryDark,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Agregar libro',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: _buildFloatingBottomNav(effectiveTab),
    );
  }

  Widget _buildCatalogTab() {
    final localBooks = _filteredLocalBooks;
    final externalBooks = _filteredExternalBooks;

    return CustomScrollView(
      key: const PageStorageKey<String>('catalog_tab'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildSearchBar(),
                if (_bannerError != null) ...[
                  const SizedBox(height: 12),
                  _ErrorBanner(
                    message: _bannerError!,
                    onDismiss: () => setState(() => _bannerError = null),
                  ),
                ],
                const SizedBox(height: 18),
                _buildShelfCarousel(),
                const SizedBox(height: 18),
                _buildFilterChips(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (_filter == _CatalogFilter.openLibrary)
          _buildOpenLibraryList(externalBooks)
        else
          _buildLocalBooksGrid(localBooks),
        SliverToBoxAdapter(child: SizedBox(height: _isAdmin ? 84 : 28)),
      ],
    );
  }

  Widget _buildLoansTab() {
    final user = _activeUser;
    final loans = _isAdmin
        ? widget.store.loans
        : widget.store.loansForUser(user.id);

    return ListView(
      key: const PageStorageKey<String>('loans_tab'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          _isAdmin ? 'Gestión de préstamos' : 'Mis préstamos',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: LibraryPalette.primaryDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _isAdmin
              ? 'Aprueba, rechaza o registra devoluciones de libros.'
              : 'Historial de tus solicitudes y préstamos activos.',
          style: const TextStyle(
            fontSize: 13,
            color: LibraryPalette.textMuted,
          ),
        ),
        if (_bannerError != null) ...[
          const SizedBox(height: 12),
          _ErrorBanner(
            message: _bannerError!,
            onDismiss: () => setState(() => _bannerError = null),
          ),
        ],
        const SizedBox(height: 16),
        if (loans.isEmpty)
          const _EmptyStateCard(
            icon: Icons.bookmark_border_rounded,
            title: 'Aún no tienes préstamos',
            subtitle: 'Explora el catálogo para solicitar tu primer libro.',
          )
        else
          for (final loan in loans) ...[
            _LoanSummaryCard(
              loan: loan,
              book: widget.store.findBookById(loan.bookId),
              borrower: widget.store.findUserById(loan.userId),
              showBorrower: _isAdmin,
              trailingActions: _isAdmin ? _buildAdminLoanActions(loan) : null,
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget? _buildAdminLoanActions(LibraryLoan loan) {
    if (loan.status == LoanStatus.pending) {
      return Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _runStoreAction(
                () => widget.store.approveLoan(loan.id),
                'Préstamo aprobado.',
              ),
              icon: const Icon(Icons.check_rounded, size: 17),
              label: const Text('Aprobar'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _runStoreAction(
                () => widget.store.rejectLoan(loan.id),
                'Préstamo rechazado.',
              ),
              icon: const Icon(Icons.close_rounded, size: 17),
              label: const Text('Rechazar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: LibraryPalette.errorText,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      );
    }

    if (loan.status == LoanStatus.approved) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _runStoreAction(
            () => widget.store.returnLoan(loan.id),
            'Devolución registrada y copia liberada.',
          ),
          icon: const Icon(Icons.assignment_return_outlined, size: 17),
          label: const Text('Registrar devolución'),
        ),
      );
    }

    return null;
  }

  Widget _buildDashboardTab() {
    final stats = widget.store.dashboardStats;
    final users = widget.store.users;

    return ListView(
      key: const PageStorageKey<String>('dashboard_tab'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text(
          'Panel Administrativo',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: LibraryPalette.primaryDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Resumen general del inventario y usuarios registrados.',
          style: TextStyle(fontSize: 13, color: LibraryPalette.textMuted),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: LibraryPalette.primaryDark,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: LibraryPalette.shelfTint,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Digital Library · Control de copias',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${stats.totalCopies} ejemplares totales · ${stats.pendingLoans} solicitudes por revisar',
                      style: const TextStyle(
                        color: LibraryPalette.shelfTint,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Libros',
                value: '${stats.totalBooks}',
                icon: Icons.menu_book_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Préstamos activos',
                value: '${stats.activeLoans}',
                icon: Icons.bookmark_added_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Pendientes',
                value: '${stats.pendingLoans}',
                icon: Icons.hourglass_top_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Usuarios',
                value: '${stats.totalUsers}',
                icon: Icons.group_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Usuarios registrados',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: LibraryPalette.primaryDark,
          ),
        ),
        const SizedBox(height: 10),
        for (final u in users) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LibraryPalette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: LibraryPalette.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: u.role == UserRole.admin
                      ? LibraryPalette.primaryDark
                      : LibraryPalette.softMint,
                  child: Text(
                    u.initials,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: u.role == UserRole.admin
                          ? Colors.white
                          : LibraryPalette.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: LibraryPalette.textPrimary,
                        ),
                      ),
                      Text(
                        u.email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: LibraryPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: u.role == UserRole.admin
                        ? LibraryPalette.primaryDark
                        : LibraryPalette.softMint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    u.roleLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: u.role == UserRole.admin
                          ? Colors.white
                          : LibraryPalette.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildAccountTab() {
    final user = _activeUser;
    return ListView(
      key: const PageStorageKey<String>('account_tab'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text(
          'Tu Cuenta',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: LibraryPalette.primaryDark,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: LibraryPalette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LibraryPalette.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: LibraryPalette.primaryDark,
                child: Text(
                  user.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: LibraryPalette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: LibraryPalette.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: LibraryPalette.softMint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        user.roleLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: LibraryPalette.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: LibraryPalette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: LibraryPalette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cliente HTTP (en memoria)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: LibraryPalette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'API_URL: ${widget.api.baseUrl}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: LibraryPalette.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.api.isAuthenticated
                    ? 'Token activo en memoria (modo diseño offline)'
                    : 'Sin token en memoria',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: LibraryPalette.secondarySage,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (widget.onSwitchUser != null) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              final nextRole = user.role == UserRole.admin
                  ? UserRole.student
                  : UserRole.admin;
              final nextUser = widget.store.users.firstWhere(
                (u) => u.role == nextRole,
              );
              setState(() {
                _bannerError = null;
                _tabIndex = 0;
              });
              widget.onSwitchUser!(nextUser);
            },
            icon: const Icon(Icons.swap_horiz_rounded),
            label: Text(
              user.role == UserRole.admin
                  ? 'Cambiar vista a Estudiante'
                  : 'Cambiar vista a Administrador',
            ),
          ),
        ],
        if (widget.onLogout != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('logout_button'),
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ],
    );
  }

  Widget _buildFloatingBottomNav(int activeTab) {
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: LibraryPalette.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: LibraryPalette.border),
              boxShadow: [
                BoxShadow(
                  color: LibraryPalette.primaryDark.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavPillItem(
                  key: const Key('nav_catalog'),
                  icon: Icons.home_rounded,
                  label: 'Catálogo',
                  selected: activeTab == 0,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _NavPillItem(
                  key: const Key('nav_loans'),
                  icon: Icons.bookmark_rounded,
                  label: 'Préstamos',
                  selected: activeTab == 1,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                if (_isAdmin)
                  _NavPillItem(
                    key: const Key('nav_panel'),
                    icon: Icons.dashboard_rounded,
                    label: 'Panel',
                    selected: activeTab == 3,
                    onTap: () => setState(() => _tabIndex = 3),
                  ),
                _NavPillItem(
                  key: const Key('nav_account'),
                  icon: Icons.person_rounded,
                  label: 'Cuenta',
                  selected: activeTab == 2,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bienvenido a,',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: LibraryPalette.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Tu Biblioteca',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: LibraryPalette.primaryDark,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: LibraryPalette.softMint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${widget.store.books.length} libros',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: LibraryPalette.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _CircleHeaderIcon(
          icon: Icons.menu_book_rounded,
          onTap: () {
            setState(() => _filter = _CatalogFilter.all);
          },
          tooltip: 'Catálogo local',
        ),
        const SizedBox(width: 8),
        _CircleHeaderIcon(
          icon: Icons.public_rounded,
          onTap: () {
            setState(() => _filter = _CatalogFilter.openLibrary);
          },
          tooltip: 'Open Library',
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      decoration: InputDecoration(
        hintText: _filter == _CatalogFilter.openLibrary
            ? 'Buscar en Open Library (ej. hobbit)...'
            : 'Buscar por título, autor o categoría...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: LibraryPalette.primaryDark,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            : null,
      ),
    );
  }

  Widget _buildShelfCarousel() {
    final localPreview = widget.store.books.take(4).toList();
    final externalPreview = widget.store.searchExternal('').take(4).toList();

    return SizedBox(
      height: 152,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _ShelfHighlightCard(
            title: 'Catálogo Local',
            subtitle: '${widget.store.books.length} títulos registrados',
            tintColor: LibraryPalette.shelfTint,
            selected: _filter != _CatalogFilter.openLibrary,
            covers: localPreview
                .map((b) => _MiniCoverData(title: b.title, url: b.coverUrl))
                .toList(),
            onTap: () => setState(() => _filter = _CatalogFilter.all),
          ),
          const SizedBox(width: 12),
          _ShelfHighlightCard(
            title: 'Open Library',
            subtitle: 'Explorar metadatos externos',
            tintColor: LibraryPalette.shelfTintAlt,
            selected: _filter == _CatalogFilter.openLibrary,
            covers: externalPreview
                .map((b) => _MiniCoverData(title: b.title, url: b.coverUrl))
                .toList(),
            onTap: () => setState(() => _filter = _CatalogFilter.openLibrary),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'Todos',
            selected: _filter == _CatalogFilter.all,
            onTap: () => setState(() => _filter = _CatalogFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Disponibles',
            selected: _filter == _CatalogFilter.available,
            onTap: () => setState(() => _filter = _CatalogFilter.available),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Open Library',
            selected: _filter == _CatalogFilter.openLibrary,
            onTap: () => setState(() => _filter = _CatalogFilter.openLibrary),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalBooksGrid(List<LibraryBook> books) {
    if (books.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: _EmptyStateCard(
            icon: Icons.search_off_rounded,
            title: 'Sin coincidencias en el catálogo',
            subtitle:
                'Prueba con otro término o revisa los resultados de Open Library.',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          final book = books[index];
          final available = widget.store.availableCopies(book);
          return _BookGridCard(
            book: book,
            availableCopies: available,
            onTap: () => _openBookDetails(book),
          );
        }, childCount: books.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.58,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
      ),
    );
  }

  Widget _buildOpenLibraryList(List<ExternalBookResult> results) {
    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: _EmptyStateCard(
            icon: Icons.public_off_rounded,
            title: _searchQuery.trim().length == 1
                ? 'Escribe al menos 2 caracteres'
                : 'No encontramos títulos en Open Library',
            subtitle: 'Intenta buscar por título o autor, por ejemplo "Hobbit".',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = results[index];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LibraryPalette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LibraryPalette.border),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  height: 86,
                  child: BookCoverArt(
                    title: item.title,
                    author: item.author,
                    coverUrl: item.coverUrl,
                    tight: true,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: LibraryPalette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: LibraryPalette.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.firstPublishYear != null
                            ? '${item.externalKey} · ${item.firstPublishYear}'
                            : item.externalKey,
                        style: const TextStyle(
                          fontSize: 11,
                          color: LibraryPalette.secondarySage,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isAdmin) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => _runStoreAction(
                      () => widget.store.importExternalBook(item),
                      '"${item.title}" importado al catálogo local.',
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Importar'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CircleHeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _CircleHeaderIcon({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: LibraryPalette.primaryDark,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 19),
        ),
      ),
    );
  }
}

class _MiniCoverData {
  final String title;
  final String? url;

  const _MiniCoverData({required this.title, this.url});
}

class _ShelfHighlightCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color tintColor;
  final bool selected;
  final List<_MiniCoverData> covers;
  final VoidCallback onTap;

  const _ShelfHighlightCard({
    required this.title,
    required this.subtitle,
    required this.tintColor,
    required this.selected,
    required this.covers,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 230,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tintColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? LibraryPalette.primaryDark
                : LibraryPalette.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 44,
              child: Row(
                children: [
                  for (var i = 0; i < covers.length; i++)
                    Padding(
                      padding: EdgeInsets.only(right: i < covers.length - 1 ? 6 : 0),
                      child: SizedBox(
                        width: 32,
                        height: 44,
                        child: BookCoverArt(
                          title: covers[i].title,
                          author: '',
                          coverUrl: covers[i].url,
                          compact: true,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: LibraryPalette.primaryDark,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: LibraryPalette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? LibraryPalette.primaryDark : LibraryPalette.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? LibraryPalette.primaryDark
                : LibraryPalette.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : LibraryPalette.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _BookGridCard extends StatelessWidget {
  final LibraryBook book;
  final int availableCopies;
  final VoidCallback onTap;

  const _BookGridCard({
    required this.book,
    required this.availableCopies,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: LibraryPalette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LibraryPalette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: BookCoverArt(
                      title: book.title,
                      author: book.author,
                      coverUrl: book.coverUrl,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _AvailabilityBadge(
                      available: availableCopies,
                      total: book.copies,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: LibraryPalette.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: LibraryPalette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  final int available;
  final int total;
  final bool compact;

  const _AvailabilityBadge({
    required this.available,
    required this.total,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = available > 0;
    final bg = isAvailable ? LibraryPalette.softMint : LibraryPalette.warningBg;
    final fg = isAvailable
        ? LibraryPalette.primaryDark
        : LibraryPalette.warningText;
    final text = compact
        ? (isAvailable ? '$available disp.' : 'Agotado')
        : (isAvailable
            ? '$available de $total disponibles'
            : 'Sin copias disponibles ($total)');

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isAvailable
              ? LibraryPalette.secondarySage.withValues(alpha: 0.45)
              : LibraryPalette.warningText.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: compact ? 10 : 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LibraryPalette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: LibraryPalette.border),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: LibraryPalette.softMint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: LibraryPalette.primaryDark, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: LibraryPalette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: LibraryPalette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Portada de libro en estilo pasta dura 3D con detección automática de color
/// a partir de la URL de la portada.
class BookCoverArt extends StatefulWidget {
  final String title;
  final String author;
  final String? coverUrl;
  final bool compact;
  final bool tight;

  const BookCoverArt({
    super.key,
    required this.title,
    required this.author,
    this.coverUrl,
    this.compact = false,
    this.tight = false,
  });

  @override
  State<BookCoverArt> createState() => _BookCoverArtState();
}

class _BookCoverArtState extends State<BookCoverArt> {
  static final Map<String, Color> _colorCache = <String, Color>{};

  Color? _detectedColor;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  @override
  void initState() {
    super.initState();
    _resolveCoverColor();
  }

  @override
  void didUpdateWidget(covariant BookCoverArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coverUrl != widget.coverUrl) {
      _detachListener();
      _detectedColor = null;
      _resolveCoverColor();
    }
  }

  @override
  void dispose() {
    _detachListener();
    super.dispose();
  }

  void _detachListener() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
  }

  void _resolveCoverColor() {
    final url = widget.coverUrl?.trim();
    if (url == null || url.isEmpty) return;

    final cached = _colorCache[url];
    if (cached != null) {
      _detectedColor = cached;
      return;
    }

    final stream = NetworkImage(url).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        _extractColorFromImage(url, info.image);
      },
      onError: (_, _) {
        // Silencioso: usa el color de respaldo si la imagen no carga o en tests.
      },
    );
    _imageStream = stream;
    _imageListener = listener;
    stream.addListener(listener);
  }

  Future<void> _extractColorFromImage(String url, ui.Image image) async {
    try {
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final pixelCount = bytes.length ~/ 4;
      if (pixelCount == 0) return;

      final step = (pixelCount ~/ 600).clamp(1, 64);
      int sumR = 0, sumG = 0, sumB = 0, count = 0;
      int fallbackR = 0, fallbackG = 0, fallbackB = 0, fallbackCount = 0;

      for (int i = 0; i < pixelCount; i += step) {
        final offset = i * 4;
        final r = bytes[offset];
        final g = bytes[offset + 1];
        final b = bytes[offset + 2];
        final a = bytes[offset + 3];
        if (a < 180) continue;

        fallbackR += r;
        fallbackG += g;
        fallbackB += b;
        fallbackCount++;

        final maxC = r > g ? (r > b ? r : b) : (g > b ? g : b);
        final minC = r < g ? (r < b ? r : b) : (g < b ? g : b);
        final saturation = maxC == 0 ? 0.0 : (maxC - minC) / maxC;
        final luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0;

        if (saturation > 0.14 && luminance > 0.12 && luminance < 0.88) {
          sumR += r;
          sumG += g;
          sumB += b;
          count++;
        }
      }

      if (count == 0 && fallbackCount == 0) return;
      final avgR = count > 0 ? (sumR ~/ count) : (fallbackR ~/ fallbackCount);
      final avgG = count > 0 ? (sumG ~/ count) : (fallbackG ~/ fallbackCount);
      final avgB = count > 0 ? (sumB ~/ count) : (fallbackB ~/ fallbackCount);

      final raw = Color.fromARGB(255, avgR, avgG, avgB);
      final hsl = HSLColor.fromColor(raw);
      final tuned = hsl
          .withSaturation((hsl.saturation * 1.1).clamp(0.24, 0.72))
          .withLightness(hsl.lightness.clamp(0.32, 0.58))
          .toColor();

      _colorCache[url] = tuned;
      if (mounted) {
        setState(() => _detectedColor = tuned);
      }
    } catch (_) {
      // Mantiene el color de respaldo si falla la lectura de píxeles.
    }
  }

  Color _fallbackColor() {
    final hash = widget.title.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return hash.isEven
        ? LibraryPalette.primaryDark
        : LibraryPalette.secondarySage;
  }

  Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.14, 0.75))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = _detectedColor ?? _fallbackColor();
    final spineColor = _darken(baseColor, 0.12);
    final url = widget.coverUrl?.trim();
    final fallback = _FallbackBookCover(
      title: widget.title,
      author: widget.author,
      baseColor: baseColor,
      compact: widget.compact,
      tight: widget.tight,
    );

    if (widget.compact) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: url == null || url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return fallback;
                },
              ),
      );
    }

    final double pageHeight = widget.tight ? 10.0 : 15.0;
    final double bottomLip = widget.tight ? 3.5 : 4.5;
    final double spineWidth = widget.tight ? 7.0 : 12.0;
    final double radius = widget.tight ? 9.0 : 14.0;
    final double ribbonReserve = widget.tight ? 4.0 : 7.0;
    final double artMargin = widget.tight ? 4.0 : 8.0;

    return Padding(
      padding: EdgeInsets.only(bottom: ribbonReserve),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cuerpo trasero de pasta dura + lomo curvo
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              decoration: BoxDecoration(
                color: spineColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(radius),
                  bottomLeft: Radius.circular(radius),
                  topRight: Radius.circular(radius * 0.55),
                  bottomRight: Radius.circular(radius * 0.55),
                ),
                boxShadow: [
                  BoxShadow(
                    color: spineColor.withValues(alpha: 0.24),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
            ),
          ),
          // Bloque curvo de hojas en la parte inferior
          Positioned(
            left: spineWidth * 0.42,
            right: 2.5,
            bottom: bottomLip,
            height: pageHeight,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F1E7),
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(pageHeight / 2),
                  right: const Radius.circular(3),
                ),
                border: Border.all(
                  color: const Color(0xFFE1D9CA),
                  width: 0.7,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  Divider(
                    height: 1,
                    thickness: 0.6,
                    indent: 8,
                    endIndent: 4,
                    color: Color(0xFFE4DDD0),
                  ),
                  Divider(
                    height: 1,
                    thickness: 0.6,
                    indent: 8,
                    endIndent: 4,
                    color: Color(0xFFE4DDD0),
                  ),
                ],
              ),
            ),
          ),
          // Portada frontal con color detectado y margen interior para la imagen
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: pageHeight + bottomLip - 1,
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(radius),
                bottomLeft: Radius.circular(radius * 0.85),
                topRight: Radius.circular(radius * 0.55),
                bottomRight: Radius.circular(radius * 0.45),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          baseColor,
                          _darken(baseColor, 0.05),
                        ],
                      ),
                    ),
                  ),
                  // Imagen de portada con margen interior y sin recortar
                  Positioned(
                    top: artMargin,
                    bottom: artMargin,
                    left: spineWidth + artMargin * 0.5,
                    right: artMargin,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        widget.tight ? 4 : 6,
                      ),
                      child: url == null || url.isEmpty
                          ? fallback
                          : Image.network(
                              url,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => fallback,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return fallback;
                                  },
                            ),
                    ),
                  ),
                  // Pliegue / lomo izquierdo sobre la pasta dura
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: 0,
                    width: spineWidth + 4,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              spineColor.withValues(alpha: 0.65),
                              Colors.black.withValues(alpha: 0.16),
                              Colors.white.withValues(alpha: 0.24),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.45, 0.68, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Listón separador dorado saliendo de las páginas
          if (!widget.tight)
            Positioned(
              right: 12,
              bottom: -ribbonReserve,
              child: const _BookmarkRibbon(width: 15, height: 24),
            ),
        ],
      ),
    );
  }
}

class _BookmarkRibbon extends StatelessWidget {
  final double width;
  final double height;

  const _BookmarkRibbon({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: const _BookmarkRibbonPainter(),
    );
  }
}

class _BookmarkRibbonPainter extends CustomPainter {
  const _BookmarkRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - 5)
      ..lineTo(0, size.height)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF3C368), Color(0xFFDF9B37)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.18), 2, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FallbackBookCover extends StatelessWidget {
  final String title;
  final String author;
  final Color baseColor;
  final bool compact;
  final bool tight;

  const _FallbackBookCover({
    required this.title,
    required this.author,
    required this.baseColor,
    this.compact = false,
    this.tight = false,
  });

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(baseColor);
    final lighter = hsl
        .withLightness((hsl.lightness + 0.08).clamp(0.2, 0.72))
        .toColor();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [baseColor, lighter],
        ),
      ),
      padding: EdgeInsets.all(compact ? 4 : (tight ? 8 : 12)),
      child: compact
          ? const Center(
              child: Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 16,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_stories_rounded,
                  color: Colors.white70,
                  size: tight ? 15 : 20,
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    title,
                    maxLines: tight ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: tight ? 10.5 : 13,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ),
                if (author.isNotEmpty && !tight) ...[
                  const SizedBox(height: 4),
                  Text(
                    author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _AddBookSheet extends StatefulWidget {
  final MockLibraryStore store;

  const _AddBookSheet({required this.store});

  @override
  State<_AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<_AddBookSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _authorCtrl = TextEditingController();
  final TextEditingController _copiesCtrl = TextEditingController(text: '2');
  final TextEditingController _categoryCtrl = TextEditingController(
    text: 'General',
  );
  final TextEditingController _coverCtrl = TextEditingController();
  String? _formError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _copiesCtrl.dispose();
    _categoryCtrl.dispose();
    _coverCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final parsedCopies = int.tryParse(_copiesCtrl.text.trim());
    if (parsedCopies == null) {
      setState(
        () => _formError = 'Ingresa un número entero válido de copias.',
      );
      return;
    }
    try {
      final created = widget.store.addBook(
        title: _titleCtrl.text,
        author: _authorCtrl.text,
        copies: parsedCopies,
        coverUrl: _coverCtrl.text,
        category: _categoryCtrl.text.trim().isEmpty
            ? 'General'
            : _categoryCtrl.text.trim(),
      );
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      setState(() => _formError = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          14,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: LibraryPalette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Agregar libro al catálogo',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: LibraryPalette.primaryDark,
                ),
              ),
              const SizedBox(height: 14),
              if (_formError != null) ...[
                _ErrorBanner(
                  message: _formError!,
                  onDismiss: () => setState(() => _formError = null),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                key: const Key('add_book_title_field'),
                controller: _titleCtrl,
                decoration: const InputDecoration(hintText: 'Título'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('add_book_author_field'),
                controller: _authorCtrl,
                decoration: const InputDecoration(hintText: 'Autor'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('add_book_copies_field'),
                      controller: _copiesCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'Copias'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _categoryCtrl,
                      decoration: const InputDecoration(hintText: 'Categoría'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _coverCtrl,
                decoration: const InputDecoration(
                  hintText: 'URL de portada (opcional)',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('submit_add_book_button'),
                onPressed: _submit,
                child: const Text('Guardar libro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavPillItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavPillItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? LibraryPalette.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 19,
              color: selected ? Colors.white : LibraryPalette.textMuted,
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoanSummaryCard extends StatelessWidget {
  final LibraryLoan loan;
  final LibraryBook? book;
  final LibraryUser? borrower;
  final bool showBorrower;
  final Widget? trailingActions;

  const _LoanSummaryCard({
    required this.loan,
    required this.book,
    required this.borrower,
    required this.showBorrower,
    this.trailingActions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LibraryPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LibraryPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 52,
                height: 74,
                child: BookCoverArt(
                  title: book?.title ?? 'Libro #${loan.bookId}',
                  author: book?.author ?? '',
                  coverUrl: book?.coverUrl,
                  tight: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LoanStatusChip(status: loan.status),
                    const SizedBox(height: 6),
                    Text(
                      book?.title ?? 'Libro #${loan.bookId}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: LibraryPalette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      showBorrower && borrower != null
                          ? '${borrower!.fullName} · ${borrower!.email}'
                          : (book?.author ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: LibraryPalette.textMuted,
                      ),
                    ),
                    if (loan.dueAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Entrega: ${_formatShortDate(loan.dueAt!)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: LibraryPalette.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (trailingActions != null) ...[
            const SizedBox(height: 12),
            trailingActions!,
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LibraryPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LibraryPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: LibraryPalette.softMint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: LibraryPalette.primaryDark),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: LibraryPalette.primaryDark,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: LibraryPalette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanStatusChip extends StatelessWidget {
  final LoanStatus status;

  const _LoanStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      LoanStatus.pending => (
        'Pendiente',
        LibraryPalette.warningBg,
        LibraryPalette.warningText,
      ),
      LoanStatus.approved => (
        'Aprobado',
        LibraryPalette.softMint,
        LibraryPalette.primaryDark,
      ),
      LoanStatus.rejected => (
        'Rechazado',
        LibraryPalette.errorBg,
        LibraryPalette.errorText,
      ),
      LoanStatus.returned => (
        'Devuelto',
        LibraryPalette.background,
        LibraryPalette.textMuted,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

String _formatShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
