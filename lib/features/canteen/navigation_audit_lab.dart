import 'package:flutter/material.dart';

import '../../app/demo_scope.dart';
import '../../app/state/navigation_audit_store.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class NavigationAuditLab extends StatelessWidget {
  const NavigationAuditLab({super.key});

  @override
  Widget build(BuildContext context) {
    final audit = DemoScope.of(context).audit;

    return Column(
      children: [
        const SectionHeader(
          title: '7. Navigation Audit Log',
          subtitle: 'Ghi lại redirect, navigate, deep link, auth và pop theo thời gian thực để quan sát Router 2.0.',
          icon: Icons.history_rounded,
        ),
        ListenableBuilder(
          listenable: audit,
          builder: (context, _) {
            final events = audit.events;

            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InfoBadge(
                        text: '${events.length} sự kiện',
                        icon: Icons.timeline_rounded,
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: events.isEmpty ? null : audit.clear,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Xóa log'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (events.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Chưa có sự kiện. Hãy đổi tab, mở detail, đăng xuất hoặc bấm deep link để xem log.',
                        style: TextStyle(color: AppTheme.muted, height: 1.4),
                      ),
                    )
                  else
                    ...events.take(12).map((event) => _AuditEventRow(event: event)),
                  const SizedBox(height: 12),
                  const _CodeMiniBlock(
                    title: 'File liên quan',
                    code: 'lib/app/state/navigation_audit_store.dart\n'
                        'lib/app/router/navigation_audit_observer.dart',
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AuditEventRow extends StatelessWidget {
  const _AuditEventRow({required this.event});

  final NavigationEvent event;

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(event.kind);
    final routeLine = _routeLine(event);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 54,
            child: Text(
              event.timeLabel,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: AppTheme.muted,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Text(
              event.summary,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (routeLine != null)
                  Text(
                    routeLine,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (event.detail != null)
                  Text(
                    event.detail!,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _colorFor(NavigationEventKind kind) {
    switch (kind) {
      case NavigationEventKind.redirect:
        return const Color(0xFFE67E22);
      case NavigationEventKind.navigate:
        return AppTheme.primary;
      case NavigationEventKind.deepLink:
        return const Color(0xFF7357D5);
      case NavigationEventKind.auth:
        return AppTheme.success;
      case NavigationEventKind.popResult:
        return AppTheme.accent;
    }
  }

  String? _routeLine(NavigationEvent event) {
    final from = event.from;
    final to = event.to;

    if (from != null && to != null) {
      return '$from → $to';
    }
    if (to != null) {
      return to;
    }
    if (from != null) {
      return from;
    }
    return null;
  }
}

class _CodeMiniBlock extends StatelessWidget {
  const _CodeMiniBlock({
    required this.title,
    required this.code,
  });

  final String title;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF10182F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            code,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              height: 1.35,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
