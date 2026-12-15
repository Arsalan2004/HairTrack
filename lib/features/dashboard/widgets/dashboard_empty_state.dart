import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_view.dart';

/// Meaningful empty state shown on the Dashboard when no sessions exist yet.
class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({
    super.key,
    required this.onAddFirstSession,
  });

  final VoidCallback onAddFirstSession;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppStateView(
        icon: Icons.photo_camera_outlined,
        title: 'No photo sessions yet',
        message:
            'Add your first weekly photo session with Crown, Front, Left, or Right angles to begin tracking progress.',
        actionLabel: 'Add First Photo Session',
        onAction: onAddFirstSession,
      ),
    );
  }
}
