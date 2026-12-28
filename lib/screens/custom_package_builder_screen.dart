import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class CustomPackageBuilderScreen extends StatefulWidget {
  final ValueChanged<CustomPackageDraft> onSubmit;

  const CustomPackageBuilderScreen({super.key, required this.onSubmit});

  @override
  State<CustomPackageBuilderScreen> createState() =>
      _CustomPackageBuilderScreenState();
}

class _CustomPackageBuilderScreenState
    extends State<CustomPackageBuilderScreen> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _guestsCtrl = TextEditingController(text: '250');
  final _budgetCtrl = TextEditingController(text: '500000');
  final _requirementsCtrl = TextEditingController();
  final _refTitleCtrl = TextEditingController();
  final _picker = ImagePicker();

  String _eventType = 'Wedding & Reception';
  String _refCategory = 'Decoration';
  bool _refMandatory = true;
  final Set<String> _selectedServices = {'Decoration'};
  final List<DesignReferenceItem> _references = [];
  String? _error;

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
      setState(() => _error = 'Budget must be at least ₹5,000 (amounts above ₹5 Cr are welcome).');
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
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final parsedBudget = double.tryParse(_budgetCtrl.text.trim()) ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('CUSTOM PACKAGE')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5B8B8)),
              ),
              child: Text(_error!, style: const TextStyle(color: Color(0xFF8F2D2D), fontSize: 13)),
            ),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Event Title'),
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
            decoration: const InputDecoration(labelText: 'Venue or Location'),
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
              labelText: 'Overall Budget (₹5 K – ₹5 Cr+ · no upper cap)',
              helperText: parsedBudget > 0
                  ? '${formatINR(parsedBudget)} (${parsedBudget > kBudgetSliderMax ? '${formatINRCompact(parsedBudget)} · ₹5 Cr+' : formatINRCompact(parsedBudget)})'
                  : 'Enter any amount ≥ ₹5,000',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [5000.0, 50000.0, 250000.0, 1000000.0, 10000000.0, 50000000.0]
                .map((p) => ActionChip(
                      label: Text(p == kBudgetSliderMax ? '₹5 Cr+' : formatINRCompact(p)),
                      backgroundColor: AevumTheme.champagne,
                      onPressed: () => setState(() => _budgetCtrl.text = p.toInt().toString()),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          const Text('Design Inspiration Board (originals kept intact)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _refTitleCtrl,
            decoration: const InputDecoration(labelText: 'Reference Title (optional)'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _refCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: kDesignCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _refCategory = v ?? _refCategory),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Mandatory'),
                selected: _refMandatory,
                onSelected: (v) => setState(() => _refMandatory = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickDesignReference,
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload Design Reference Image'),
          ),
          if (_references.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._references.map((r) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.image_outlined, color: AevumTheme.roseGold),
                  title: Text(r.title),
                  subtitle: Text('${r.category} · ${r.mandatory ? 'Mandatory' : 'Optional'}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _references.remove(r)),
                  ),
                )),
          ],
          const SizedBox(height: 20),
          const Text('Combine Services', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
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
              labelText: 'Custom Requirements Brief',
              hintText: 'Describe colours, mandap/stage ideas, cold fireworks subject to venue permit, catering count...',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AevumTheme.roseGold,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Submit Custom Quotation Request'),
          ),
        ],
      ),
    );
  }
}
