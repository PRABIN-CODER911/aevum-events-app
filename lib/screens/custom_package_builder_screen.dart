import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class CustomPackageBuilderScreen extends StatefulWidget {
  final ValueChanged<CustomPackageDraft> onSubmit;
  final Vendor? preselectedVendor;

  const CustomPackageBuilderScreen({
    super.key,
    required this.onSubmit,
    this.preselectedVendor,
  });

  @override
  State<CustomPackageBuilderScreen> createState() =>
      _CustomPackageBuilderScreenState();
}

class _CustomPackageBuilderScreenState
    extends State<CustomPackageBuilderScreen> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController(text: '200');
  final _budgetCtrl = TextEditingController(text: '500000');
  final _requirementsCtrl = TextEditingController();
  final _refTitleCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _eventType = 'Wedding & Reception';
  String _refCategory = 'Decoration';
  bool _refMandatory = true;
  bool _sharedWithPlanner = true;
  late final Set<String> _selectedServices;
  final List<DesignReferenceItem> _references = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedServices = {
      widget.preselectedVendor?.category ?? 'Decoration',
    };
    if (widget.preselectedVendor != null) {
      _titleCtrl.text = 'Quote for ${widget.preselectedVendor!.businessName}';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _guestsCtrl.dispose();
    _budgetCtrl.dispose();
    _requirementsCtrl.dispose();
    _refTitleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDesignReference() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await File(file.path).length();
    if (bytes > 5 * 1024 * 1024) {
      setState(() => _error = 'Please choose an image smaller than 5 MB.');
      return;
    }
    setState(() {
      _error = null;
      _references.add(
        DesignReferenceItem(
          id: 'ref-${DateTime.now().millisecondsSinceEpoch}',
          title: _refTitleCtrl.text.trim().isEmpty
              ? file.name
              : _refTitleCtrl.text.trim(),
          category: _refCategory,
          localPath: file.path,
          instructions: 'Original uploaded image preserved intact.',
          mandatory: _refMandatory,
        ),
      );
      _refTitleCtrl.clear();
    });
  }

  void _submit() {
    final budget = double.tryParse(_budgetCtrl.text.trim()) ?? 0;
    if (_titleCtrl.text.trim().isEmpty || _locationCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Enter an event title and venue/location.');
      return;
    }
    if (budget < kBudgetMin) {
      setState(() =>
          _error = 'Budget must be at least ₹5,000 (amounts above ₹5 Cr are welcome).');
      return;
    }
    widget.onSubmit(
      CustomPackageDraft(
        id: 'req-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        eventType: _eventType,
        eventDate: '2027-03-14',
        location: _locationCtrl.text.trim(),
        guestCount: int.tryParse(_guestsCtrl.text.trim()) ?? 100,
        totalBudget: budget,
        services: _selectedServices.toList(),
        requirements: _requirementsCtrl.text.trim(),
        designReferences: List.of(_references),
        targetVendorId: widget.preselectedVendor?.id,
        targetVendorName: widget.preselectedVendor?.businessName,
        sharedWithPlanner: _sharedWithPlanner,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final parsedBudget = double.tryParse(_budgetCtrl.text.trim()) ?? 0;
    final targetVendor = widget.preselectedVendor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          targetVendor != null ? 'REQUEST QUOTATION' : 'CUSTOM PACKAGE',
          style: const TextStyle(
              fontSize: 14, letterSpacing: 1.4, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          // Clear Quotation Recipient Card
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AevumTheme.champagne,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Who receives this quotation?',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  targetVendor != null
                      ? '• ${targetVendor.businessName} (selected vendor)\n'
                          '• ${_sharedWithPlanner ? 'AEVUM Planner (to help compare quotes)\n' : ''}'
                          '• AEVUM Admin (for booking oversight)'
                      : '• Approved vendors matching your selected services\n'
                          '• ${_sharedWithPlanner ? 'AEVUM Planner (to help coordinate)\n' : ''}'
                          '• AEVUM Admin (for booking oversight)',
                  style: const TextStyle(
                      fontSize: 12, height: 1.45, color: AevumTheme.umber),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeThumbColor: AevumTheme.roseGold,
                  title: const Text('Also share with AEVUM Planner',
                      style: TextStyle(fontSize: 13)),
                  value: _sharedWithPlanner,
                  onChanged: (v) => setState(() => _sharedWithPlanner = v),
                ),
              ],
            ),
          ),

          if (_error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5B8B8)),
              ),
              child: Text(_error!,
                  style: const TextStyle(color: Color(0xFF8F2D2D), fontSize: 13)),
            ),

          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Event Title *'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _eventType,
            decoration: const InputDecoration(labelText: 'Event Type'),
            items: const [
              'Wedding & Reception',
              'Milestone Birthday',
              'Engagement Ceremony',
              'Corporate Summit',
              'Private Dinner',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _eventType = v ?? _eventType),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationCtrl,
            decoration: const InputDecoration(labelText: 'Venue or City *'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _guestsCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Expected Guests'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _budgetCtrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Budget (₹5 K – ₹5 Cr+ · uncapped)',
              helperText: parsedBudget > 0
                  ? '${formatINR(parsedBudget)} (${parsedBudget > kBudgetSliderMax ? '${formatINRCompact(parsedBudget)} · ₹5 Cr+' : formatINRCompact(parsedBudget)})'
                  : 'Enter any amount ≥ ₹5,000',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              5000.0,
              50000.0,
              250000.0,
              1000000.0,
              10000000.0,
              50000000.0,
            ]
                .map((p) => ActionChip(
                      label: Text(
                          p == kBudgetSliderMax ? '₹5 Cr+' : formatINRCompact(p)),
                      backgroundColor: AevumTheme.champagne,
                      onPressed: () =>
                          setState(() => _budgetCtrl.text = p.toInt().toString()),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),

          const Text('Design Photos (optional · originals kept intact)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _refTitleCtrl,
            decoration:
                const InputDecoration(labelText: 'Photo label (optional)'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _refCategory,
                  decoration: const InputDecoration(labelText: 'Section'),
                  items: kDesignCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _refCategory = v ?? _refCategory),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Must-have'),
                selected: _refMandatory,
                onSelected: (v) => setState(() => _refMandatory = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickDesignReference,
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload Design Photo'),
          ),
          if (_references.isNotEmpty) ...[
            const SizedBox(height: 8),
            ..._references.map(
              (r) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.image_outlined, color: AevumTheme.roseGold),
                title: Text(r.title),
                subtitle: Text(
                    '${r.category} · ${r.mandatory ? 'Must-have' : 'Inspiration'}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(() => _references.remove(r)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),

          const Text('Services Needed',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kAllCategories.map((cat) {
              final active = _selectedServices.contains(cat);
              return FilterChip(
                label: Text(cat, style: const TextStyle(fontSize: 12)),
                selected: active,
                selectedColor: AevumTheme.roseBlush,
                onSelected: (v) => setState(() {
                  if (v) {
                    _selectedServices.add(cat);
                  } else if (_selectedServices.length > 1) {
                    _selectedServices.remove(cat);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _requirementsCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes / Special Requests',
              hintText: 'Colours, stage ideas, timing, catering needs...',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AevumTheme.roseGold,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Send Quotation Request'),
          ),
        ],
      ),
    );
  }
}
