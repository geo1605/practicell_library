import 'package:material_ui/material_ui.dart';

import 'package:digital_library/core/api.dart';
import 'package:digital_library/features/library_page.dart';

void main() {
  runApp(const DigitalLibraryApp());
}

class DigitalLibraryApp extends StatefulWidget {
  const DigitalLibraryApp({super.key});

  @override
  State<DigitalLibraryApp> createState() => _DigitalLibraryAppState();
}

class _DigitalLibraryAppState extends State<DigitalLibraryApp> {
  final ApiClient _api = ApiClient();
  final MockLibraryStore _store = MockLibraryStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biblioteca Digital',
      debugShowCheckedModeBanner: false,
      theme: buildLibraryTheme(),
      home: LibraryPage(api: _api, store: _store),
    );
  }
}
