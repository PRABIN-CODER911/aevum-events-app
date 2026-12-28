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
              label: const Text('New Quote'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (requests.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                'No quotation requests yet.\nTap "New Quote" to send your requirements.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AevumTheme.umber),
              ),
            ),
          )
        else
          ...requests.map(
            (r) {
              final recipientText = r.targetVendorName != null
                  ? r.targetVendorName!
                  : 'Matching ${r.services.join(', ')} vendors';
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
                    Text('${r.eventType} · ${r.eventDate} · ${r.status.toUpperCase()}',
                        style: const TextStyle(
                            fontSize: 11,
                            color: AevumTheme.roseGold,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(r.title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('${r.location} · ${r.guestCount} guests · ${formatINRCompact(r.totalBudget)}',
                        style: const TextStyle(fontSize: 13, color: AevumTheme.umber)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AevumTheme.ivory,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AevumTheme.borderWarm),
                      ),
                      child: Text(
                        'Sent to: $recipientText'
                        '${r.sharedWithPlanner ? ' + AEVUM Planner' : ''}'
                        ' (Admin visible)',
                        style: const TextStyle(fontSize: 12, color: AevumTheme.espresso),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${r.designReferences.length} original design photo(s) attached',
                      style: const TextStyle(fontSize: 12, color: AevumTheme.umberLight),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
