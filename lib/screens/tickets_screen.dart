import 'package:flutter/material.dart';
import '../models/aevum_models.dart';
import '../theme/muvea_theme.dart';
import '../widgets/muvea_components.dart';

class PublicEventListing {
  final String id;
  final String title;
  final String city;
  final String date;
  final String venue;
  final double price;
  final String category;

  const PublicEventListing({
    required this.id,
    required this.title,
    required this.city,
    required this.date,
    required this.venue,
    required this.price,
    required this.category,
  });
}

class DigitalTicketPass {
  final String code;
  final String eventTitle;
  final String holderName;
  final double paidAmount;
  final bool checkedIn;
  final String? checkedInAt;

  const DigitalTicketPass({
    required this.code,
    required this.eventTitle,
    required this.holderName,
    required this.paidAmount,
    this.checkedIn = false,
    this.checkedInAt,
  });

  DigitalTicketPass copyWith({bool? checkedIn, String? checkedInAt}) {
    return DigitalTicketPass(
      code: code,
      eventTitle: eventTitle,
      holderName: holderName,
      paidAmount: paidAmount,
      checkedIn: checkedIn ?? this.checkedIn,
      checkedInAt: checkedInAt ?? this.checkedInAt,
    );
  }
}

const _kPublicEvents = [
  PublicEventListing(
    id: 'pub-symphony',
    title: 'Ivory Courtyard Symphony',
    city: 'Hyderabad',
    date: '2027-02-28',
    venue: 'Falaknuma Lawn',
    price: 2499,
    category: 'Concert',
  ),
  PublicEventListing(
    id: 'pub-design-expo',
    title: 'MUVEA Bridal & Stage Showcase',
    city: 'Bengaluru',
    date: '2027-03-19',
    venue: 'Leela Palace Pavilion',
    price: 1299,
    category: 'Exhibition',
  ),
  PublicEventListing(
    id: 'pub-gala-dinner',
    title: 'Autumn Culinary Gala',
    city: 'Mumbai',
    date: '2027-04-04',
    venue: 'Mahalaxmi Terrace',
    price: 4999,
    category: 'Gala Dinner',
  ),
];

class TicketsScreen extends StatefulWidget {
  final List<DigitalTicketPass> tickets;
  final ValueChanged<DigitalTicketPass> onBuyTicket;
  final String Function(String code) onValidateCode;

  const TicketsScreen({
    super.key,
    required this.tickets,
    required this.onBuyTicket,
    required this.onValidateCode,
  });

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final _scanCtrl = TextEditingController();
  String? _scanFeedback;

  @override
  void dispose() {
    _scanCtrl.dispose();
    super.dispose();
  }

  void _purchase(PublicEventListing event) {
    final code =
        'MV-${event.id.substring(4, 7).toUpperCase()}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    widget.onBuyTicket(
      DigitalTicketPass(
        code: code,
        eventTitle: event.title,
        holderName: 'Guest Pass',
        paidAmount: event.price,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Digital pass issued: $code (sample preview)')),
    );
  }

  void _validate() {
    final code = _scanCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() {
      _scanFeedback = widget.onValidateCode(code);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MUVEA TICKETS')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const MuveaSectionHeader(
            eyebrow: 'Public Events',
            title: 'Discover & Reserve',
          ),
          const SizedBox(height: 10),
          ..._kPublicEvents.map(
            (ev) => MuveaCard(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ev.category.toUpperCase()} · ${ev.city.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: MuveaTheme.mutedChampagne,
                        ),
                      ),
                      Text(
                        formatINR(ev.price),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: MuveaTheme.deepBurgundy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(ev.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${ev.venue} · ${ev.date}',
                      style: const TextStyle(fontSize: 12, color: MuveaTheme.secondaryText)),
                  const SizedBox(height: 12),
                  MuveaButton(
                    label: 'Reserve Digital Pass',
                    icon: Icons.confirmation_num_outlined,
                    expand: true,
                    onPressed: () => _purchase(ev),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),
          const MuveaSectionHeader(
            eyebrow: 'Wallet',
            title: 'My Digital Passes',
          ),
          const SizedBox(height: 8),
          if (widget.tickets.isEmpty)
            const MuveaCard(
              child: Text(
                'No tickets reserved yet. Reserve a public event above to generate a unique pass ID.',
                style: TextStyle(fontSize: 13, color: MuveaTheme.secondaryText),
              ),
            )
          else
            ...widget.tickets.map(
              (t) => MuveaCard(
                margin: const EdgeInsets.only(bottom: 10),
                color: t.checkedIn ? MuveaTheme.softBeige : MuveaTheme.white,
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: MuveaTheme.burgundySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.qr_code_2, color: MuveaTheme.deepBurgundy, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.eventTitle,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text(t.code,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: MuveaTheme.deepBurgundy)),
                        ],
                      ),
                    ),
                    MuveaStatusBadge(
                      label: t.checkedIn ? 'Checked In' : 'Valid',
                      background: t.checkedIn ? MuveaTheme.softBorder : MuveaTheme.burgundySoft,
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 18),
          const MuveaSectionHeader(
            eyebrow: 'Gate Staff Preview',
            title: 'Duplicate-Safe Check-In',
          ),
          const SizedBox(height: 8),
          MuveaCard(
            color: MuveaTheme.softBeige,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _scanCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Enter pass code',
                    hintText: 'e.g., MV-SYM-1234',
                  ),
                ),
                const SizedBox(height: 10),
                MuveaButton(
                  label: 'Validate Pass',
                  icon: Icons.verified_user_outlined,
                  expand: true,
                  onPressed: _validate,
                ),
                if (_scanFeedback != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _scanFeedback!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: MuveaTheme.deepBurgundy,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
