import 'package:flutter/material.dart';
import '../theme/muvea_theme.dart';
import '../widgets/muvea_components.dart';

class PartnerEventDraft {
  final String id;
  final String title;
  final String model; // 'Partner-Led' | 'Joint Event'
  final String visibility; // 'Private' | 'Public'
  final String city;
  final String date;
  final String termsNote;
  final String status;

  const PartnerEventDraft({
    required this.id,
    required this.title,
    required this.model,
    required this.visibility,
    required this.city,
    required this.date,
    required this.termsNote,
    this.status = 'Pending Review',
  });
}

class PartnerScreen extends StatefulWidget {
  final List<PartnerEventDraft> events;
  final ValueChanged<PartnerEventDraft> onCreateEvent;

  const PartnerScreen({
    super.key,
    required this.events,
    required this.onCreateEvent,
  });

  @override
  State<PartnerScreen> createState() => _PartnerScreenState();
}

class _PartnerScreenState extends State<PartnerScreen> {
  String _model = 'Partner-Led';
  String _visibility = 'Public';
  final _titleCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Hyderabad');
  final _dateCtrl = TextEditingController(text: '2027-03-14');
  final _termsCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _cityCtrl.dispose();
    _dateCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an event title.')),
      );
      return;
    }
    widget.onCreateEvent(
      PartnerEventDraft(
        id: 'PE-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        title: title,
        model: _model,
        visibility: _visibility,
        city: _cityCtrl.text.trim().isEmpty ? 'Hyderabad' : _cityCtrl.text.trim(),
        date: _dateCtrl.text.trim().isEmpty ? 'TBD' : _dateCtrl.text.trim(),
        termsNote: _termsCtrl.text.trim(),
      ),
    );
    _titleCtrl.clear();
    _termsCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partner event submitted for MUVEA review.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PARTNER VERSION')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          MuveaCard(
            color: MuveaTheme.softBeige,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EVENT ORGANISER COLLABORATION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: MuveaTheme.deepBurgundy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Choose Model A (Partner-Led) for full organiser ownership, or Model B (Joint Event) with custom event-specific terms—no fixed revenue-share percentage is hardcoded.',
                  style: TextStyle(fontSize: 13, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const MuveaSectionHeader(
            eyebrow: 'Model',
            title: 'Select Partnership Structure',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MuveaCard(
                  color: _model == 'Partner-Led' ? MuveaTheme.burgundySoft : MuveaTheme.white,
                  borderColor: _model == 'Partner-Led'
                      ? MuveaTheme.deepBurgundy
                      : MuveaTheme.softBorder,
                  onTap: () => setState(() => _model = 'Partner-Led'),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MODEL A',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: MuveaTheme.mutedChampagne)),
                      SizedBox(height: 2),
                      Text('Partner-Led',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      SizedBox(height: 4),
                      Text('Organiser leads; MUVEA supplies production & ticketing.',
                          style: TextStyle(fontSize: 11, color: MuveaTheme.secondaryText)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MuveaCard(
                  color: _model == 'Joint Event' ? MuveaTheme.burgundySoft : MuveaTheme.white,
                  borderColor: _model == 'Joint Event'
                      ? MuveaTheme.deepBurgundy
                      : MuveaTheme.softBorder,
                  onTap: () => setState(() => _model = 'Joint Event'),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MODEL B',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: MuveaTheme.mutedChampagne)),
                      SizedBox(height: 2),
                      Text('Joint Event',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      SizedBox(height: 4),
                      Text('Co-produced with custom event-specific agreement.',
                          style: TextStyle(fontSize: 11, color: MuveaTheme.secondaryText)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          const MuveaSectionHeader(
            eyebrow: 'Proposal',
            title: 'Create Partner Event',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Event title',
              hintText: 'e.g., Deccan Heritage Jazz Night',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _dateCtrl,
                  decoration: const InputDecoration(labelText: 'Event date'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Public', label: Text('Public (Ticketed)')),
              ButtonSegment(value: 'Private', label: Text('Private')),
            ],
            selected: {_visibility},
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                return states.contains(WidgetState.selected)
                    ? MuveaTheme.deepBurgundy
                    : MuveaTheme.white;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                return states.contains(WidgetState.selected)
                    ? MuveaTheme.white
                    : MuveaTheme.productionBlack;
              }),
            ),
            onSelectionChanged: (s) => setState(() => _visibility = s.first),
          ),
          if (_model == 'Joint Event') ...[
            const SizedBox(height: 12),
            TextField(
              controller: _termsCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Proposed joint agreement terms',
                hintText: 'Outline production split, responsibilities, and custom commercial notes.',
              ),
            ),
          ],
          const SizedBox(height: 14),
          MuveaButton(
            label: 'Submit Partner Event Proposal',
            icon: Icons.handshake_outlined,
            expand: true,
            onPressed: _submit,
          ),

          if (widget.events.isNotEmpty) ...[
            const SizedBox(height: 24),
            const MuveaSectionHeader(
              eyebrow: 'Pipeline',
              title: 'Your Submitted Events',
            ),
            const SizedBox(height: 8),
            ...widget.events.map(
              (ev) => MuveaCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${ev.model} · ${ev.visibility}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: MuveaTheme.mutedChampagne,
                          ),
                        ),
                        MuveaStatusBadge(label: ev.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(ev.title,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text('${ev.city} · ${ev.date}',
                        style: const TextStyle(fontSize: 12, color: MuveaTheme.secondaryText)),
                    if (ev.termsNote.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(ev.termsNote,
                          style: const TextStyle(fontSize: 12, color: MuveaTheme.productionBlack)),
                    ],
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
