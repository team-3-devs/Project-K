import 'package:flutter/material.dart';

import '../data/initial_state.dart';
import '../models/kora_models.dart';
import '../state/kora_controller.dart';
import '../theme/kora_theme.dart';
import '../widgets/kora_widgets.dart';

class AssistantView extends StatefulWidget {
  const AssistantView({
    super.key,
    required this.controller,
    required this.palette,
    required this.isDesktopLayout,
  });

  final KoraController controller;
  final KoraPalette palette;
  final bool isDesktopLayout;

  @override
  State<AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<AssistantView> {
  final TextEditingController _inputController = TextEditingController();

  static const _chips = [
    (label: "What's on today?", command: "What's on today?"),
    (label: 'Add a task', command: 'Add oat milk to my to-do list'),
    (label: 'Call someone', command: 'Call John'),
    (label: 'Log ₹420', command: 'Spent ₹420 today'),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _handleSend() {
    final trimmed = _inputController.text.trim();
    if (trimmed.isEmpty || widget.controller.isProcessing) return;
    _inputController.clear();
    setState(() {});
    widget.controller.submitCommand(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final palette = widget.palette;

    final displayedTranscript = c.isPaused
        ? '$kAppName is paused'
        : c.voiceListeningActive
            ? (c.liveSpeechText.isNotEmpty
                ? '"${c.liveSpeechText}"'
                : 'Listening...')
            : c.transcript;

    final cardVisible =
        c.showReplyCard || c.isPaused || c.errorMessage != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final isCompact = h < 610;
        final isMedium = h >= 610 && h < 680;

        final topPad = widget.isDesktopLayout ? 32.0 : (isCompact ? 8.0 : 14.0);
        final bottomPad = widget.isDesktopLayout ? 24.0 : 12.0;
        final orbScale = isCompact ? 0.84 : (isMedium ? 0.92 : 1.0);
        final orbGap = isCompact ? 12.0 : (isMedium ? 16.0 : 22.0);
        final centerPadY = isCompact ? 8.0 : 12.0;
        final bottomSectionTop = isCompact ? 8.0 : 14.0;

        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomPad),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (h - bottomPad).clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header: Greeting + Theme Toggle + Orb State Switcher
                Padding(
                  padding: EdgeInsets.fromLTRB(24, topPad, 24, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _getTimeGreeting(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KoraTypography.displayLgMobile(
                                  palette.onSurface),
                            ),
                          ),
                          if (!widget.isDesktopLayout) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: c.toggleTheme,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: palette.surfaceContainer,
                                  border: Border.all(
                                      color: palette.borderColor, width: 1),
                                ),
                                alignment: Alignment.center,
                                child: KoraSymbolIcon(
                                  palette.isDark
                                      ? 'light_mode'
                                      : 'dark_mode',
                                  size: 20,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: palette.surfaceContainer,
                            borderRadius:
                                BorderRadius.circular(KoraRadii.full),
                            border: Border.all(
                                color: palette.borderColor, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: OrbState.values.map((stateKey) {
                              final active = c.orbState == stateKey;
                              final name = stateKey.name;
                              final label =
                                  name[0].toUpperCase() + name.substring(1);
                              return GestureDetector(
                                onTap: () => c.setOrbStatePreview(stateKey),
                                behavior: HitTestBehavior.opaque,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 120),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? (palette.isDark
                                            ? palette.surfaceContainerHigh
                                            : palette.surface)
                                        : Colors.transparent,
                                    borderRadius:
                                        BorderRadius.circular(KoraRadii.full),
                                    boxShadow: active
                                        ? const [
                                            BoxShadow(
                                              color: Color(0x0D000000),
                                              blurRadius: 2,
                                              offset: Offset(0, 1),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Text(
                                    label,
                                    style: KoraTypography.labelSm(
                                      active
                                          ? palette.onSurface
                                          : palette.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Center: Transcript -> Orb -> Reply Card
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 24, vertical: centerPadY),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        constraints:
                            BoxConstraints(minHeight: isCompact ? 36 : 44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        child: Text(
                          displayedTranscript,
                          textAlign: TextAlign.center,
                          style: KoraTypography.bodyLg(
                            c.orbState == OrbState.idle &&
                                    !c.voiceListeningActive
                                ? palette.onSurfaceVariant
                                : palette.onSurface,
                          ),
                        ),
                      ),
                      SizedBox(height: orbGap),
                      KoraVoiceOrb(
                        orbState: c.orbState,
                        isPaused: c.isPaused,
                        palette: palette,
                        scale: orbScale,
                        onTap: c.handleOrbTap,
                      ),
                      SizedBox(height: orbGap),
                      IgnorePointer(
                        ignoring: !cardVisible,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 240),
                          curve: const Cubic(0.2, 0, 0, 1),
                          opacity: cardVisible ? 1.0 : 0.0,
                          child: _buildReplyCard(c, palette),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Controls: Suggestion Chips + Type Instead Input
                Padding(
                  padding: EdgeInsets.fromLTRB(24, bottomSectionTop, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: List.generate(_chips.length, (i) {
                            final chip = _chips[i];
                            return Padding(
                              padding: EdgeInsets.only(
                                  right: i == _chips.length - 1 ? 0 : 8),
                              child: GestureDetector(
                                onTap: c.isProcessing
                                    ? null
                                    : () => c.submitCommand(chip.command),
                                child: Opacity(
                                  opacity: c.isProcessing ? 0.6 : 1.0,
                                  child: Container(
                                    height: isCompact ? 42 : 48,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    decoration: BoxDecoration(
                                      color: palette.cardBg,
                                      borderRadius: BorderRadius.circular(
                                          KoraRadii.full),
                                      border: Border.all(
                                          color: palette.borderColor,
                                          width: 1),
                                      boxShadow: palette.cardShadow,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      chip.label,
                                      style: KoraTypography.labelLg(
                                          palette.onSurface),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
                        decoration: BoxDecoration(
                          color: palette.cardBg,
                          borderRadius:
                              BorderRadius.circular(KoraRadii.full),
                          border: Border.all(
                              color: palette.borderColor, width: 1),
                          boxShadow: palette.cardShadow,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _inputController,
                                onChanged: (_) => setState(() {}),
                                onSubmitted: (_) => _handleSend(),
                                textInputAction: TextInputAction.send,
                                scrollPadding:
                                    const EdgeInsets.only(bottom: 80),
                                style:
                                    KoraTypography.bodyMd(palette.onSurface),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  hintText: c.isPaused
                                      ? '$kAppName is paused...'
                                      : 'Type instead...',
                                  hintStyle: KoraTypography.bodyMd(
                                      palette.onSurfaceVariant),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: (_inputController.text.trim().isEmpty ||
                                      c.isProcessing)
                                  ? null
                                  : _handleSend,
                              child: Opacity(
                                opacity:
                                    (_inputController.text.trim().isEmpty ||
                                            c.isProcessing)
                                        ? 0.45
                                        : 1.0,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: palette.surfaceContainerHigh,
                                  ),
                                  alignment: Alignment.center,
                                  child: KoraSymbolIcon(
                                    'arrow_upward',
                                    size: 20,
                                    color: palette.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReplyCard(KoraController c, KoraPalette palette) {
    final headerIcon = c.errorMessage != null
        ? 'error'
        : c.isPaused
            ? 'pause_circle'
            : 'check_circle';
    final headerIconColor = c.errorMessage != null
        ? palette.error
        : c.isPaused
            ? KoraColors.warning
            : palette.primary;

    final bodyText = c.errorMessage != null
        ? c.errorMessage!
        : c.isPaused
            ? 'Listening and actions are currently paused in Settings.'
            : c.isProcessing
                ? 'Processing your request...'
                : c.replyText;

    return KoraCard(
      palette: palette,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  KoraSymbolIcon(
                    headerIcon,
                    size: 16,
                    color: headerIconColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    kAppName,
                    style: KoraTypography.labelSm(palette.primary),
                  ),
                ],
              ),
              Row(
                children: [
                  if (!c.isPaused &&
                      c.errorMessage == null &&
                      c.replyText.isNotEmpty)
                    GestureDetector(
                      onTap: c.toggleSpeakReply,
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: Center(
                          child: KoraSymbolIcon(
                            c.isSpeakingAloud ? 'volume_off' : 'volume_up',
                            size: 16,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    c.isProcessing ? 'Thinking...' : c.replyTimestamp,
                    style: KoraTypography.labelSm(
                      palette.onSurfaceVariant,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            bodyText,
            style: KoraTypography.bodyMd(palette.onSurface),
          ),
          if (c.isPaused) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: c.resumeAssistant,
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: palette.primaryContainer,
                    borderRadius: BorderRadius.circular(KoraRadii.full),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Resume $kAppName',
                    style: KoraTypography.labelSm(palette.onPrimaryContainer),
                  ),
                ),
              ),
            ),
          ],
          if (!c.isPaused && c.pendingConfirmation != null) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: c.cancelPending,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: palette.isDark
                          ? palette.surfaceContainerHigh
                          : palette.surfaceContainer,
                      borderRadius: BorderRadius.circular(KoraRadii.full),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Cancel',
                      style: KoraTypography.labelSm(palette.onSurfaceVariant),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: c.confirmPending,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: KoraColors.accentHorizontalGradient,
                      borderRadius: BorderRadius.circular(KoraRadii.full),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Confirm',
                      style: KoraTypography.labelSm(KoraColors.lightOnPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (!c.isPaused && c.blockedPermission != null) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => c.selectTab(TabId.settings),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: palette.primaryContainer,
                    borderRadius: BorderRadius.circular(KoraRadii.full),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Open Settings',
                    style: KoraTypography.labelSm(palette.onPrimaryContainer),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
