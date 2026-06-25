import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class GoRouterPopLabScreen extends StatelessWidget {
  const GoRouterPopLabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppTitle('go_router pop Lab', size: 20)),
      body: AppBackground(
        child: Center(
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppTitle('context.pop(result) chay that',
                    size: 18, color: AppTheme.primary),
                const SizedBox(height: 8),
                const Text(
                  'Man hinh nay duoc mo bang context.push(). Bam nut ben duoi de dong man hinh bang context.pop(result).',
                ),
                const SizedBox(height: 14),
                PrimaryPillButton(
                  text: 'context.pop("go_router_result")',
                  onPressed: () => context.pop('go_router_result'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
