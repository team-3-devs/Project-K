import 'package:flutter/material.dart';

import '../models/kora_models.dart';
import '../state/kora_controller.dart';
import '../theme/kora_theme.dart';
import '../widgets/kora_widgets.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({
    super.key,
    required this.controller,
    required this.palette,
    required this.isDesktopLayout,
  });

  final KoraController controller;
  final KoraPalette palette;
  final bool isDesktopLayout;

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  final TextEditingController _searchController = TextEditingController();
  bool _previewEmpty = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final palette = widget.palette;
    final q = _searchController.text.trim().toLowerCase();

    final filtered = q.isEmpty
        ? c.history
        : c.history
            .where((item) =>
                item.command.toLowerCase().contains(q) ||
                item.reply.toLowerCase().contains(q))
            .toList();

    const order = [
      (group: HistoryGroup.today, label: 'Today'),
      (group: HistoryGroup.yesterday, label: 'Yesterday'),
      (group: HistoryGroup.earlier, label: 'Earlier'),
    ];

    final grouped = order
        .map((g) => (
              label: g.label,
              items: filtered.where((e) => e.group == g.group).toList(),
            ))
        .where((g) => g.items.isNotEmpty)
        .toList();

    final isShowingEmpty = _previewEmpty || grouped.isEmpty;
    final topPad = widget.isDesktopLayout ? 32.0 : 16.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 24).clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: isShowingEmpty
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(24, topPad, 24, 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'History',
                              style:
                                  KoraTypography.headlineLg(palette.onSurface),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _previewEmpty = !_previewEmpty),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: palette.cardBg,
                                borderRadius:
                                    BorderRadius.circular(KoraRadii.full),
                                border: Border.all(
                                    color: palette.borderColor, width: 1),
                                boxShadow: palette.cardShadow,
                              ),
                              child: Text(
                                _previewEmpty ? 'Show list' : 'Empty state',
                                style: KoraTypography.labelSm(
                                    palette.onSurfaceVariant),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: palette.cardBg,
                          borderRadius:
                              BorderRadius.circular(KoraRadii.full),
                          border:
                              Border.all(color: palette.borderColor, width: 1),
                          boxShadow: palette.cardShadow,
                        ),
                        child: Row(
                          children: [
                            KoraSymbolIcon(
                              'search',
                              size: 20,
                              color: palette.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                style:
                                    KoraTypography.bodyMd(palette.onSurface),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  hintText: 'Search past commands',
                                  hintStyle: KoraTypography.bodyMd(
                                      palette.onSurfaceVariant),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                if (!isShowingEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: grouped.map((section) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section.label,
                                style: KoraTypography.labelSm(
                                    palette.onSurfaceVariant),
                              ),
                              const SizedBox(height: 12),
                              ...section.items.map((entry) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(KoraRadii.xl),
                                    child: Dismissible(
                                      key: ValueKey(entry.id),
                                      direction: DismissDirection.endToStart,
                                      onDismissed: (_) =>
                                          c.deleteHistoryEntry(entry.id),
                                      background: Container(
                                        decoration: BoxDecoration(
                                          color: palette.errorContainer,
                                          borderRadius: BorderRadius.circular(
                                              KoraRadii.xl),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        alignment: Alignment.centerRight,
                                        child: KoraSymbolIcon(
                                          'delete_outline',
                                          size: 22,
                                          color: palette.onErrorContainer,
                                        ),
                                      ),
                                      child: KoraCard(
                                        palette: palette,
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 36,
                                              height: 36,
                                              margin:
                                                  const EdgeInsets.only(top: 2),
                                              decoration: BoxDecoration(
                                                color: palette.primaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        KoraRadii.md),
                                              ),
                                              alignment: Alignment.center,
                                              child: KoraSymbolIcon(
                                                categoryIconToString(
                                                    entry.icon),
                                                size: 18,
                                                color: palette.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: GestureDetector(
                                                          onTap: () =>
                                                              c.submitCommand(
                                                                  entry
                                                                      .command),
                                                          child: Text(
                                                            entry.command,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: KoraTypography
                                                                .titleMd(palette
                                                                    .onSurface),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        entry.timestamp,
                                                        style: KoraTypography
                                                            .labelSm(
                                                          palette
                                                              .onSurfaceVariant,
                                                          tabular: true,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    entry.reply,
                                                    style: KoraTypography
                                                        .bodyMd(palette
                                                            .onSurfaceVariant),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.cardBg,
                            border: Border.all(
                                color: palette.borderColor, width: 1),
                          ),
                          alignment: Alignment.center,
                          child: KoraSymbolIcon(
                            'history',
                            size: 28,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: Column(
                            children: [
                              Text(
                                q.isNotEmpty
                                    ? 'No matching commands'
                                    : 'Nothing here yet',
                                textAlign: TextAlign.center,
                                style: KoraTypography.headlineMd(
                                    palette.onSurface),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                q.isNotEmpty
                                    ? 'No commands matched "${_searchController.text.trim()}". Try another search term.'
                                    : 'Your voice commands and assistant replies will show up here for easy reference.',
                                textAlign: TextAlign.center,
                                style: KoraTypography.bodyMd(
                                    palette.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                if (isShowingEmpty) const SizedBox(height: 1),
              ],
            ),
          ),
        );
      },
    );
  }
}
