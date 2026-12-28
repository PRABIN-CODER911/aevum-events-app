import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class SettingsScreen extends StatelessWidget {
  final UserRole currentRole;
  final ValueChanged<UserRole> onSwitchRole;
  final VoidCallback onOpenBecomeVendor;
  final int pendingVendorCount;

  const SettingsScreen({
    super.key,
    required this.currentRole,
    required this.onSwitchRole,
    required this.onOpenBecomeVendor,
    this.pendingVendorCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SETTINGS',
          style: TextStyle(fontSize: 14, letterSpacing: 1.4, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'GROW WITH AEVUM',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: AevumTheme.umberLight,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AevumTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AevumTheme.roseBlush,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.storefront_outlined,
                    color: AevumTheme.roseGold, size: 22),
              ),
              title: const Text('Want to become a vendor?',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                pendingVendorCount > 0
                    ? '$pendingVendorCount application(s) waiting for Admin approval.'
                    : 'Register your business & start receiving quotations.',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: onOpenBecomeVendor,
            ),
          ),
          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'SWITCH WORKSPACE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: AevumTheme.umberLight,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AevumTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Column(
              children: [
                _workspaceTile(
                  icon: Icons.storefront_outlined,
                  title: 'Vendor Account',
                  subtitle: 'View incoming quotes sent to your business.',
                  role: UserRole.vendor,
                ),
                const Divider(height: 1, color: AevumTheme.champagne),
                _workspaceTile(
                  icon: Icons.event_available_outlined,
                  title: 'Planner Workspace',
                  subtitle: 'Help customers compare quotes & design boards.',
                  role: UserRole.planner,
                ),
                const Divider(height: 1, color: AevumTheme.champagne),
                _workspaceTile(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Admin Console',
                  subtitle: 'Add vendors, approve applications & oversee quotes.',
                  role: UserRole.admin,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'QUOTATIONS & HELP',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: AevumTheme.umberLight,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AevumTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Where do my quotations go?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                SizedBox(height: 6),
                Text(
                  '• From a vendor page: sent directly to that vendor.\n'
                  '• From Custom Package Builder: sent to approved vendors matching your selected services.\n'
                  '• Optional copy: shared with your AEVUM Planner if the toggle is on.\n'
                  '• Oversight: AEVUM Admin can review all requests to verify bookings.',
                  style: TextStyle(fontSize: 12, height: 1.5, color: AevumTheme.umber),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Commercial note: 5% standard fee on eligible bookings (up to 10% where agreed).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AevumTheme.umberLight),
          ),
        ],
      ),
    );
  }

  Widget _workspaceTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required UserRole role,
  }) {
    final active = currentRole == role;
    return ListTile(
      leading: Icon(icon, color: active ? AevumTheme.roseGold : AevumTheme.umber, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: active
          ? const Icon(Icons.check_circle, color: AevumTheme.roseGold, size: 18)
          : const Icon(Icons.chevron_right, size: 18),
      onTap: () => onSwitchRole(role),
    );
  }
}
