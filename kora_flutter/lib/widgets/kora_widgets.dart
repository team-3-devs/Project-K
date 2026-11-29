import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../models/kora_models.dart';
import '../theme/kora_theme.dart';

IconData symbolFromName(String name) {
  switch (name) {
    case 'auto_awesome':
      return Symbols.auto_awesome_rounded;
    case 'history':
      return Symbols.history_rounded;
    case 'settings':
      return Symbols.settings_rounded;
    case 'light_mode':
      return Symbols.light_mode_rounded;
    case 'dark_mode':
      return Symbols.dark_mode_rounded;
    case 'mic':
      return Symbols.mic_rounded;
    case 'graphic_eq':
      return Symbols.graphic_eq_rounded;
    case 'pause':
      return Symbols.pause_rounded;
    case 'pause_circle':
      return Symbols.pause_circle_rounded;
    case 'check_circle':
      return Symbols.check_circle_rounded;
    case 'error':
      return Symbols.error_rounded;
    case 'volume_up':
      return Symbols.volume_up_rounded;
    case 'volume_off':
      return Symbols.volume_off_rounded;
    case 'arrow_upward':
      return Symbols.arrow_upward_rounded;
    case 'delete_outline':
      return Symbols.delete_outline_rounded;
    case 'search':
      return Symbols.search_rounded;
    case 'calendar_today':
      return Symbols.calendar_today_rounded;
    case 'call':
      return Symbols.call_rounded;
    case 'account_balance_wallet':
      return Symbols.account_balance_wallet_rounded;
    case 'extension':
      return Symbols.extension_rounded;
    case 'chevron_right':
      return Symbols.chevron_right_rounded;
    case 'replay':
      return Symbols.replay_rounded;
    case 'arrow_back':
      return Symbols.arrow_back_rounded;
    case 'description':
      return Symbols.description_rounded;
    case 'radio_button_unchecked':
      return Symbols.radio_button_unchecked_rounded;
    default:
      return Symbols.auto_awesome_rounded;
  }
}

class KoraSymbolIcon extends StatelessWidget {
  const KoraSymbolIcon(
    this.name, {
    super.key,
    required this.size,
    required this.color,
    this.filled = false,
  });

  final String name;
  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Icon(
      symbolFromName(name),
      size: size,
      color: color,
      fill: filled ? 1.0 : 0.0,
    );
  }
}

class KoraCard extends StatelessWidget {
  const KoraCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = KoraRadii.xl,
  });

  final KoraPalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: palette.borderColor, width: 1),
        boxShadow: palette.cardShadow,
      ),
      child: padding == EdgeInsets.zero
          ? child
          : Padding(padding: padding, child: child),
    );
  }
}

