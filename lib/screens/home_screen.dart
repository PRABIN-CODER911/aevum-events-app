import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class HomeScreen extends StatelessWidget {
  final List<Vendor> vendors;
  final List<PromotionOffer> offers;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<Vendor> onSelectVendor;
  final VoidCallback onOpenBuilder;
  final VoidCallback onOpenExplore;
  final ValueChanged<String> onSelectCategory;

  const HomeScreen({
    super.key,
    required this.vendors,
    required this.offers,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onSelectVendor,
    required this.onOpenBuilder,
    required this.onOpenExplore,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final approvedVendors =
        vendors.where((v) => v.approvalStatus == 'approved').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Simplified Hero Card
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
              const Text(
                'AEVUM EVENTS & PRODUCTIONS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: AevumTheme.roseGold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Plan your event\nyour way.',
                style: textTheme.displayLarge?.copyWith(fontSize: 34),
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload your design inspiration and request quotes from ₹5 K to ₹5 Cr+.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AevumTheme.umber,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onOpenBuilder,
                style: FilledButton.styleFrom(
                  backgroundColor: AevumTheme.roseGold,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: const Text('Build Custom Package'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Search Bar
        InkWell(
          onTap: onOpenExplore,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: AevumTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, color: AevumTheme.umberLight, size: 20),
                SizedBox(width: 10),
                Text(
                  'Search vendors or cities...',
                  style: TextStyle(fontSize: 14, color: AevumTheme.umberLight),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Quick Top Categories
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = kAllCategories[idx];
              return ActionChip(
                label: Text(cat, style: const TextStyle(fontSize: 12)),
                backgroundColor: AevumTheme.surface,
                side: const BorderSide(color: AevumTheme.borderWarm),
                onPressed: () => onSelectCategory(cat),
              );
            },
          ),
        ),
        const SizedBox(height: 22),

        // Featured Vendors (tappable)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Featured Vendors',
                style: textTheme.headlineMedium?.copyWith(fontSize: 24)),
            TextButton(
              onPressed: onOpenExplore,
              child: const Text('See all', style: TextStyle(color: AevumTheme.roseGold)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...approvedVendors.take(4).map(
              (v) => _HomeVendorCard(
                vendor: v,
                isSaved: favorites.contains(v.id),
                onTap: () => onSelectVendor(v),
                onToggleFavorite: () => onToggleFavorite(v.id),
              ),
            ),

        if (offers.isNotEmpty) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AevumTheme.roseBlush,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OFFER · ${offers.first.code}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AevumTheme.roseGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  offers.first.title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  offers.first.terms,
                  style: const TextStyle(fontSize: 12, color: AevumTheme.umber),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeVendorCard extends StatelessWidget {
  final Vendor vendor;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const _HomeVendorCard({
    required this.vendor,
    required this.isSaved,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AevumTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AevumTheme.borderWarm),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${vendor.category} · ${vendor.city}${vendor.verified ? ' · Verified' : ''}',
                        style: const TextStyle(fontSize: 12, color: AevumTheme.roseGold),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        isSaved ? Icons.favorite : Icons.favorite_border,
                        color: isSaved ? AevumTheme.roseGold : AevumTheme.umber,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                Text(
                  vendor.businessName,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'From ${formatINR(vendor.startingPrice)}${vendor.category == 'Catering' ? ' / guest' : ''}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const Row(
                      children: [
                        Text('View details',
                            style: TextStyle(fontSize: 12, color: AevumTheme.umber)),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right, size: 16, color: AevumTheme.umber),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
