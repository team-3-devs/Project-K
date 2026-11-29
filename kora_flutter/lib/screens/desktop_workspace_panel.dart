import 'package:flutter/material.dart';

import '../data/initial_state.dart';
import '../models/kora_models.dart';
import '../state/kora_controller.dart';
import '../theme/kora_theme.dart';
import '../widgets/kora_widgets.dart';

class DesktopWorkspacePanel extends StatelessWidget {
  const DesktopWorkspacePanel({
    super.key,
    required this.controller,
    required this.palette,
  });

  final KoraController controller;
  final KoraPalette palette;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final weeklyTotal = c.expenses.fold<num>(0, (sum, item) => sum + item.amount);
    final todayEvents = c.events.where((e) => e.day == 'Today').toList();
    final tomorrowEvents = c.events.where((e) => e.day == 'Tomorrow').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 32, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top bar
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.borderColor, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: KoraColors.accentGradient,
                      ),
                      alignment: Alignment.center,
                      child: const KoraSymbolIcon(
                        'graphic_eq',
                        size: 18,
                        color: KoraColors.lightOnPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$kAppName Workspace',
                          style: KoraTypography.titleMd(palette.onSurface),
                        ),
                        Text(
                          c.isPaused
                              ? 'Paused · Voice and actions stopped'
                              : 'Synced with your voice permissions',
                          style:
                              KoraTypography.labelSm(palette.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: c.replayOnboarding,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: palette.cardBg,
                          borderRadius: BorderRadius.circular(KoraRadii.full),
                          border:
                              Border.all(color: palette.borderColor, width: 1),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Welcome tour',
                          style:
                              KoraTypography.labelSm(palette.onSurfaceVariant),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: c.toggleTheme,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: palette.cardBg,
                          borderRadius: BorderRadius.circular(KoraRadii.full),
                          border:
                              Border.all(color: palette.borderColor, width: 1),
                        ),
                        child: Row(
                          children: [
                            KoraSymbolIcon(
                              palette.isDark ? 'light_mode' : 'dark_mode',
                              size: 18,
                              color: palette.onSurface,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              palette.isDark ? 'Light' : 'Dark',
                              style: KoraTypography.labelSm(palette.onSurface),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Two-column cards
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildTodoCard(c, weeklyTotal),
                    const SizedBox(height: 20),
                    _buildExpensesCard(c, weeklyTotal),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    _buildCalendarCard(c, todayEvents, tomorrowEvents),
                    const SizedBox(height: 20),
                    _buildPhoneCard(c),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodoCard(KoraController c, num weeklyTotal) {
    final openCount = c.todos.where((t) => !t.done).length;
    return KoraCard(
      palette: palette,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: palette.primaryContainer,
                      borderRadius: BorderRadius.circular(KoraRadii.md),
                    ),
                    alignment: Alignment.center,
                    child: KoraSymbolIcon(
                      'check_circle',
                      size: 20,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('To-do list',
                      style: KoraTypography.headlineMd(palette.onSurface)),
                ],
              ),
              Text(
                '$openCount open',
                style: KoraTypography.labelSm(palette.onSurfaceVariant,
                    tabular: true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (c.permissions[PermissionKey.todos] != true)
            _buildDeniedNotice('To-do list access is turned off.', c)
          else
            Column(
              children: List.generate(c.todos.length, (i) {
                final todo = c.todos[i];
                return Column(
                  children: [
                    if (i > 0)
                      Divider(
                          height: 1,
                          thickness: 1,
                          color: palette.dividerColor),
                    InkWell(
                      onTap: () => c.toggleTodo(todo.id),
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: i == 0 ? 0 : 10,
                          bottom: i == c.todos.length - 1 ? 0 : 10,
                        ),
                        child: Row(
                          children: [
                            KoraSymbolIcon(
                              todo.done
                                  ? 'check_circle'
                                  : 'radio_button_unchecked',
                              size: 20,
                              color: todo.done
                                  ? KoraColors.success
                                  : palette.onSurfaceVariant,
                              filled: todo.done,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                todo.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KoraTypography.bodyMd(
                                  todo.done
                                      ? palette.onSurfaceVariant
                                      : palette.onSurface,
                                ).copyWith(
                                  decoration: todo.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              todo.list,
                              style: KoraTypography.labelSm(
                                  palette.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarCard(
    KoraController c,
    List<CalendarEvent> todayEvents,
    List<CalendarEvent> tomorrowEvents,
  ) {
    return KoraCard(
      palette: palette,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: palette.primaryContainer,
                      borderRadius: BorderRadius.circular(KoraRadii.md),
                    ),
                    alignment: Alignment.center,
                    child: KoraSymbolIcon(
                      'calendar_today',
                      size: 20,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('Calendar',
                      style: KoraTypography.headlineMd(palette.onSurface)),
                ],
              ),
              GestureDetector(
                onTap: () => c.submitCommand("What's on today?"),
                child: Text(
                  'Ask Kora',
                  style: KoraTypography.labelSm(palette.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (c.permissions[PermissionKey.calendar] != true)
            _buildDeniedNotice('Calendar access is turned off.', c)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today',
                    style: KoraTypography.labelSm(palette.onSurfaceVariant)),
                const SizedBox(height: 6),
                ...todayEvents.map((ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              ev.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KoraTypography.bodyMd(palette.onSurface),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ev.time,
                            style: KoraTypography.labelSm(
                                palette.onSurfaceVariant,
                                tabular: true),
                          ),
                        ],
                      ),
                    )),
                Divider(height: 16, thickness: 1, color: palette.dividerColor),
                Text('Tomorrow',
                    style: KoraTypography.labelSm(palette.onSurfaceVariant)),
                const SizedBox(height: 6),
                ...tomorrowEvents.map((ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              ev.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KoraTypography.bodyMd(palette.onSurface),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ev.time,
                            style: KoraTypography.labelSm(
                                palette.onSurfaceVariant,
                                tabular: true),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildExpensesCard(KoraController c, num weeklyTotal) {
    final visible = c.expenses.take(4).toList();
    return KoraCard(
      palette: palette,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: palette.primaryContainer,
                      borderRadius: BorderRadius.circular(KoraRadii.md),
                    ),
                    alignment: Alignment.center,
                    child: KoraSymbolIcon(
                      'account_balance_wallet',
                      size: 20,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('Expenses',
                      style: KoraTypography.headlineMd(palette.onSurface)),
                ],
              ),
              Text(
                '₹${formatIndianNumber(weeklyTotal)}',
                style: KoraTypography.titleMd(palette.onSurface).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (c.permissions[PermissionKey.expenses] != true)
            _buildDeniedNotice('Expenses access is turned off.', c)
          else
            Column(
              children: List.generate(visible.length, (i) {
                final exp = visible[i];
                return Column(
                  children: [
                    if (i > 0)
                      Divider(
                          height: 1,
                          thickness: 1,
                          color: palette.dividerColor),
                    Padding(
                      padding: EdgeInsets.only(
                        top: i == 0 ? 0 : 10,
                        bottom: i == visible.length - 1 ? 0 : 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exp.note,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      KoraTypography.bodyMd(palette.onSurface),
                                ),
                                Text(
                                  exp.day,
                                  style: KoraTypography.labelSm(
                                      palette.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${exp.currency}${formatIndianNumber(exp.amount)}',
                            style: KoraTypography.labelLg(palette.onSurface)
                                .copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildPhoneCard(KoraController c) {
    final granted = c.permissions[PermissionKey.phone] == true;
    return KoraCard(
      palette: palette,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: granted
                          ? palette.primaryContainer
                          : (palette.isDark
                              ? palette.surfaceContainerHigh
                              : palette.surfaceContainer),
                      borderRadius: BorderRadius.circular(KoraRadii.md),
                    ),
                    alignment: Alignment.center,
                    child: KoraSymbolIcon(
                      'call',
                      size: 20,
                      color:
                          granted ? palette.primary : palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('Phone',
                      style: KoraTypography.headlineMd(palette.onSurface)),
                ],
              ),
              Text(
                granted ? 'Granted' : 'Needs access',
                style: KoraTypography.labelSm(palette.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: List.generate(kInitialContacts.length, (i) {
              final contact = kInitialContacts[i];
              return Column(
                children: [
                  if (i > 0)
                    Divider(
                        height: 1, thickness: 1, color: palette.dividerColor),
                  Padding(
                    padding: EdgeInsets.only(
                      top: i == 0 ? 0 : 10,
                      bottom: i == kInitialContacts.length - 1 ? 0 : 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              contact.name,
                              style: KoraTypography.bodyMd(palette.onSurface),
                            ),
                            Text(
                              contact.phone,
                              style: KoraTypography.labelSm(
                                palette.onSurfaceVariant,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => c.submitCommand('Call ${contact.name}'),
                          child: Container(
                            height: 36,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: palette.isDark
                                  ? palette.surfaceContainerHigh
                                  : palette.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(KoraRadii.full),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Call',
                              style:
                                  KoraTypography.labelSm(palette.onSurface),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDeniedNotice(String msg, KoraController c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(msg, style: KoraTypography.bodyMd(palette.onSurfaceVariant)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => c.selectTab(TabId.settings),
            child: Text(
              'Manage in Settings',
              style: KoraTypography.labelSm(palette.primary),
            ),
          ),
        ],
      ),
    );
  }
}
