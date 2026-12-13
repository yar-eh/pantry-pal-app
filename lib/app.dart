import 'package:flutter/material.dart';

import 'core/theme/pantry_theme.dart';
import 'features/pantry/presentation/pages/pantry_dashboard_page.dart';

class PantryPalApp extends StatelessWidget {
  const PantryPalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PantryPal',
      debugShowCheckedModeBanner: false,
      theme: PantryTheme.lightTheme,
      home: const PantryDashboardPage(),
    );
  }
}
