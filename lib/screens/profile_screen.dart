import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class ProfileScreen extends StatelessWidget {
  final UserRole currentRole;
  final ValueChanged<UserRole> onSwitchRole;

  const ProfileScreen({
    super.key,
    required this.currentRole,
    required this.onSwitchRole,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text('Account & Workspaces',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
        const SizedBox(height: 6),
        const Text(
          'Switch between AEVUM role experiences. Commercial policy: 5% standard fee (up to 10% where agreed).',
          style: TextStyle(fontSize: 13, color: AevumTheme.umber),
        ),
        const SizedBox(height: 16),
        ...UserRole.values.map(
          (role) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: currentRole == role ? AevumTheme.roseBlush : AevumTheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: currentRole == role ? AevumTheme.roseGold : AevumTheme.borderWarm,
              ),
            ),
            child: ListTile(
              title: Text(
                role.name[0].toUpperCase() + role.name.substring(1),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(_desc(role), style: const TextStyle(fontSize: 12)),
              trailing: currentRole == role
                  ? const Icon(Icons.check_circle, color: AevumTheme.roseGold)
                  : const Icon(Icons.chevron_right),
              onTap: () => onSwitchRole(role),
            ),
          ),
        ),
      ],
    );
  }

  String _desc(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return 'Discover vendors, upload inspiration boards & compare quotes.';
      case UserRole.vendor:
        return 'Respond to briefs, manage availability & submit changes for review.';
      case UserRole.planner:
        return 'Review shared design boards & coordinate vendor shortlists.';
      case UserRole.admin:
        return 'Approve vendors, manage 5–10% fees & inspect audit logs.';
    }
  }
}
