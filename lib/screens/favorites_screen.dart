import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class FavoritesScreen extends StatelessWidget {
  final List<Vendor> vendors;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;

  const FavoritesScreen({
    super.key,
    required this.vendors,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final saved = vendors.where((v) => favorites.contains(v.id)).toList();
    if (saved.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No saved vendors yet. Tap the heart icon while exploring to shortlist studios here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AevumTheme.umber),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: saved
          .map(
            (v) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AevumTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AevumTheme.borderWarm),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(v.businessName, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${v.category} · ${v.city} · From ${formatINR(v.startingPrice)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: AevumTheme.roseGold),
                  onPressed: () => onToggleFavorite(v.id),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
