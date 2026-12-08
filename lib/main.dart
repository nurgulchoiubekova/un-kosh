import 'package:material_ui/material_ui.dart';

import 'repositories/voice_repository.dart';
import 'screens/main_shell_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const UnKoshApp());
}

class UnKoshApp extends StatefulWidget {
  const UnKoshApp({
    super.key,
    this.showWelcomeInitially = true,
    this.repository,
  });

  final bool showWelcomeInitially;
  final VoiceRepository? repository;

  @override
  State<UnKoshApp> createState() => _UnKoshAppState();
}

class _UnKoshAppState extends State<UnKoshApp> {
  late bool _showingWelcome = widget.showWelcomeInitially;
  late final VoiceRepository _repository =
      widget.repository ?? VoiceRepository();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ҮН КОШ — MBANK Кыргызча үн AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _showingWelcome
          ? WelcomeScreen(
              onStart: () => setState(() => _showingWelcome = false),
            )
          : MainShellScreen(repository: _repository),
    );
  }
}
