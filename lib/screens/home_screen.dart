import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/aevum_models.dart';
import '../theme/muvea_theme.dart';
import '../widgets/muvea_components.dart';

class HomeScreen extends StatelessWidget {
  final List<Vendor> vendors;
  final List<PromotionOffer> offers;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<Vendor> onSelectVendor;
  final VoidCallback onOpenBuilder;
  final VoidCallback onOpenExplore;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onOpenQuickBooking;
  final VoidCallback onOpenPartner;
  final VoidCallback onOpenTickets;
  final VoidCallback? onOpenProfile;
  final ValueChanged<double>? onScrollChanged;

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
    required this.onOpenQuickBooking,
    required this.onOpenPartner,
    required this.onOpenTickets,
    this.onOpenProfile,
    this.onScrollChanged,
  });

  static const _tileCategories = [
    ('Decoration', Icons.light_outlined),
    ('Photography', Icons.photo_camera_outlined),
    ('Videography', Icons.videocam_outlined),
    ('Catering', Icons.room_service_outlined),
    ('Stage Production', Icons.theater_comedy_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final approvedVendors =
        vendors.where((v) => v.approvalStatus == 'approved').toList();
    final featured = approvedVendors.firstWhere(
      (v) => v.id == 'v-sri-ganesh-hotel',
      orElse: () => approvedVendors.first,
    );

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical && onScrollChanged != null) {
          onScrollChanged!(n.metrics.pixels);
        }
        return false;
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 112),
        children: [
          // Open Silk Canvas Hero — exact match to reference image
          SizedBox(
            height: 418,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Right bleed-edge arched floral doorway photo
                Positioned(
                  top: 72,
                  right: 0,
                  width: 192,
                  height: 300,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(150),
                    ),
                    child: Image.asset(
                      'assets/images/muvea_hero_arch.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerLeft,
                      errorBuilder: (_, __, ___) =>
                          Container(color: MuveaTheme.softBeige),
                    ),
                  ),
                ),

                // Top-right floating circular profile button
                Positioned(
                  top: 12,
                  right: 16,
                  child: SafeArea(
                    bottom: false,
                    child: InkWell(
                      onTap: onOpenProfile,
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: MuveaTheme.white.withValues(alpha: 0.88),
                          shape: BoxShape.circle,
                          border: Border.all(color: MuveaTheme.softBorder),
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          size: 19,
                          color: MuveaTheme.productionBlack,
                        ),
                      ),
                    ),
                  ),
                ),

                // Left Editorial Wordmark + Headline + Pill CTA
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 160, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // MUVEA Brand Wordmark
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Column(
                            children: [
                              Text(
                                'M',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w500,
                                  height: 0.78,
                                  color: MuveaTheme.productionBlack,
                                ),
                              ),
                              Text(
                                'MUVEA',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 6.5,
                                  height: 1.05,
                                  color: MuveaTheme.productionBlack,
                                ),
                              ),
                              const Text(
                                '— EVENTS & PRODUCTIONS —',
                                style: TextStyle(
                                  fontSize: 7.2,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.4,
                                  color: MuveaTheme.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Your Vision.\n',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w500,
                                  height: 1.02,
                                  color: MuveaTheme.productionBlack,
                                ),
                              ),
                              TextSpan(
                                text: 'Our Production.',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 35,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w400,
                                  height: 1.06,
                                  color: const Color(0xFF381617),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Plan and create extraordinary events with MUVEA.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.38,
                            color: Color(0xFF3E312C),
                          ),
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: onOpenExplore,
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                            decoration: BoxDecoration(
                              color: MuveaTheme.deepBurgundy,
                              borderRadius: BorderRadius.circular(99),
                              boxShadow: [
                                BoxShadow(
                                  color: MuveaTheme.deepBurgundy.withValues(alpha: 0.24),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Explore Events',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: MuveaTheme.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: MuveaTheme.white.withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    size: 14,
                                    color: MuveaTheme.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Vertical pin dot divider at base of hero
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Column(
                      children: [
                        Container(
                          width: 1,
                          height: 18,
                          color: MuveaTheme.deepBurgundy.withValues(alpha: 0.55),
                        ),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: MuveaTheme.deepBurgundy,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 18,
                          color: MuveaTheme.deepBurgundy.withValues(alpha: 0.55),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Exact 5 Categories Square Tiles
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                _RuleHeading(title: 'Categories', action: 'See all', onAction: onOpenExplore),
                const SizedBox(height: 10),
                Row(
                  children: _tileCategories.map((entry) {
                    final (label, icon) = entry;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () => onSelectCategory(label),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 88,
                            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                            decoration: BoxDecoration(
                              color: MuveaTheme.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: MuveaTheme.softBorder),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(icon, color: MuveaTheme.deepBurgundy, size: 22),
                                const SizedBox(height: 6),
                                Text(
                                  label == 'Stage Production' ? 'Stage &\nProduction' : label,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontSize: 9.2,
                                    height: 1.15,
                                    fontWeight: FontWeight.w500,
                                    color: MuveaTheme.productionBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Featured Vendors — Exact Sri Ganesh Hotel Curved-Split Card
                _RuleHeading(title: 'Featured Vendors', action: 'See all', onAction: onOpenExplore),
                const SizedBox(height: 10),
                _ReferenceFeaturedCard(
                  vendor: featured,
                  onTap: () => onSelectVendor(featured),
                ),
                const SizedBox(height: 16),

                // Exact Deep Wine "Create Your Own Event" Banner with drapery asset
                InkWell(
                  onTap: onOpenBuilder,
                  borderRadius: BorderRadius.circular(22),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      height: 100,
                      color: MuveaTheme.deepBurgundy,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            right: 0,
                            top: 0,
                            bottom: 0,
                            width: 170,
                            child: Image.asset(
                              'assets/images/muvea_banner_drapery.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  MuveaTheme.deepBurgundy,
                                  MuveaTheme.deepBurgundy.withValues(alpha: 0.92),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Row(
                              children: [
                                const Icon(Icons.auto_awesome, color: Color(0xFFD8BFA9), size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Create Your Own Event',
                                        style: GoogleFonts.cormorantGaramond(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w500,
                                          height: 1.05,
                                          color: MuveaTheme.white,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Design. Plan. Celebrate.',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFFE9D6C8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: MuveaTheme.deepBurgundy.withValues(alpha: 0.9),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: MuveaTheme.white.withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    size: 16,
                                    color: MuveaTheme.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Below-the-fold Quick Ecosystem Links
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: _CompactLinkCard(
                        icon: Icons.bolt_outlined,
                        label: 'Quick 6h–1w',
                        onTap: onOpenQuickBooking,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CompactLinkCard(
                        icon: Icons.confirmation_num_outlined,
                        label: 'Tickets',
                        onTap: onOpenTickets,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CompactLinkCard(
                        icon: Icons.handshake_outlined,
                        label: 'Partner',
                        onTap: onOpenPartner,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _RuleHeading({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 24, height: 1, color: MuveaTheme.secondaryText.withValues(alpha: 0.7)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: MuveaTheme.productionBlack,
            ),
          ),
        ),
        if (action != null && onAction != null)
          InkWell(
            onTap: onAction,
            child: Row(
              children: [
                Text(
                  action!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: MuveaTheme.productionBlack,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(Icons.arrow_forward, size: 13, color: MuveaTheme.productionBlack),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReferenceFeaturedCard extends StatelessWidget {
  final Vendor vendor;
  final VoidCallback onTap;

  const _ReferenceFeaturedCard({required this.vendor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 146,
        decoration: BoxDecoration(
          color: const Color(0xFFF5E9DF),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: MuveaTheme.softBorder),
          boxShadow: [
            BoxShadow(
              color: MuveaTheme.deepBurgundy.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Row(
            children: [
              SizedBox(
                width: 158,
                height: double.infinity,
                child: Image.asset(
                  'assets/images/muvea_featured_ganesh.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: MuveaTheme.softBeige),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: MuveaTheme.deepBurgundy,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Text(
                              '✓ Verified',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: MuveaTheme.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            vendor.businessName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 21,
                              fontWeight: FontWeight.w500,
                              height: 1.05,
                              color: MuveaTheme.productionBlack,
                            ),
                          ),
                          Text(
                            'Sweets & Desserts',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF4E3D37),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, size: 13, color: MuveaTheme.deepBurgundy),
                              const SizedBox(width: 3),
                              Text(
                                '${vendor.rating.toStringAsFixed(1)} (1.2k reviews)',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: MuveaTheme.productionBlack,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: MuveaTheme.deepBurgundy,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              size: 14,
                              color: MuveaTheme.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactLinkCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CompactLinkCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MuveaCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: MuveaTheme.deepBurgundy, size: 19),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
