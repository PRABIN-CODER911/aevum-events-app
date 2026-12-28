import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class ExploreScreen extends StatefulWidget {
  final List<Vendor> vendors;
  final Set<String> favorites;
  final String initialCategory;
  final ValueChanged<String> onToggleFavorite;

  const ExploreScreen({
    super.key,
    required this.vendors,
    required this.favorites,
    required this.initialCategory,
    required this.onToggleFavorite,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';
  late String _category;
  int _budgetStepIdx = kBudgetSteps.length - 1; // Defaults to ₹5 Cr+ (uncapped)
  bool _verifiedOnly = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    final maxBudget = kBudgetSteps[_budgetStepIdx];
    final filtered = widget.vendors.where((v) {
      if (_query.trim().isNotEmpty) {
        final q = _query.toLowerCase();
        if (!v.businessName.toLowerCase().contains(q) &&
            !v.city.toLowerCase().contains(q) &&
            !v.category.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_category != 'All' && v.category != _category) return false;
      if (_verifiedOnly && !v.verified) return false;
      if (v.category != 'Catering' &&
          maxBudget < kBudgetSliderMax &&
          v.startingPrice > maxBudget) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search, size: 20),
            hintText: 'Search vendor name, category, or city',
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['All', ...kAllCategories].map((cat) {
              final active = _category == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(cat, style: const TextStyle(fontSize: 12)),
                  selected: active,
                  selectedColor: AevumTheme.espresso,
                  labelStyle: TextStyle(color: active ? Colors.white : AevumTheme.umber),
                  onSelected: (_) => setState(() => _category = cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AevumTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AevumTheme.borderWarm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Max Base Budget: ${formatBudgetCapLabel(maxBudget)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: _verifiedOnly,
                        activeColor: AevumTheme.roseGold,
                        onChanged: (v) => setState(() => _verifiedOnly = v ?? false),
                      ),
                      const Text('Verified', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              Slider(
                min: 0,
                max: (kBudgetSteps.length - 1).toDouble(),
                divisions: kBudgetSteps.length - 1,
                activeColor: AevumTheme.roseGold,
                value: _budgetStepIdx.toDouble(),
                onChanged: (v) => setState(() => _budgetStepIdx = v.round()),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('₹5 K', style: TextStyle(fontSize: 11, color: AevumTheme.umberLight)),
                  Text('₹5 Cr+', style: TextStyle(fontSize: 11, color: AevumTheme.umberLight)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${filtered.length} vendors matching filters · Sample catalog',
          style: const TextStyle(fontSize: 12, color: AevumTheme.umber),
        ),
        const SizedBox(height: 10),
        ...filtered.map(
          (v) => Container(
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${v.category} · ${v.city}',
                        style: const TextStyle(fontSize: 12, color: AevumTheme.umber)),
                    IconButton(
                      onPressed: () => widget.onToggleFavorite(v.id),
                      icon: Icon(
                        widget.favorites.contains(v.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: AevumTheme.roseGold,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                Text(v.businessName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(v.description,
                    style: const TextStyle(fontSize: 13, color: AevumTheme.umber)),
                const SizedBox(height: 8),
                Text(
                  'From ${formatINR(v.startingPrice)}${v.category == 'Catering' ? ' / guest' : ''}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
