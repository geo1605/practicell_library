import 'package:material_ui/material_ui.dart';

import 'package:digital_library/core/api.dart';
import 'package:digital_library/features/library_page.dart';

void main() {
  runApp(const DigitalLibraryApp());
}

class DigitalLibraryApp extends StatefulWidget {
  final ApiClient? api;
  final MockLibraryStore? store;

  const DigitalLibraryApp({super.key, this.api, this.store});

  @override
  State<DigitalLibraryApp> createState() => _DigitalLibraryAppState();
}

class _DigitalLibraryAppState extends State<DigitalLibraryApp> {
  late final ApiClient _api;
  late final MockLibraryStore _store;
  LibraryUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiClient();
    _store = widget.store ?? MockLibraryStore();
  }

  void _handleAuthenticated(LibraryUser user) {
    setState(() => _currentUser = user);
  }

  void _handleLogout() {
    _api.clearToken();
    setState(() => _currentUser = null);
  }

  void _handleSwitchUser(LibraryUser user) {
    _api.setToken('mock_${user.role.name}_${user.id}');
    setState(() => _currentUser = user);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biblioteca Digital',
      debugShowCheckedModeBanner: false,
      theme: buildLibraryTheme(),
      home: _currentUser == null
          ? AuthPage(
              api: _api,
              store: _store,
              onAuthenticated: _handleAuthenticated,
            )
          : LibraryPage(
              api: _api,
              store: _store,
              currentUser: _currentUser,
              onLogout: _handleLogout,
              onSwitchUser: _handleSwitchUser,
            ),
    );
  }
}