class KoraGradientSwitch extends StatelessWidget {
  const KoraGradientSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.palette,
  });

  final bool value;
  final VoidCallback onChanged;
  final KoraPalette palette;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        width: 56,
        height: 32,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(KoraRadii.full),
          gradient: value ? KoraColors.accentHorizontalGradient : null,
          color: value ? null : palette.surfaceContainerHighest,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value
                  ? KoraColors.lightSurface
                  : (palette.isDark
                      ? palette.onSurfaceVariant
                      : KoraColors.lightSurface),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KoraSegmentedTwoOption extends StatelessWidget {
  const KoraSegmentedTwoOption({
    super.key,
    required this.palette,
    required this.leftLabel,
    required this.rightLabel,
    required this.isLeftSelected,
    required this.onSelectLeft,
    required this.onSelectRight,
  });

  final KoraPalette palette;
  final String leftLabel;
  final String rightLabel;
  final bool isLeftSelected;
  final VoidCallback onSelectLeft;
  final VoidCallback onSelectRight;

  @override
  Widget build(BuildContext context) {
    final trackColor = palette.isDark
        ? palette.surfaceContainerHigh
        : palette.surfaceContainer;
    final activeBg = palette.isDark
        ? palette.surfaceContainerHighest
        : palette.surface;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(KoraRadii.full),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: leftLabel,
              selected: isLeftSelected,
              activeBg: activeBg,
              palette: palette,
              onTap: onSelectLeft,
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: rightLabel,
              selected: !isLeftSelected,
              activeBg: activeBg,
              palette: palette,
              onTap: onSelectRight,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeBg;
  final KoraPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(KoraRadii.full),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: KoraTypography.labelSm(
            selected ? palette.onSurface : palette.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class KoraBottomNav extends StatelessWidget {
  const KoraBottomNav({
    super.key,
    required this.activeTab,
    required this.onSelectTab,
    required this.palette,
  });

  final TabId activeTab;
  final ValueChanged<TabId> onSelectTab;
  final KoraPalette palette;

  @override
  Widget build(BuildContext context) {
    final effective =
        activeTab == TabId.connectors ? TabId.settings : activeTab;

    const items = [
      (id: TabId.assistant, label: 'Assistant', icon: 'auto_awesome'),
      (id: TabId.history, label: 'History', icon: 'history'),
      (id: TabId.settings, label: 'Settings', icon: 'settings'),
    ];

    final navBg = palette.isDark
        ? palette.surfaceContainerLow.withOpacity(0.95)
        : palette.surface.withOpacity(0.95);

    return Container(
      decoration: BoxDecoration(
        color: navBg,
        border: Border(
          top: BorderSide(color: palette.borderColor, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: items.map((item) {
              final isActive = effective == item.id;
              final fg =
                  isActive ? palette.primary : palette.onSurfaceVariant;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelectTab(item.id),
                  behavior: HitTestBehavior.opaque,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? palette.primaryContainer
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(KoraRadii.full),
                          ),
                          child: KoraSymbolIcon(
                            item.icon,
                            size: 20,
                            color: fg,
                            filled: isActive,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          style: KoraTypography.labelSm(fg),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class KoraVoiceOrb extends StatefulWidget {
  const KoraVoiceOrb({
    super.key,
    required this.orbState,
    required this.isPaused,
    required this.palette,
    required this.onTap,
    this.scale = 1.0,
  });

  final OrbState orbState;
  final bool isPaused;
  final KoraPalette palette;
  final VoidCallback onTap;
  final double scale;

  @override
  State<KoraVoiceOrb> createState() => _KoraVoiceOrbState();
}

class _KoraVoiceOrbState extends State<KoraVoiceOrb>
    with TickerProviderStateMixin {
  late final AnimationController _rippleController;
  late final AnimationController _waveController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeRipple = widget.orbState != OrbState.idle && !widget.isPaused;
    final s = widget.scale;

    return SizedBox(
      width: 192 * s,
      height: 192 * s,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ambient glow
          AnimatedOpacity(
            duration: const Duration(milliseconds: 240),
            opacity: widget.isPaused ? 0.2 : 1.0,
            child: Container(
              width: 144 * s,
              height: 144 * s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: KoraColors.accentStart.withOpacity(0.22),
                    blurRadius: 48 * s,
                    spreadRadius: 8 * s,
                  ),
                  BoxShadow(
                    color: KoraColors.accentEnd.withOpacity(0.18),
                    blurRadius: 56 * s,
                    spreadRadius: 4 * s,
                  ),
                ],
              ),
            ),
          ),

          // Outer ripple 1 (or static ring when idle/paused)
          if (!activeRipple)
            Container(
              width: 160 * s,
              height: 160 * s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: KoraColors.accentStart.withOpacity(0.35 * 0.25),
                  width: 1,
                ),
              ),
            )
          else ...[
            _RippleRing(
              controller: _rippleController,
              phaseOffset: 0.0,
              baseSize: 160 * s,
              color: KoraColors.accentStart.withOpacity(0.35),
            ),
            _RippleRing(
              controller: _rippleController,
              phaseOffset: 0.5,
              baseSize: 184 * s,
              color: KoraColors.accentEnd.withOpacity(0.25),
            ),
          ],

          // Center Orb Button
          GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              scale: _pressed ? 0.95 : 1.0,
              child: Container(
                width: 112 * s,
                height: 112 * s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient:
                      widget.isPaused ? null : KoraColors.accentGradient,
                  color: widget.isPaused
                      ? widget.palette.surfaceContainerHighest
                      : null,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.20),
                    width: 1,
                  ),
                  boxShadow: widget.isPaused
                      ? null
                      : [
                          BoxShadow(
                            color: KoraColors.accentStart.withOpacity(0.25),
                            blurRadius: 24 * s,
                            offset: Offset(0, 10 * s),
                          ),
                        ],
                ),
                alignment: Alignment.center,
                child: _buildOrbInner(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrbInner() {
    if (widget.isPaused) {
      return KoraSymbolIcon(
        'pause',
        size: 36,
        color: widget.palette.onSurfaceVariant,
      );
    }
    if (widget.orbState == OrbState.idle) {
      return const KoraSymbolIcon(
        'mic',
        size: 36,
        color: KoraColors.lightOnPrimary,
      );
    }
    if (widget.orbState == OrbState.listening) {
      const heights = [16.0, 28.0, 20.0, 32.0, 16.0];
      const delays = [0.0, 150 / 1100, 300 / 1100, 450 / 1100, 600 / 1100];
      return AnimatedBuilder(
        animation: _waveController,
        builder: (context, _) {
          return SizedBox(
            height: 32,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(5, (i) {
                final t = (_waveController.value - delays[i]) % 1.0;
                final wave = 0.45 +
                    0.55 * (0.5 - 0.5 * math.cos(t * 2 * math.pi));
                return Padding(
                  padding: EdgeInsets.only(right: i == 4 ? 0 : 6),
                  child: Transform.scale(
                    scaleY: wave,
                    child: Container(
                      width: 4,
                      height: heights[i],
                      decoration: BoxDecoration(
                        color: KoraColors.lightOnPrimary,
                        borderRadius: BorderRadius.circular(KoraRadii.full),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      );
    }
    return const KoraSymbolIcon(
      'graphic_eq',
      size: 36,
      color: KoraColors.lightOnPrimary,
    );
  }
}

class _RippleRing extends StatelessWidget {
  const _RippleRing({
    required this.controller,
    required this.phaseOffset,
    required this.baseSize,
    required this.color,
  });

  final AnimationController controller;
  final double phaseOffset;
  final double baseSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final rawT = (controller.value + phaseOffset) % 1.0;
        final t = const Cubic(0.2, 0.0, 0.0, 1.0).transform(rawT);
        final scale = 0.92 + (1.45 - 0.92) * t;
        final opacity = 0.45 * (1.0 - t);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Container(
              width: baseSize,
              height: baseSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1),
              ),
            ),
          ),
        );
      },
    );
  }
}

class KoraOnboardingIllustration extends StatelessWidget {
  const KoraOnboardingIllustration({
    super.key,
    required this.step,
    required this.palette,
    this.diameter = 224,
  });

  final int step;
  final KoraPalette palette;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final innerRatio = diameter / 224.0;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.isDark
            ? palette.surfaceContainer
            : palette.surfaceContainerLow,
        border: palette.isDark
            ? null
            : Border.all(
                color: palette.outlineVariant.withOpacity(0.4),
                width: 1,
              ),
      ),
      alignment: Alignment.center,
      child: step == 3
          ? Container(
              width: 112 * innerRatio,
              height: 112 * innerRatio,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: KoraColors.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: KoraColors.accentStart.withOpacity(0.25),
                    blurRadius: 24 * innerRatio,
                    offset: Offset(0, 10 * innerRatio),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: KoraSymbolIcon(
                'mic',
                size: 48 * innerRatio,
                color: KoraColors.lightOnPrimary,
              ),
            )
          : CustomPaint(
              size: Size(176 * innerRatio, 176 * innerRatio),
              painter: _OnboardingVectorPainter(
                step: step,
                isDark: palette.isDark,
              ),
            ),
    );
  }
}

class _OnboardingVectorPainter extends CustomPainter {
  _OnboardingVectorPainter({required this.step, required this.isDark});

  final int step;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200.0;
    canvas.save();
    canvas.scale(s, s);

    if (step == 0) {
      final grad18 = const LinearGradient(
        begin: Alignment(-0.6, -0.7),
        end: Alignment(0.7, 0.7),
        colors: [Color(0x2E4F46E5), Color(0x2E7C3AED)],
      ).createShader(const Rect.fromLTWH(0, 0, 200, 200));

      final grad32 = const LinearGradient(
        begin: Alignment(-0.6, -0.7),
        end: Alignment(0.7, 0.7),
        colors: [Color(0x524F46E5), Color(0x527C3AED)],
      ).createShader(const Rect.fromLTWH(0, 0, 200, 200));

      final grad = const LinearGradient(
        begin: Alignment(-0.6, -0.7),
        end: Alignment(0.7, 0.7),
        colors: [KoraColors.accentStart, KoraColors.accentEnd],
      ).createShader(const Rect.fromLTWH(0, 0, 200, 200));

      canvas.drawCircle(
        const Offset(100, 100),
        84,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..shader = grad18,
      );
      canvas.drawCircle(
        const Offset(100, 100),
        64,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..shader = grad32,
      );
      canvas.drawCircle(
        const Offset(100, 100),
        44,
        Paint()..shader = grad,
      );

      final barSoft = Paint()..color = Colors.white.withOpacity(0.9);
      final barFull = Paint()..color = Colors.white;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(86, 92, 4, 16), const Radius.circular(2)),
          barSoft);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(94, 84, 4, 32), const Radius.circular(2)),
          barFull);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(102, 88, 4, 24), const Radius.circular(2)),
          barFull);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(110, 94, 4, 12), const Radius.circular(2)),
          barSoft);
    } else if (step == 1) {
      final grad = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [KoraColors.accentStart, KoraColors.accentEnd],
      ).createShader(const Rect.fromLTWH(44, 54, 112, 36));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 54, 112, 36), const Radius.circular(18)),
        Paint()..shader = grad,
      );
      canvas.drawCircle(
          const Offset(138, 72), 12, Paint()..color = Colors.white);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 110, 112, 36), const Radius.circular(18)),
        Paint()
          ..color = isDark ? const Color(0xFF26262E) : const Color(0xFFE6E6EC),
      );
      canvas.drawCircle(
        const Offset(62, 128),
        12,
        Paint()..color = isDark ? const Color(0xFFA1A1AA) : Colors.white,
      );
    } else if (step == 2) {
      final grad = const LinearGradient(
        begin: Alignment(-0.6, -0.8),
        end: Alignment(0.6, 0.8),
        colors: [KoraColors.accentStart, KoraColors.accentEnd],
      ).createShader(const Rect.fromLTWH(48, 38, 104, 132));

      final shield = Path()
        ..moveTo(100, 38)
        ..lineTo(152, 60)
        ..lineTo(152, 102)
        ..cubicTo(152, 134.5, 129.8, 162.4, 100, 170)
        ..cubicTo(70.2, 162.4, 48, 134.5, 48, 102)
        ..lineTo(48, 60)
        ..close();

      canvas.drawPath(
        shield,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment(-0.6, -0.8),
            end: Alignment(0.6, 0.8),
            colors: [
              Color(0x2E4F46E5),
              Color(0x2E7C3AED),
            ],
          ).createShader(const Rect.fromLTWH(48, 38, 104, 132)),
      );
      canvas.drawPath(
        shield,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..shader = grad,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(82, 92, 36, 30), const Radius.circular(8)),
        Paint()..shader = grad,
      );

      final shackle = Path()
        ..moveTo(89, 92)
        ..lineTo(89, 83)
        ..arcToPoint(const Offset(111, 83),
            radius: const Radius.circular(11), clockwise: true)
        ..lineTo(111, 92);
      canvas.drawPath(
        shackle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..shader = grad,
      );

      canvas.drawCircle(
          const Offset(100, 107), 3.5, Paint()..color = Colors.white);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OnboardingVectorPainter oldDelegate) =>
      oldDelegate.step != step || oldDelegate.isDark != isDark;
}
