import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class VendorDetailScreen extends StatelessWidget {
  final Vendor vendor;
  final bool isSaved;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRequestQuotation;

  const VendorDetailScreen({
    super.key,
    required this.vendor,
    required this.isSaved,
    required this.onToggleFavorite,
    required this.onRequestQuotation,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(vendor.category.toUpperCase(),
            style: const TextStyle(fontSize: 13, letterSpacing: 1.4, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: onToggleFavorite,
            icon: Icon(
              isSaved ? Icons.favorite : Icons.favorite_border,
              color: isSaved ? AevumTheme.roseGold : AevumTheme.espresso,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Clean Studio Banner
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AevumTheme.champagne,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vendor.category}  ·  ${vendor.city}${vendor.verified ? '  ·  Verified' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AevumTheme.roseGold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  vendor.businessName,
                  style: textTheme.headlineMedium?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: AevumTheme.roseGold),
                    const SizedBox(width: 4),
                    Text(
                      '${vendor.rating.toStringAsFixed(1)} rating (${vendor.reviewCount} sample reviews)',
                      style: const TextStyle(fontSize: 13, color: AevumTheme.umber),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text('About', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            vendor.description,
            style: const TextStyle(fontSize: 14, height: 1.55, color: AevumTheme.umber),
          ),
          const SizedBox(height: 20),

          // Key Details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AevumTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Column(
              children: [
                _infoRow(Icons.payments_outlined, 'Starting Price',
                    '${formatINR(vendor.startingPrice)}${vendor.category == 'Catering' ? ' / guest' : ''}'),
                const Divider(height: 22, color: AevumTheme.champagne),
                _infoRow(Icons.location_on_outlined, 'Location', vendor.location),
                const Divider(height: 22, color: AevumTheme.champagne),
                _infoRow(Icons.phone_outlined, 'Phone', vendor.contactPhone),
                const Divider(height: 22, color: AevumTheme.champagne),
                _infoRow(Icons.email_outlined, 'Email', vendor.contactEmail),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Blocked Dates
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AevumTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Availability',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  vendor.unavailableDates.isEmpty
                      ? 'Currently open on all upcoming dates.'
                      : 'Unavailable dates: ${vendor.unavailableDates.join(', ')}',
                  style: const TextStyle(fontSize: 13, color: AevumTheme.umber),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'When you request a quotation, your event details and uploaded design references are sent directly to this vendor (and to your AEVUM Planner if you opt in).',
            style: TextStyle(fontSize: 12, height: 1.45, color: AevumTheme.umberLight),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: onRequestQuotation,
            style: FilledButton.styleFrom(
              backgroundColor: AevumTheme.roseGold,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Request Quotation', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AevumTheme.roseGold),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AevumTheme.umberLight)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
