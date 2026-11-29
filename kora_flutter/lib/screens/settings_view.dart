import 'package:flutter/material.dart';

import '../models/kora_models.dart';
import '../state/kora_controller.dart';
import '../theme/kora_theme.dart';
import '../widgets/kora_widgets.dart';

class _AppRowMeta {
  const _AppRowMeta({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.icon,
  });

  final PermissionKey key;
  final String label;
  final String subtitle;
  final String icon;
}

const List<_AppRowMeta> _appRows = [
  _AppRowMeta(
    key: PermissionKey.calendar,
    label: 'Calendar',
    subtitle: 'View and add events',
    icon: 'calendar_today',
  ),
  _AppRowMeta(
    key: PermissionKey.todos,
    label: 'To-do list',
    subtitle: 'Add and check off tasks',
    icon: 'check_circle',
  ),
  _AppRowMeta(
    key: PermissionKey.phone,
    label: 'Phone',
    subtitle: 'Place calls to contacts',
    icon: 'call',
  ),
  _AppRowMeta(
    key: PermissionKey.expenses,
    label: 'Expenses',
    subtitle: 'Log daily spending',
    icon: 'account_balance_wallet',
  ),
];

const List<({ConfirmPolicyKey key, String label})> _policyRows = [
  (key: ConfirmPolicyKey.sendingMessages, label: 'Sending messages'),
  (key: ConfirmPolicyKey.makingCalls, label: 'Making calls'),
  (key: ConfirmPolicyKey.deletingItems, label: 'Deleting items'),
];

