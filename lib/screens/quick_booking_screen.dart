import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/muvea_theme.dart';
import '../widgets/muvea_components.dart';

class _UrgencyTier {
  final String key;
  final String label;
  final String note;
  final double? maxBudget;
  final bool requiresMidnightCheck;
  final String refundPolicy;

  const _UrgencyTier({
    required this.key,
    required this.label,
    required this.note,
    this.maxBudget,
    required this.requiresMidnightCheck,
    required this.refundPolicy,
  });
}

class _QuickDesign {
  final String id;
  final String title;
  final String category;
  final double price;
  final String summary;

  const _QuickDesign({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.summary,
  });
}

class QuickBookingRecord {
  final String id;
  final String tierLabel;
  final String designTitle;
  final String eventType;
  final String location;
  final double totalAmount;
  final bool nightRequested;
  final bool foodRequested;
  final String status;

  const QuickBookingRecord({
    required this.id,
    required this.tierLabel,
    required this.designTitle,
    required this.eventType,
    required this.location,
    required this.totalAmount,
    required this.nightRequested,
    required this.foodRequested,
    this.status = 'Pending Vendor Assignment',
  });
}

const _kTiers = [
  _UrgencyTier(
    key: '6h',
    label: '6 Hours',
    note: 'Preparation notice for compact setups under ₹30,000.',
    maxBudget: 30000,
    requiresMidnightCheck: true,
    refundPolicy: 'Non-refundable once vendor dispatch begins. Force majeure credit applies.',
  ),
  _UrgencyTier(
    key: '12h',
    label: '12 Hours',
    note: 'Short-notice intimate events under ₹30,000.',
    maxBudget: 30000,
    requiresMidnightCheck: true,
    refundPolicy: 'Partial credit prior to material procurement; non-refundable after dispatch.',
  ),
  _UrgencyTier(
    key: '24h',
    label: '24 Hours',
    note: 'Next-day execution with curated floral & backdrop options.',
    maxBudget: 75000,
    requiresMidnightCheck: true,
    refundPolicy: '50% refund if cancelled 18+ hours before setup window.',
  ),
  _UrgencyTier(
    key: '2d',
    label: '2 Days',
    note: 'Expanded decor and cake/catering partner coordination.',
    maxBudget: 150000,
    requiresMidnightCheck: false,
    refundPolicy: '70% refund if cancelled 36+ hours before setup window.',
  ),
  _UrgencyTier(
    key: '3d',
    label: '3 Days',
    note: 'Broader design catalogue and sound/lighting add-ons.',
    requiresMidnightCheck: false,
    refundPolicy: '80% refund if cancelled 48+ hours before setup window.',
  ),
  _UrgencyTier(
    key: '4d',
    label: '4 Days',
    note: 'Flexible vendor scheduling for mid-size celebrations.',
    requiresMidnightCheck: false,
    refundPolicy: '85% refund if cancelled 72+ hours before setup window.',
  ),
  _UrgencyTier(
    key: '1w',
    label: '1 Week',
    note: 'Full Quick Booking selection with balanced prep time.',
    requiresMidnightCheck: false,
    refundPolicy: '90% refund if cancelled 5+ days before setup window.',
  ),
];

const _kDesigns = [
  _QuickDesign(
    id: 'qd-ivory-arch',
    title: 'Ivory Candlelight Arch',
    category: 'Birthday / Proposal',
    price: 14500,
    summary: 'Warm draped arch, taper candles, subtle champagne balloon cluster.',
  ),
  _QuickDesign(
    id: 'qd-burgundy-intimate',
    title: 'Burgundy Evening Backdrop',
    category: 'Anniversary / Dinner',
    price: 22500,
    summary: 'Rich velvet drapery, warm uplighting, floral table runner.',
  ),
  _QuickDesign(
    id: 'qd-home-marigold',
    title: 'Heritage Marigold Welcome',
    category: 'Puja / Family Gathering',
    price: 18900,
    summary: 'Fresh marigold doorway garland, brass diyas, soft ivory seating.',
  ),
  _QuickDesign(
    id: 'qd-soiree-lounge',
    title: 'Modern Cocktail Corner',
    category: 'House Party / Launch',
    price: 28000,
    summary: 'Minimalist bar accent wall, geometric florals, warm ambient spotlights.',
  ),
];

class QuickBookingScreen extends StatefulWidget {
  final List<QuickBookingRecord> history;
  final ValueChanged<QuickBookingRecord> onBooked;

  const QuickBookingScreen({
    super.key,
    required this.history,
    required this.onBooked,
  });

  @override
  State<QuickBookingScreen> createState() => _QuickBookingScreenState();
}

class _QuickBookingScreenState extends State<QuickBookingScreen> {
  int _selectedTierIdx = 0;
  int _selectedDesignIdx = 0;
  final _eventTypeCtrl = TextEditingController(text: 'Private Birthday');
  final _locationCtrl = TextEditingController();
  bool _nightRequested = false;
  bool _foodRequested = false;
  bool _policyAccepted = false;

