import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

class TradingApp extends StatelessWidget {
  const TradingApp({required this.router, super.key});

  static const title = 'Trade';

  final GoRouter router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: title,
    theme: AppTheme.dark,
    routerConfig: router,
  );
}
