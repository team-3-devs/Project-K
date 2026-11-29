import 'package:flutter/material.dart';

import '../models/kora_models.dart';
import '../state/kora_controller.dart';
import '../theme/kora_theme.dart';
import '../widgets/kora_widgets.dart';

class ConnectorsView extends StatelessWidget {
  const ConnectorsView({
    super.key,
    required this.controller,
    required this.palette,
    required this.isDesktopLayout,
  });

  final KoraController controller;
  final KoraPalette palette;
  final bool isDesktopLayout;

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                24, isDesktopLayout ? 32 : 16, 24, 24),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => c.selectTab(TabId.settings),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.cardBg,
                      border:
                          Border.all(color: palette.borderColor, width: 1),
                      boxShadow: palette.cardShadow,
                    ),
                    alignment: Alignment.center,
                    child: KoraSymbolIcon(
                      'arrow_back',
                      size: 22,
                      color: palette.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connectors',
                        style: KoraTypography.headlineLg(palette.onSurface),
                      ),
                      Text(
                        'Link the services you use every day',
                        style:
                            KoraTypography.bodyMd(palette.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...c.connectors.map((connector) {
                  final useAccent = connector.accentBg || connector.connected;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: KoraCard(
                      palette: palette,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: useAccent
                                      ? palette.primaryContainer
                                      : (palette.isDark
                                          ? palette.surfaceContainerHigh
                                          : palette.surfaceContainer),
                                  borderRadius:
                                      BorderRadius.circular(KoraRadii.md),
                                ),
                                alignment: Alignment.center,
                                child: KoraSymbolIcon(
                                  connector.icon,
                                  size: 24,
                                  color: useAccent
                                      ? palette.primary
                                      : palette.onSurface,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          connector.name,
                                          style: KoraTypography.titleMd(
                                              palette.onSurface),
                                        ),
                                        if (connector.connected)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: palette.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      KoraRadii.full),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration:
                                                      const BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: KoraColors.success,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    'Connected',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style:
                                                        KoraTypography.labelSm(
                                                            palette
                                                                .onPrimaryContainer),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      connector.connected &&
                                              connector.accountLabel != null
                                          ? connector.accountLabel!
                                          : connector.description,
                                      style: KoraTypography.bodyMd(
                                          palette.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () => c.toggleConnector(connector.id),
                              child: Container(
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24),
                                decoration: BoxDecoration(
                                  color: connector.connected
                                      ? (palette.isDark
                                          ? palette.surfaceContainerHigh
                                          : palette.surfaceContainer)
                                      : palette.surfaceContainerHigh,
                                  borderRadius:
                                      BorderRadius.circular(KoraRadii.full),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  connector.connected
                                      ? 'Disconnect'
                                      : 'Connect',
                                  style: KoraTypography.labelLg(
                                    connector.connected
                                        ? palette.onSurfaceVariant
                                        : palette.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                // More coming soon (dashed border)
                CustomPaint(
                  painter: _DashedBorderPainter(
                    color: palette.outlineVariant,
                    radius: KoraRadii.xl,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: palette.isDark
                          ? palette.surfaceContainerLow
                          : palette.surfaceContainerLow.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(KoraRadii.xl),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: palette.surfaceContainer,
                            borderRadius: BorderRadius.circular(KoraRadii.md),
                          ),
                          alignment: Alignment.center,
                          child: KoraSymbolIcon(
                            'extension',
                            size: 24,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'More coming soon',
                                style:
                                    KoraTypography.titleMd(palette.onSurface),
                              ),
                              Text(
                                'Todoist, Splitwise, and WhatsApp are on the way.',
                                style: KoraTypography.bodyMd(
                                    palette.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
