import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/initial_state.dart';
import '../theme/kora_theme.dart';
import '../widgets/kora_widgets.dart';

class _OnboardingStepData {
  const _OnboardingStepData({
    required this.title,
    required this.body,
    required this.skipLabel,
    required this.ctaLabel,
  });

  final String title;
  final String body;
  final String skipLabel;
  final String ctaLabel;
}

const List<_OnboardingStepData> _steps = [
  _OnboardingStepData(
    title: 'Just say it',
    body:
        'Speak naturally to manage your calendar, to-dos, calls, and daily expenses—or type whenever it’s quiet.',
    skipLabel: 'Skip',
    ctaLabel: 'Continue',
  ),
  _OnboardingStepData(
    title: 'You stay in control',
    body:
        'Choose the exact apps $kAppName can reach, and decide when it should ask you first before taking action.',
    skipLabel: 'Skip',
    ctaLabel: 'Continue',
  ),
  _OnboardingStepData(
    title: 'Private by design',
    body:
        'Your voice commands stay yours, with a one-tap pause switch whenever you want complete quiet.',
    skipLabel: 'Skip',
    ctaLabel: 'Continue',
  ),
  _OnboardingStepData(
    title: 'Hear you clearly',
    body:
        'Allow microphone access so $kAppName can listen when you tap the orb. You can always type instead.',
    skipLabel: 'Not now',
    ctaLabel: 'Allow microphone',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.palette,
    required this.onToggleTheme,
    required this.onComplete,
  });

  final KoraPalette palette;
  final VoidCallback onToggleTheme;
  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  String? _micStatusMessage;
  bool _requestingMic = false;

  Future<void> _handleContinue() async {
    if (_step < _steps.length - 1) {
      setState(() => _step += 1);
      return;
    }

    setState(() {
      _requestingMic = true;
      _micStatusMessage = null;
    });

    try {
      final status = await Permission.microphone.request();
      if (!mounted) return;
      if (status.isGranted) {
        widget.onComplete();
      } else {
        setState(() {
          _micStatusMessage =
              'Microphone access was blocked. You can still type or enable it later.';
        });
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        if (mounted) widget.onComplete();
      }
    } catch (_) {
      if (mounted) widget.onComplete();
    } finally {
      if (mounted) {
        setState(() => _requestingMic = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final current = _steps[_step];

    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompactHeight = constraints.maxHeight < 680;
            final isWide = constraints.maxWidth >= 600;
            final illustrationDiameter = isCompactHeight ? 184.0 : 224.0;
            final centerGap = isCompactHeight ? 20.0 : 32.0;

            final bodyContent = Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top bar: step indicator + theme toggle + subtle Skip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(_steps.length, (idx) {
                          final active = idx == _step;
                          return Padding(
                            padding:
                                EdgeInsets.only(right: idx == 3 ? 0 : 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _step = idx),
                              behavior: HitTestBehavior.opaque,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                width: active ? 24 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(KoraRadii.full),
                                  gradient: active
                                      ? KoraColors.accentHorizontalGradient
                                      : null,
                                  color: active
                                      ? null
                                      : palette.surfaceContainerHighest,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: widget.onToggleTheme,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: KoraSymbolIcon(
                                palette.isDark ? 'light_mode' : 'dark_mode',
                                size: 20,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: widget.onComplete,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              height: 48,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              child: Text(
                                current.skipLabel,
                                style: KoraTypography.labelLg(
                                    palette.onSurfaceVariant),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Center: illustration + headline + body
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KoraOnboardingIllustration(
                              step: _step,
                              palette: palette,
                              diameter: illustrationDiameter,
                            ),
                            SizedBox(height: centerGap),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Column(
                                children: [
                                  Text(
                                    current.title,
                                    textAlign: TextAlign.center,
                                    style: KoraTypography.displayLgMobile(
                                        palette.onSurface),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    current.body,
                                    textAlign: TextAlign.center,
                                    style: KoraTypography.bodyLg(
                                        palette.onSurfaceVariant),
                                  ),
                                  if (_micStatusMessage != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      _micStatusMessage!,
                                      textAlign: TextAlign.center,
                                      style: KoraTypography.bodyMd(
                                          KoraColors.warning),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom: Pill-shaped Continue / Allow microphone button
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: GestureDetector(
                      onTap: _requestingMic ? null : _handleContinue,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 120),
                        opacity: _requestingMic ? 0.7 : 1.0,
                        child: Container(
                          width: double.infinity,
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: BoxDecoration(
                            gradient: KoraColors.accentHorizontalGradient,
                            borderRadius:
                                BorderRadius.circular(KoraRadii.full),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_step == 3) ...[
                                const KoraSymbolIcon(
                                  'mic',
                                  size: 20,
                                  color: KoraColors.lightOnPrimary,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                _requestingMic
                                    ? 'Checking microphone...'
                                    : current.ctaLabel,
                                style: KoraTypography.labelLg(
                                    KoraColors.lightOnPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );

            if (isWide) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: bodyContent,
                ),
              );
            }
            return bodyContent;
          },
        ),
      ),
    );
  }
}
