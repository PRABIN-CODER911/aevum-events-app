import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class MyEventsScreen extends StatelessWidget {
  final List<CustomPackageDraft> requests;
  final VoidCallback onOpenBuilder;

  const MyEventsScreen({
    super.key,
    required this.requests,
    required this.onOpenBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('My Events',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
            FilledButton.icon(
              onPressed: onOpenBuilder,
              style: FilledButton.styleFrom(backgroundColor: AevumTheme.roseGold),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (requests.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                'No custom event packages yet.\nTap "New" to create one and upload your inspiration board.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AevumTheme.umber),
              ),
            ),
          )
        else
          ...requests.map(
            (r) => Container(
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
                  Text('${r.eventType} · ${r.eventDate} · ${r.status.toUpperCase()}',
                      style: const TextStyle(fontSize: 11, color: AevumTheme.roseGold, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(r.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${r.location} · ${r.guestCount} guests · Budget ${formatINRCompact(r.totalBudget)}',
                      style: const TextStyle(fontSize: 13, color: AevumTheme.umber)),
                  const SizedBox(height: 8),
                  Text('Services: ${r.services.join(', ')}',
                      style: const TextStyle(fontSize: 12, color: AevumTheme.umber)),
                  Text('${r.designReferences.length} original design reference(s) attached',
                      style: const TextStyle(fontSize: 12, color: AevumTheme.umberLight)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
