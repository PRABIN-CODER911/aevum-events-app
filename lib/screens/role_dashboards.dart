import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class RoleDashboardScreen extends StatelessWidget {
  final UserRole role;
  final List<Vendor> vendors;
  final List<CustomPackageDraft> requests;
  final VoidCallback onReturnCustomer;

  const RoleDashboardScreen({
    super.key,
    required this.role,
    required this.vendors,
    required this.requests,
    required this.onReturnCustomer,
  });

  @override
  Widget build(BuildContext context) {
    final title = role == UserRole.vendor
        ? 'Vendor Dashboard'
        : role == UserRole.planner
            ? 'AEVUM Planner Workspace'
            : 'Administrator Console';

    return Scaffold(
      appBar: AppBar(
        title: const Text('AEVUM'),
        actions: [
          TextButton(
            onPressed: onReturnCustomer,
            child: const Text('Customer View', style: TextStyle(color: AevumTheme.roseGold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            _subtitle(),
            style: const TextStyle(fontSize: 13, color: AevumTheme.umber),
          ),
          const SizedBox(height: 18),
          if (role == UserRole.vendor) ...[
            _statTile('Incoming Quotation Requests', '${requests.length}'),
            _statTile('Standard Platform Fee Tier', '5% on eligible completed bookings'),
            _statTile('Approval Gate', 'Public profile & pricing edits require Admin review'),
          ],
          if (role == UserRole.planner) ...[
            _statTile('Shared Client Design Boards', '${requests.length}'),
            _statTile('Verified Vendors to Shortlist', '${vendors.where((v) => v.verified).length}'),
            _statTile('Consultation Tier', 'Initial consultation free; full planning disclosed separately'),
          ],
          if (role == UserRole.admin) ...[
            _statTile('Total Registered Vendors', '${vendors.length}'),
            _statTile('Fee Agreement Range', '5% standard · up to 10% agreed promotional'),
            _statTile('Audit Logging', 'All vendor approvals & availability overrides recorded'),
          ],
          const SizedBox(height: 16),
          if (requests.isNotEmpty) ...[
            const Text('Recent Custom Requests',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...requests.map(
              (r) => Card(
                elevation: 0,
                color: AevumTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AevumTheme.borderWarm),
                ),
                child: ListTile(
                  title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${r.eventType} · ${r.guestCount} guests · ${formatINRCompact(r.totalBudget)}',
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _subtitle() {
    switch (role) {
      case UserRole.vendor:
        return 'Review customer design references, propose clearly labelled alternatives, manage availability, and track fee statements.';
      case UserRole.planner:
        return 'Review shared Inspiration Boards, recommend verified vendors, and coordinate multi-vendor event milestones.';
      case UserRole.admin:
        return 'Approve vendor applications, moderate packages, manage fee agreements (5–10%), and review audit records.';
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
