import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class HomeScreen extends StatelessWidget {
  final List<Vendor> vendors;
  final List<PromotionOffer> offers;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final VoidCallback onOpenBuilder;
  final VoidCallback onOpenExplore;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onTalkToPlanner;

  const HomeScreen({
    super.key,
    required this.vendors,
    required this.offers,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onOpenBuilder,
    required this.onOpenExplore,
    required this.onSelectCategory,
    required this.onTalkToPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Luxury Editorial Hero Card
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
              const SizedBox(height: 10),
              Text(
                'Bring your own vision.\nBuild the event around it.',
                style: textTheme.displayLarge?.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 10),
              const Text(
                'Upload your own design references, combine verified vendors, and compare itemized quotations from ₹5 K to ₹5 Cr+.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AevumTheme.umber,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onOpenBuilder,
                    style: FilledButton.styleFrom(
                      backgroundColor: AevumTheme.roseGold,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: const Text('Build Your Package'),
                  ),
                  OutlinedButton(
                    onPressed: onTalkToPlanner,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AevumTheme.espresso,
                      side: const BorderSide(color: AevumTheme.borderWarm),
                      backgroundColor: AevumTheme.surface,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Talk to a Planner'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Quick Search Entry
        GestureDetector(
          onTap: onOpenExplore,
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
                  'Search vendors, themes, or cities...',
                  style: TextStyle(fontSize: 14, color: AevumTheme.umberLight),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Categories Strip
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kAllCategories.length,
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
        const SizedBox(height: 24),

        // Featured Vendors
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Featured Vendors', style: textTheme.headlineMedium?.copyWith(fontSize: 24)),
            TextButton(
              onPressed: onOpenExplore,
              child: const Text('See all', style: TextStyle(color: AevumTheme.roseGold)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...vendors.take(3).map((v) => _VendorCard(
              vendor: v,
              isSaved: favorites.contains(v.id),
              onToggleFavorite: () => onToggleFavorite(v.id),
            )),

        const SizedBox(height: 24),
        Text('Active Offers & Terms', style: textTheme.headlineMedium?.copyWith(fontSize: 24)),
        const SizedBox(height: 10),
        ...offers.map(
          (offer) => Container(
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
                Text(
                  '${offer.code}  ·  Valid until ${offer.validUntil}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AevumTheme.roseGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  offer.title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  offer.terms,
                  style: const TextStyle(fontSize: 12, color: AevumTheme.umber),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VendorCard extends StatelessWidget {
  final Vendor vendor;
  final bool isSaved;
  final VoidCallback onToggleFavorite;

  const _VendorCard({
    required this.vendor,
    required this.isSaved,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AevumTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AevumTheme.borderWarm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${vendor.category.toUpperCase()}  ·  ${vendor.city}${vendor.verified ? '  ·  Verified' : ''}',
                  style: const TextStyle(fontSize: 11, color: AevumTheme.umber),
                ),
              ),
              IconButton(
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
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            vendor.description,
            style: const TextStyle(fontSize: 13, color: AevumTheme.umber, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'From ${formatINR(vendor.startingPrice)}${vendor.category == 'Catering' ? ' / guest' : ''}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              Text(
                '${vendor.rating.toStringAsFixed(1)} rating (${vendor.reviewCount})',
                style: const TextStyle(fontSize: 12, color: AevumTheme.umber),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
