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

/// Pantalla de bienvenida, inicio de sesión y registro conectada a la API.
class AuthPage extends StatefulWidget {
  final ApiClient api;
  final ValueChanged<LibraryUser> onAuthenticated;

  const AuthPage({
    super.key,
    required this.api,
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
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() {
      _errorMessage = null;
      _isSubmitting = true;
    });
    try {
      final user = _isRegister
          ? await widget.api.register(
              fullName: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await widget.api.login(
              email: _emailController.text,
              password: _passwordController.text,
            );
      if (!mounted) return;
      widget.onAuthenticated(user);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  _buildHeroStack(),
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
                            enabled: !_isSubmitting,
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
                          enabled: !_isSubmitting,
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
                          enabled: !_isSubmitting,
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
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isRegister
                                          ? 'Crear cuenta'
                                          : 'Continuar',
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStack() {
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
              Positioned(
                left: 18,
                top: 20,
                child: Transform.rotate(
                  angle: -0.14,
                  child: const SizedBox(
                    width: 74,
                    height: 102,
                    child: BookCoverArt(
                      title: '',
                      author: '',
                      compact: true,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 18,
                top: 20,
                child: Transform.rotate(
                  angle: 0.14,
                  child: const SizedBox(
                    width: 74,
                    height: 102,
                    child: BookCoverArt(
                      title: ' ',
                      author: '',
                      compact: true,
                    ),
                  ),
                ),
              ),
              const Positioned(
                top: 8,
                child: SizedBox(
                  width: 84,
                  height: 116,
                  child: BookCoverArt(
                    title: '',
                    author: '',
                    compact: true,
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
  final LibraryUser currentUser;
  final Future<void> Function() onLogout;

  const LibraryPage({
    super.key,
    required this.api,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  _CatalogFilter _filter = _CatalogFilter.all;
  String _searchQuery = '';
  int _tabIndex = 0;

  bool _isLoadingData = false;
  bool _isSearchingExternal = false;
  bool _isMutating = false;
  String? _bannerError;

  List<LibraryBook> _books = const [];
  List<LibraryLoan> _loans = const [];
  List<LibraryUser> _users = const [];
  List<ExternalBookResult> _externalBooks = const [];
  DashboardStats? _dashboardStats;

  LibraryUser get _activeUser => widget.currentUser;
  bool get _isAdmin => _activeUser.role == UserRole.admin;

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    setState(() {
      _isLoadingData = true;
      _bannerError = null;
    });
    try {
      final booksFuture = widget.api.getBooks();
      final loansFuture = _isAdmin
          ? widget.api.getAllLoans()
          : widget.api.getMyLoans();

      if (_isAdmin) {
        final usersFuture = widget.api.getUsers();
        final books = await booksFuture;
        final totalCopies = books.fold<int>(0, (sum, b) => sum + b.copies);
        final dashboardFuture = widget.api.getDashboard(
          totalCopies: totalCopies,
        );
        final loans = await loansFuture;
        final users = await usersFuture;
        final stats = await dashboardFuture;
        if (!mounted) return;
        setState(() {
          _books = books;
          _loans = loans;
          _users = users;
          _dashboardStats = stats;
        });
      } else {
        final books = await booksFuture;
        final loans = await loansFuture;
        if (!mounted) return;
        setState(() {
          _books = books;
          _loans = loans;
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _bannerError = e.message);
    } finally {
      if (mounted) {
        setState(() => _isLoadingData = false);
      }
    }
  }

  Future<void> _searchOpenLibrary() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) {
      setState(() {
        _externalBooks = const [];
        _bannerError = null;
      });
      return;
    }
    setState(() {
      _isSearchingExternal = true;
      _bannerError = null;
    });
    try {
      final results = await widget.api.searchExternalBooks(q);
      if (!mounted) return;
      setState(() => _externalBooks = results);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _externalBooks = const [];
        _bannerError = e.message;
      });
    } finally {
      if (mounted) {
        setState(() => _isSearchingExternal = false);
      }
    }
  }

  int _availableCopies(LibraryBook book) {
    if (!_isAdmin) return book.copies;
    final activeLoans = _loans
        .where((l) => l.bookId == book.id && l.status == LoanStatus.approved)
        .length;
    final remaining = book.copies - activeLoans;
    return remaining < 0 ? 0 : remaining;
  }

  LibraryBook? _findBookById(int id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  LibraryUser? _findUserById(int id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  List<LibraryBook> get _filteredLocalBooks {
    final q = _searchQuery.trim().toLowerCase();
    return _books.where((book) {
      if (_filter == _CatalogFilter.available && _availableCopies(book) <= 0) {
        return false;
      }
      if (q.isEmpty) return true;
      return book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q);
    }).toList();
  }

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

  Future<void> _runAsyncAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_isMutating) return;
    setState(() {
      _isMutating = true;
      _bannerError = null;
    });
    try {
      await action();
      await _refreshAll();
      _showSuccess(successMessage);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _bannerError = e.message);
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  void _openBookDetails(LibraryBook book) {
    int draftCopies = book.copies;
    bool isBusy = false;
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
            final currentBook = _findBookById(book.id) ?? book;
            final available = _availableCopies(currentBook);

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
                                  currentBook.sourceLabel,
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
                              onPressed: (!isBusy && draftCopies > 0)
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
                              onPressed: !isBusy
                                  ? () => setSheetState(() => draftCopies++)
                                  : null,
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
                          onPressed: isBusy
                              ? null
                              : () async {
                                  setSheetState(() {
                                    isBusy = true;
                                    sheetError = null;
                                  });
                                  try {
                                    await widget.api.updateBookCopies(
                                      currentBook.id,
                                      draftCopies,
                                    );
                                    if (!sheetContext.mounted) return;
                                    Navigator.of(sheetContext).pop();
                                    await _refreshAll();
                                    _showSuccess(
                                      'Inventario actualizado para "${currentBook.title}".',
                                    );
                                  } on ApiException catch (e) {
                                    if (!sheetContext.mounted) return;
                                    setSheetState(() {
                                      isBusy = false;
                                      sheetError = e.message;
                                    });
                                  }
                                },
                          child: isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Guardar copias'),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('request_loan_button'),
                          onPressed: isBusy
                              ? null
                              : () async {
                                  setSheetState(() {
                                    isBusy = true;
                                    sheetError = null;
                                  });
                                  try {
                                    await widget.api.requestLoan(
                                      currentBook.id,
                                    );
                                    if (!sheetContext.mounted) return;
                                    Navigator.of(sheetContext).pop();
                                    await _refreshAll();
                                    _showSuccess(
                                      'Solicitud de préstamo enviada para "${currentBook.title}".',
                                    );
                                  } on ApiException catch (e) {
                                    if (!sheetContext.mounted) return;
                                    setSheetState(() {
                                      isBusy = false;
                                      sheetError = e.message;
                                    });
                                  }
                                },
                          child: isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Solicitar préstamo'),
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
      builder: (_) => _AddBookSheet(api: widget.api),
    ).then((created) async {
      if (created != null && mounted) {
        await _refreshAll();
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

    return RefreshIndicator(
      color: LibraryPalette.primaryDark,
      onRefresh: _refreshAll,
      child: CustomScrollView(
        key: const PageStorageKey<String>('catalog_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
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
          if (_isLoadingData &&
              _books.isEmpty &&
              _filter != _CatalogFilter.openLibrary)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(
                    color: LibraryPalette.primaryDark,
                  ),
                ),
              ),
            )
          else if (_filter == _CatalogFilter.openLibrary)
            _buildOpenLibraryList(_externalBooks)
          else
            _buildLocalBooksGrid(localBooks),
          SliverToBoxAdapter(child: SizedBox(height: _isAdmin ? 84 : 28)),
        ],
      ),
    );
  }

  Widget _buildLoansTab() {
    return RefreshIndicator(
      color: LibraryPalette.primaryDark,
      onRefresh: _refreshAll,
      child: ListView(
        key: const PageStorageKey<String>('loans_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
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
          if (_isLoadingData && _loans.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: CircularProgressIndicator(
                  color: LibraryPalette.primaryDark,
                ),
              ),
            )
          else if (_loans.isEmpty)
            const _EmptyStateCard(
              icon: Icons.bookmark_border_rounded,
              title: 'Aún no hay préstamos',
              subtitle: 'Explora el catálogo para solicitar tu primer libro.',
            )
          else
            for (final loan in _loans) ...[
              _LoanSummaryCard(
                loan: loan,
                book: _findBookById(loan.bookId),
                borrower: _findUserById(loan.userId),
                showBorrower: _isAdmin,
                trailingActions: _isAdmin ? _buildAdminLoanActions(loan) : null,
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget? _buildAdminLoanActions(LibraryLoan loan) {
    if (loan.status == LoanStatus.pending) {
      return Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: _isMutating
                  ? null
                  : () => _runAsyncAction(
                      () => widget.api.approveLoan(loan.id),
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
              onPressed: _isMutating
                  ? null
                  : () => _runAsyncAction(
                      () => widget.api.rejectLoan(loan.id),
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
          onPressed: _isMutating
              ? null
              : () => _runAsyncAction(
                  () => widget.api.returnLoan(loan.id),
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
    final totalCopies = _books.fold<int>(0, (sum, b) => sum + b.copies);
    final stats =
        _dashboardStats ??
        DashboardStats(
          totalBooks: _books.length,
          totalCopies: totalCopies,
          activeLoans: _loans
              .where((l) => l.status == LoanStatus.approved)
              .length,
          pendingLoans: _loans
              .where((l) => l.status == LoanStatus.pending)
              .length,
          totalUsers: _users.length,
        );

    return RefreshIndicator(
      color: LibraryPalette.primaryDark,
      onRefresh: _refreshAll,
      child: ListView(
        key: const PageStorageKey<String>('dashboard_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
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
          for (final u in _users) ...[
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
      ),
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
                'Conexión con la API',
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
                    ? 'Token Bearer activo en memoria'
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
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('logout_button'),
          onPressed: () async {
            await widget.onLogout();
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
        ),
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
                      '${_books.length} libros',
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
          icon: Icons.refresh_rounded,
          onTap: _refreshAll,
          tooltip: 'Actualizar catálogo',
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
    final isExternal = _filter == _CatalogFilter.openLibrary;
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('catalog_search_field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            onSubmitted: (_) {
              if (isExternal) {
                _searchOpenLibrary();
              }
            },
            decoration: InputDecoration(
              hintText: isExternal
                  ? 'Buscar en Open Library (ej. hobbit)...'
                  : 'Buscar por título o autor...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: LibraryPalette.primaryDark,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _externalBooks = const [];
                        });
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
            ),
          ),
        ),
        if (isExternal) ...[
          const SizedBox(width: 8),
          FilledButton(
            key: const Key('search_open_library_button'),
            onPressed: _isSearchingExternal ? null : _searchOpenLibrary,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            child: _isSearchingExternal
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Buscar'),
          ),
        ],
      ],
    );
  }

  Widget _buildShelfCarousel() {
    final localPreview = _books.take(4).toList();
    final externalPreview = _externalBooks.take(4).toList();

    return SizedBox(
      height: 152,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _ShelfHighlightCard(
            title: 'Catálogo Local',
            subtitle: '${_books.length} títulos registrados',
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
            subtitle: 'Buscar e importar libros',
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
            title: _books.isEmpty
                ? 'Catálogo vacío'
                : 'Sin coincidencias en el catálogo',
            subtitle: _books.isEmpty
                ? 'Agrega un libro o impórtalo desde Open Library para empezar.'
                : 'Prueba con otro término o busca en Open Library.',
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          final book = books[index];
          final available = _availableCopies(book);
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
    if (_isSearchingExternal) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: CircularProgressIndicator(color: LibraryPalette.primaryDark),
          ),
        ),
      );
    }

    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: _EmptyStateCard(
            icon: Icons.public_rounded,
            title: _searchQuery.trim().isEmpty
                ? 'Explora Open Library'
                : 'Sin resultados externos',
            subtitle:
                'Escribe un título o autor (ej. "the hobbit") y presiona Buscar.',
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
                    onPressed: _isMutating
                        ? null
                        : () => _runAsyncAction(
                            () => widget.api.importExternalBook(item),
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
              child: covers.isEmpty
                  ? const Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: LibraryPalette.primaryDark,
                        size: 28,
                      ),
                    )
                  : Row(
                      children: [
                        for (var i = 0; i < covers.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              right: i < covers.length - 1 ? 6 : 0,
                            ),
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
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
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
                        colors: [baseColor, _darken(baseColor, 0.05)],
                      ),
                    ),
                  ),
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
  final ApiClient api;

  const _AddBookSheet({required this.api});

  @override
  State<_AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<_AddBookSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _authorCtrl = TextEditingController();
  final TextEditingController _copiesCtrl = TextEditingController(text: '2');
  final TextEditingController _coverCtrl = TextEditingController();
  bool _isSubmitting = false;
  String? _formError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _copiesCtrl.dispose();
    _coverCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final parsedCopies = int.tryParse(_copiesCtrl.text.trim());
    if (parsedCopies == null) {
      setState(
        () => _formError = 'Ingresa un número entero válido de copias.',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _formError = null;
    });
    try {
      final created = await widget.api.createBook(
        title: _titleCtrl.text,
        author: _authorCtrl.text,
        copies: parsedCopies,
        coverUrl: _coverCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _formError = e.message;
      });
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
                enabled: !_isSubmitting,
                decoration: const InputDecoration(hintText: 'Título'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('add_book_author_field'),
                controller: _authorCtrl,
                enabled: !_isSubmitting,
                decoration: const InputDecoration(hintText: 'Autor'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('add_book_copies_field'),
                controller: _copiesCtrl,
                enabled: !_isSubmitting,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Copias'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _coverCtrl,
                enabled: !_isSubmitting,
                decoration: const InputDecoration(
                  hintText: 'URL de portada (opcional)',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('submit_add_book_button'),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Guardar libro'),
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
    final title = book?.title ?? loan.bookTitle ?? 'Libro #${loan.bookId}';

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
                  title: title,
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
                      title,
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
                          : (book?.author ?? 'Usuario #${loan.userId}'),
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
