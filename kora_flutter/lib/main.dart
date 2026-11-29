import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/kora_models.dart';
import 'screens/assistant_view.dart';
import 'screens/connectors_view.dart';
import 'screens/desktop_workspace_panel.dart';
import 'screens/history_view.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_view.dart';
import 'state/kora_controller.dart';
import 'theme/kora_theme.dart';
import 'widgets/kora_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KoraApp());
}

class KoraApp extends StatefulWidget {
  const KoraApp({super.key});

  @override
  State<KoraApp> createState() => _KoraAppState();
}

class _KoraAppState extends State<KoraApp> {
  final KoraController _controller = KoraController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final palette = KoraPalette.of(_controller.isDark);
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                palette.isDark ? Brightness.light : Brightness.dark,
            statusBarBrightness:
                palette.isDark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: palette.isDark
                ? KoraColors.darkSurfaceContainerLow
                : KoraColors.lightSurface,
            systemNavigationBarIconBrightness:
                palette.isDark ? Brightness.light : Brightness.dark,
          ),
        );

        return MaterialApp(
          title: 'Kora — Personal Voice Assistant',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: palette.isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: palette.background,
          ),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final clampedScaler = mq.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.15,
            );
            return MediaQuery(
              data: mq.copyWith(textScaler: clampedScaler),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: _controller.onboardingComplete
              ? _MainShell(controller: _controller, palette: palette)
              : OnboardingScreen(
                  palette: palette,
                  onToggleTheme: _controller.toggleTheme,
                  onComplete: _controller.completeOnboarding,
                ),
        );
      },
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({
    required this.controller,
    required this.palette,
  });

  final KoraController controller;
  final KoraPalette palette;

  Widget _buildActiveTab(bool isDesktop) {
    switch (controller.activeTab) {
      case TabId.assistant:
        return AssistantView(
          controller: controller,
          palette: palette,
          isDesktopLayout: isDesktop,
        );
      case TabId.history:
        return HistoryView(
          controller: controller,
          palette: palette,
          isDesktopLayout: isDesktop,
        );
      case TabId.settings:
        return SettingsView(
          controller: controller,
          palette: palette,
          isDesktopLayout: isDesktop,
        );
      case TabId.connectors:
        return ConnectorsView(
          controller: controller,
          palette: palette,
          isDesktopLayout: isDesktop,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final isTabletPortrait =
            constraints.maxWidth >= 600 && constraints.maxWidth < 1024;

        if (!isDesktop) {
          final content = Column(
            children: [
              Expanded(child: _buildActiveTab(false)),
              if (controller.activeTab != TabId.connectors)
                KoraBottomNav(
                  activeTab: controller.activeTab,
                  onSelectTab: controller.selectTab,
                  palette: palette,
                ),
            ],
          );

          return Scaffold(
            backgroundColor: palette.background,
            body: SafeArea(
              bottom: false,
              child: isTabletPortrait
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: content,
                      ),
                    )
                  : content,
            ),
          );
        }

        // Wide tablet / desktop layout matching lg: two-column shell
        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1152),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 384,
                        margin: const EdgeInsets.symmetric(vertical: 24),
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: BorderRadius.circular(KoraRadii.md),
                          border: Border.all(
                            color: palette.borderColor,
                            width: 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Expanded(child: _buildActiveTab(true)),
                            if (controller.activeTab != TabId.connectors)
                              KoraBottomNav(
                                activeTab: controller.activeTab,
                                onSelectTab: controller.selectTab,
                                palette: palette,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 40),
                      Expanded(
                        child: DesktopWorkspacePanel(
                          controller: controller,
                          palette: palette,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