class SettingsView extends StatelessWidget {
  const SettingsView({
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
    final connectedCount = c.connectedCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                24, isDesktopLayout ? 32 : 16, 24, 16),
            child: Text(
              'Settings',
              style: KoraTypography.headlineLg(palette.onSurface),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pause assistant kill switch
                KoraCard(
                  palette: palette,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.isDark
                              ? palette.surfaceContainerHigh
                              : palette.surfaceContainer,
                        ),
                        alignment: Alignment.center,
                        child: KoraSymbolIcon(
                          'pause_circle',
                          size: 22,
                          color: palette.onSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pause assistant',
                              style: KoraTypography.titleMd(palette.onSurface),
                            ),
                            Text(
                              'Stop listening and all actions',
                              style: KoraTypography.bodyMd(
                                  palette.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      KoraGradientSwitch(
                        value: c.isPaused,
                        onChanged: c.togglePaused,
                        palette: palette,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Apps the assistant can use
                Text(
                  'Apps the assistant can use',
                  style: KoraTypography.headlineMd(palette.onSurface),
                ),
                const SizedBox(height: 12),
                KoraCard(
                  palette: palette,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: List.generate(_appRows.length, (i) {
                      final row = _appRows[i];
                      final granted = c.permissions[row.key] ?? false;
                      return Column(
                        children: [
                          if (i > 0)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: palette.dividerColor,
                            ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 64),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 120),
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: granted
                                          ? palette.primaryContainer
                                          : (palette.isDark
                                              ? palette.surfaceContainerHigh
                                              : palette.surfaceContainer),
                                      borderRadius: BorderRadius.circular(
                                          KoraRadii.md),
                                    ),
                                    alignment: Alignment.center,
                                    child: KoraSymbolIcon(
                                      row.icon,
                                      size: 22,
                                      color: granted
                                          ? palette.primary
                                          : palette.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              row.label,
                                              style: KoraTypography.titleMd(
                                                  palette.onSurface),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: granted
                                                    ? palette.primaryContainer
                                                    : (palette.isDark
                                                        ? palette
                                                            .surfaceContainerHigh
                                                        : palette
                                                            .surfaceContainer),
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
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: granted
                                                          ? KoraColors.success
                                                          : KoraColors.warning,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: Text(
                                                      granted
                                                          ? 'Granted'
                                                          : 'Needs access',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: KoraTypography
                                                          .labelSm(
                                                        granted
                                                            ? palette
                                                                .onPrimaryContainer
                                                            : palette
                                                                .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          row.subtitle,
                                          style: KoraTypography.bodyMd(
                                              palette.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  KoraGradientSwitch(
                                    value: granted,
                                    onChanged: () =>
                                        c.togglePermission(row.key),
                                    palette: palette,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 24),

                // Ask before doing
                Text(
                  'Ask before doing',
                  style: KoraTypography.headlineMd(palette.onSurface),
                ),
                const SizedBox(height: 12),
                KoraCard(
                  palette: palette,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: List.generate(_policyRows.length, (i) {
                      final policy = _policyRows[i];
                      final val = c.askBeforeDoing[policy.key] ??
                          ConfirmPolicyValue.askFirst;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (i > 0)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: palette.dividerColor,
                            ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  policy.label,
                                  style: KoraTypography.titleMd(
                                      palette.onSurface),
                                ),
                                const SizedBox(height: 10),
                                KoraSegmentedTwoOption(
                                  palette: palette,
                                  leftLabel: 'Ask first',
                                  rightLabel: 'Always allow',
                                  isLeftSelected:
                                      val == ConfirmPolicyValue.askFirst,
                                  onSelectLeft: () => c.changeConfirmPolicy(
                                    policy.key,
                                    ConfirmPolicyValue.askFirst,
                                  ),
                                  onSelectRight: () => c.changeConfirmPolicy(
                                    policy.key,
                                    ConfirmPolicyValue.alwaysAllow,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 24),

                // Services & appearance
                Text(
                  'Services & appearance',
                  style: KoraTypography.headlineMd(palette.onSurface),
                ),
                const SizedBox(height: 12),
                KoraCard(
                  palette: palette,
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Connectors row
                      InkWell(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(KoraRadii.xl)),
                        onTap: () => c.selectTab(TabId.connectors),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: palette.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(KoraRadii.md),
                                ),
                                alignment: Alignment.center,
                                child: KoraSymbolIcon(
                                  'extension',
                                  size: 22,
                                  color: palette.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Connectors',
                                      style: KoraTypography.titleMd(
                                          palette.onSurface),
                                    ),
                                    Text(
                                      connectedCount > 0
                                          ? '$connectedCount service${connectedCount > 1 ? 's' : ''} linked'
                                          : 'Link Google Calendar and Notion',
                                      style: KoraTypography.bodyMd(
                                          palette.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              KoraSymbolIcon(
                                'chevron_right',
                                size: 20,
                                color: palette.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(
                          height: 1, thickness: 1, color: palette.dividerColor),

                      // Appearance row
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Appearance',
                              style: KoraTypography.titleMd(palette.onSurface),
                            ),
                            const SizedBox(height: 10),
                            KoraSegmentedTwoOption(
                              palette: palette,
                              leftLabel: 'Light',
                              rightLabel: 'Dark',
                              isLeftSelected: c.theme == KoraThemeMode.light,
                              onSelectLeft: () =>
                                  c.setTheme(KoraThemeMode.light),
                              onSelectRight: () =>
                                  c.setTheme(KoraThemeMode.dark),
                            ),
                          ],
                        ),
                      ),
                      Divider(
                          height: 1, thickness: 1, color: palette.dividerColor),

                      // Replay welcome tour
                      InkWell(
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(KoraRadii.xl)),
                        onTap: c.replayOnboarding,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: palette.isDark
                                      ? palette.surfaceContainerHigh
                                      : palette.surfaceContainer,
                                  borderRadius:
                                      BorderRadius.circular(KoraRadii.md),
                                ),
                                alignment: Alignment.center,
                                child: KoraSymbolIcon(
                                  'replay',
                                  size: 20,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Replay welcome tour',
                                      style: KoraTypography.titleMd(
                                          palette.onSurface),
                                    ),
                                    Text(
                                      'Review privacy & microphone setup',
                                      style: KoraTypography.bodyMd(
                                          palette.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              KoraSymbolIcon(
                                'chevron_right',
                                size: 20,
                                color: palette.onSurfaceVariant,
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
          ),
        ],
      ),
    );
  }
}