  @override
  void dispose() {
    _eventTypeCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final tier = _kTiers[_selectedTierIdx];
    final design = _kDesigns[_selectedDesignIdx];
    final loc = _locationCtrl.text.trim();
    if (loc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter event location to continue.')),
      );
      return;
    }
    if (!_policyAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the 100% advance and refund policy terms.'),
        ),
      );
      return;
    }
    final record = QuickBookingRecord(
      id: 'QB-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      tierLabel: tier.label,
      designTitle: design.title,
      eventType: _eventTypeCtrl.text.trim().isEmpty
          ? 'Private Celebration'
          : _eventTypeCtrl.text.trim(),
      location: loc,
      totalAmount: design.price,
      nightRequested: _nightRequested,
      foodRequested: _foodRequested,
    );
    widget.onBooked(record);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tier = _kTiers[_selectedTierIdx];
    final design = _kDesigns[_selectedDesignIdx];

    return Scaffold(
      appBar: AppBar(title: const Text('QUICK BOOKING')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          MuveaCard(
            color: MuveaTheme.softBeige,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SHORT-NOTICE PRODUCTION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: MuveaTheme.deepBurgundy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Select your preparation-time tier and approved design. MUVEA assigns verified vendors internally after confirmation.',
                  style: TextStyle(fontSize: 13, height: 1.45, color: MuveaTheme.productionBlack),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const MuveaSectionHeader(
            eyebrow: 'Step 1',
            title: 'Preparation-Time Tier',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_kTiers.length, (i) {
              final t = _kTiers[i];
              final selected = i == _selectedTierIdx;
              return ChoiceChip(
                label: Text(t.label),
                selected: selected,
                selectedColor: MuveaTheme.deepBurgundy,
                labelStyle: TextStyle(
                  color: selected ? MuveaTheme.white : MuveaTheme.productionBlack,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                backgroundColor: MuveaTheme.white,
                side: BorderSide(
                  color: selected ? MuveaTheme.deepBurgundy : MuveaTheme.softBorder,
                ),
                onSelected: (_) => setState(() => _selectedTierIdx = i),
              );
            }),
          ),
          const SizedBox(height: 8),
          MuveaCard(
            color: MuveaTheme.burgundySoft,
            borderColor: MuveaTheme.softBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tier.note,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Refund terms: ${tier.refundPolicy}',
                  style: const TextStyle(fontSize: 12, color: MuveaTheme.secondaryText),
                ),
                if (tier.maxBudget != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Typical ceiling: ${formatINR(tier.maxBudget!)}',
                    style: const TextStyle(fontSize: 11, color: MuveaTheme.deepBurgundy),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          const MuveaSectionHeader(
            eyebrow: 'Step 2',
            title: 'Choose a Ready Design',
          ),
          const SizedBox(height: 10),
          ...List.generate(_kDesigns.length, (i) {
            final d = _kDesigns[i];
            final selected = i == _selectedDesignIdx;
            return MuveaCard(
              margin: const EdgeInsets.only(bottom: 10),
              borderColor: selected ? MuveaTheme.deepBurgundy : MuveaTheme.softBorder,
              color: selected ? MuveaTheme.burgundySoft : MuveaTheme.white,
              onTap: () => setState(() => _selectedDesignIdx = i),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: MuveaTheme.mutedChampagne,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          d.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d.summary,
                          style: const TextStyle(fontSize: 12, color: MuveaTheme.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatINR(d.price),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: MuveaTheme.deepBurgundy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        color: selected ? MuveaTheme.deepBurgundy : MuveaTheme.softBorder,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),

          const MuveaSectionHeader(
            eyebrow: 'Step 3',
            title: 'Event Details & Confirmation',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _eventTypeCtrl,
            decoration: const InputDecoration(labelText: 'Event type'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationCtrl,
            decoration: const InputDecoration(
              labelText: 'Venue / Address',
              hintText: 'e.g., Jubilee Hills, Hyderabad',
            ),
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            value: _nightRequested,
            activeColor: MuveaTheme.deepBurgundy,
            contentPadding: EdgeInsets.zero,
            title: const Text('Late-night / midnight setup required',
                style: TextStyle(fontSize: 13)),
            subtitle: const Text(
              'Feasibility subject to venue curfew and local permissions.',
              style: TextStyle(fontSize: 11, color: MuveaTheme.secondaryText),
            ),
            onChanged: (v) => setState(() => _nightRequested = v ?? false),
          ),
          CheckboxListTile(
            value: _foodRequested,
            activeColor: MuveaTheme.deepBurgundy,
            contentPadding: EdgeInsets.zero,
            title: const Text('Request live food / cake add-on check',
                style: TextStyle(fontSize: 13)),
            subtitle: const Text(
              'Availability depends on partner kitchen capacity on short notice.',
              style: TextStyle(fontSize: 11, color: MuveaTheme.secondaryText),
            ),
            onChanged: (v) => setState(() => _foodRequested = v ?? false),
          ),
          CheckboxListTile(
            value: _policyAccepted,
            activeColor: MuveaTheme.deepBurgundy,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'I acknowledge 100% advance payment & force majeure policy (sample preview mode).',
              style: TextStyle(fontSize: 12),
            ),
            onChanged: (v) => setState(() => _policyAccepted = v ?? false),
          ),
          const SizedBox(height: 12),
          MuveaButton(
            label: 'Confirm Request · ${formatINR(design.price)} (100% Advance)',
            icon: Icons.bolt_outlined,
            expand: true,
            onPressed: _submit,
          ),

          if (widget.history.isNotEmpty) ...[
            const SizedBox(height: 24),
            const MuveaSectionHeader(
              eyebrow: 'Recent',
              title: 'Quick Booking Requests',
            ),
            const SizedBox(height: 8),
            ...widget.history.map(
              (r) => MuveaCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(r.id,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: MuveaTheme.mutedChampagne)),
                        MuveaStatusBadge(label: r.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(r.designTitle,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text(
                      '${r.tierLabel} · ${r.location} · ${formatINR(r.totalAmount)}',
                      style: const TextStyle(fontSize: 12, color: MuveaTheme.secondaryText),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
