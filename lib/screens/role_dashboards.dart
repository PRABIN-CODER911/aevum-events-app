import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';
import '../widgets/aevum_logo.dart';

class RoleDashboardScreen extends StatelessWidget {
  final UserRole role;
  final List<Vendor> vendors;
  final List<CustomPackageDraft> requests;
  final VoidCallback onReturnCustomer;
  final VoidCallback onAdminAddVendor;
  final ValueChanged<String> onApproveVendor;
  final ValueChanged<String> onRejectVendor;

  const RoleDashboardScreen({
    super.key,
    required this.role,
    required this.vendors,
    required this.requests,
    required this.onReturnCustomer,
    required this.onAdminAddVendor,
    required this.onApproveVendor,
    required this.onRejectVendor,
  });

  @override
  Widget build(BuildContext context) {
    final title = role == UserRole.vendor
        ? 'Vendor Account'
        : role == UserRole.planner
            ? 'Planner Workspace'
            : 'Admin Console';

    final pendingVendors =
        vendors.where((v) => v.approvalStatus == 'pending').toList();
    final approvedVendors =
        vendors.where((v) => v.approvalStatus == 'approved').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            AevumLogo(size: 28),
            SizedBox(width: 8),
            Text('AEVUM'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: onReturnCustomer,
            child: const Text(
              'Customer View',
              style: TextStyle(color: AevumTheme.roseGold, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            _subtitle(),
            style: const TextStyle(fontSize: 13, color: AevumTheme.umber),
          ),
          const SizedBox(height: 16),

          if (role == UserRole.admin) ...[
            FilledButton.icon(
              onPressed: onAdminAddVendor,
              style: FilledButton.styleFrom(
                backgroundColor: AevumTheme.roseGold,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add_business_outlined, size: 18),
              label: const Text('Add New Vendor'),
            ),
            const SizedBox(height: 16),
            _statTile('Approved Vendors', '${approvedVendors.length}'),
            _statTile('Pending Applications', '${pendingVendors.length}'),
            _statTile('All Quotation Requests', '${requests.length}'),

            if (pendingVendors.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Pending Vendor Applications',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...pendingVendors.map(
                (v) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AevumTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AevumTheme.borderWarm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.businessName,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('${v.category} · ${v.city} · From ${formatINR(v.startingPrice)}',
                          style: const TextStyle(fontSize: 12, color: AevumTheme.umber)),
                      if (v.contactPhone.isNotEmpty || v.contactEmail.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text('${v.contactPhone} · ${v.contactEmail}',
                            style: const TextStyle(fontSize: 12, color: AevumTheme.umberLight)),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => onApproveVendor(v.id),
                              style: FilledButton.styleFrom(
                                backgroundColor: AevumTheme.roseGold,
                              ),
                              child: const Text('Approve'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => onRejectVendor(v.id),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AevumTheme.espresso,
                              ),
                              child: const Text('Reject'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],

          if (role == UserRole.vendor) ...[
            _statTile('Incoming Quotation Requests', '${requests.length}'),
            _statTile('Standard Platform Fee', '5% on eligible completed bookings'),
            if (pendingVendors.isNotEmpty)
              _statTile(
                'Pending Storefronts',
                '${pendingVendors.length} awaiting Admin approval before appearing in Explore',
              ),
          ],

          if (role == UserRole.planner) ...[
            _statTile(
              'Shared Client Quotations',
              '${requests.where((r) => r.sharedWithPlanner).length}',
            ),
            _statTile('Approved Vendors', '${approvedVendors.length}'),
          ],

          const SizedBox(height: 16),
          const Text('Quotation Requests',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (requests.isEmpty)
            const Text('No quotation requests yet.',
                style: TextStyle(fontSize: 13, color: AevumTheme.umber))
          else
            ...requests
                .where((r) => role != UserRole.planner || r.sharedWithPlanner)
                .map(
                  (r) => Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    color: AevumTheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AevumTheme.borderWarm),
                    ),
                    child: ListTile(
                      title: Text(r.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${r.eventType} · ${r.guestCount} guests · ${formatINRCompact(r.totalBudget)}\n'
                        'To: ${r.targetVendorName ?? 'Matching ${r.services.join(', ')} vendors'}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  String _subtitle() {
    switch (role) {
      case UserRole.vendor:
        return 'See incoming customer quotation requests and manage your service responses.';
      case UserRole.planner:
        return 'Review quotations customers chose to share with AEVUM Planner.';
      case UserRole.admin:
        return 'Add vendors directly, approve new vendor applications, and oversee all quotations.';
      case UserRole.customer:
        return '';
    }
  }

  Widget _statTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AevumTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AevumTheme.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AevumTheme.umber)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
