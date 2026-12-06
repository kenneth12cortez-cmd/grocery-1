import 'package:material_ui/material_ui.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF79CE8D)),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      );
}
