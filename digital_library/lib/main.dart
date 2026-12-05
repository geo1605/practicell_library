import 'package:material_ui/material_ui.dart';

import 'package:digital_library/core/api.dart';
import 'package:digital_library/features/library_page.dart';

void main() {
  runApp(const DigitalLibraryApp());
}

class DigitalLibraryApp extends StatefulWidget {
  final ApiClient? api;

  const DigitalLibraryApp({super.key, this.api});

  @override
  State<DigitalLibraryApp> createState() => _DigitalLibraryAppState();
}

class _DigitalLibraryAppState extends State<DigitalLibraryApp> {
  late final ApiClient _api;
  LibraryUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiClient();
  }

  void _handleAuthenticated(LibraryUser user) {
    setState(() => _currentUser = user);
  }

  Future<void> _handleLogout() async {
    await _api.logout();
    if (!mounted) return;
    setState(() => _currentUser = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biblioteca Digital',
      debugShowCheckedModeBanner: false,
      theme: buildLibraryTheme(),
      home: _currentUser == null
          ? AuthPage(api: _api, onAuthenticated: _handleAuthenticated)
          : LibraryPage(
              api: _api,
              currentUser: _currentUser!,
              onLogout: _handleLogout,
            ),
    );
  }
}
