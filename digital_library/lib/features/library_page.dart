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

class LibraryPage extends StatefulWidget {
  final ApiClient api;
  final MockLibraryStore store;
  final LibraryUser? currentUser;
  final VoidCallback? onLogout;

  const LibraryPage({
    super.key,
    required this.api,
    required this.store,
    this.currentUser,
    this.onLogout,
  });

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  _CatalogFilter _filter = _CatalogFilter.all;
  String _searchQuery = '';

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
    final available = widget.store.availableCopies(book);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LibraryPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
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
                        title: book.title,
                        author: book.author,
                        coverUrl: book.coverUrl,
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
                              book.category,
                              style: const TextStyle(
                                color: LibraryPalette.primaryDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: LibraryPalette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            book.author,
                            style: const TextStyle(
                              fontSize: 14,
                              color: LibraryPalette.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _AvailabilityBadge(
                            available: available,
                            total: book.copies,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (book.externalKey != null) ...[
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
                            'Open Library: ${book.externalKey}',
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
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localBooks = _filteredLocalBooks;
    final externalBooks = _filteredExternalBooks;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: CustomScrollView(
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
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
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

/// Portada de libro con fallback estilizado en tonos verdes cuando no hay red.
class BookCoverArt extends StatelessWidget {
  final String title;
  final String author;
  final String? coverUrl;
  final bool compact;

  const BookCoverArt({
    super.key,
    required this.title,
    required this.author,
    this.coverUrl,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = _FallbackBookCover(
      title: title,
      author: author,
      compact: compact,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 8 : 14),
      child: coverUrl == null || coverUrl!.trim().isEmpty
          ? fallback
          : Image.network(
              coverUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return fallback;
              },
            ),
    );
  }
}

class _FallbackBookCover extends StatelessWidget {
  final String title;
  final String author;
  final bool compact;

  const _FallbackBookCover({
    required this.title,
    required this.author,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final hash = title.codeUnits.fold<int>(0, (acc, c) => acc + c);
    final useDark = hash.isEven;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: useDark
              ? const [LibraryPalette.primaryDark, Color(0xFF2F6B54)]
              : const [LibraryPalette.secondarySage, Color(0xFF5D8747)],
        ),
      ),
      padding: EdgeInsets.all(compact ? 4 : 12),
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
                const Icon(
                  Icons.auto_stories_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                if (author.isNotEmpty) ...[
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
