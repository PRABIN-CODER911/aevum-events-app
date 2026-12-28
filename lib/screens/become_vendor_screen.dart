import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/aevum_models.dart';
import '../theme/aevum_theme.dart';

class BecomeVendorScreen extends StatefulWidget {
  final ValueChanged<Vendor> onSubmitVendor;
  final bool isAdminDirectAdd;

  const BecomeVendorScreen({
    super.key,
    required this.onSubmitVendor,
    this.isAdminDirectAdd = false,
  });

  @override
  State<BecomeVendorScreen> createState() => _BecomeVendorScreenState();
}

class _BecomeVendorScreenState extends State<BecomeVendorScreen> {
  final _picker = ImagePicker();
  final _nameCtrl = TextEditingController();
  final _ownerCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '25000');
  final _descCtrl = TextEditingController();
  String _category = kAllCategories.first;
  final List<String> _eventPhotoPaths = [];
  String? _proofDocName;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ownerCtrl.dispose();
    _cityCtrl.dispose();
    _locationCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEventPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await File(file.path).length();
    if (bytes > 5 * 1024 * 1024) {
      setState(() => _error = 'Each event photo must be smaller than 5 MB.');
      return;
    }
    setState(() {
      _error = null;
      _eventPhotoPaths.add(file.path);
    });
  }

  Future<void> _pickProofDoc() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() {
      _error = null;
      _proofDocName = file.name;
    });
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your Shop / Business Name.');
      return;
    }
    if (!widget.isAdminDirectAdd && _ownerCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter the Owner Full Name for verification.');
      return;
    }
    if (_cityCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your city.');
      return;
    }
    if (!widget.isAdminDirectAdd && _eventPhotoPaths.isEmpty) {
      setState(() => _error =
          'Upload at least 1 real past event photo so Admin can verify your business.');
      return;
    }

    final price = double.tryParse(_priceCtrl.text.trim()) ?? 5000;
    final vendor = Vendor(
      id: 'v-${DateTime.now().millisecondsSinceEpoch}',
      businessName: _nameCtrl.text.trim(),
      category: _category,
      city: _cityCtrl.text.trim(),
      location: _locationCtrl.text.trim().isEmpty
          ? _cityCtrl.text.trim()
          : _locationCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? 'Owner: ${_ownerCtrl.text.trim()}. Custom event services by ${_nameCtrl.text.trim()}.'
          : 'Owner: ${_ownerCtrl.text.trim()}. ${_descCtrl.text.trim()}',
      contactPhone: _phoneCtrl.text.trim().isEmpty ? 'Not provided' : _phoneCtrl.text.trim(),
      contactEmail: _emailCtrl.text.trim().isEmpty ? 'Not provided' : _emailCtrl.text.trim(),
      verified: widget.isAdminDirectAdd,
      approvalStatus: widget.isAdminDirectAdd ? 'approved' : 'pending',
      rating: 0,
      reviewCount: 0,
      startingPrice: price < 5000 ? 5000 : price,
      feeRatePercent: 5,
    );
    widget.onSubmitVendor(vendor);
    Navigator.of(context).pop(vendor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isAdminDirectAdd ? 'ADD VENDOR' : 'VENDOR VERIFICATION',
          style: const TextStyle(fontSize: 14, letterSpacing: 1.4, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AevumTheme.champagne,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AevumTheme.borderWarm),
            ),
            child: Text(
              widget.isAdminDirectAdd
                  ? 'Add a verified vendor directly to the AEVUM marketplace.'
                  : 'No one can become a vendor directly. Submit your Shop Name, Owner Name, and real past Event Photos for Admin verification. For full vendor tools, use the separate AEVUM Partner app.',
              style: const TextStyle(fontSize: 13, height: 1.45, color: AevumTheme.umber),
            ),
          ),
          const SizedBox(height: 16),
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
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Shop / Business Name *'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ownerCtrl,
            decoration: const InputDecoration(labelText: 'Owner Full Name *'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Main Service Category'),
            items: kAllCategories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cityCtrl,
            decoration: const InputDecoration(labelText: 'City *'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationCtrl,
            decoration: const InputDecoration(labelText: 'Shop Area / Address'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Owner Phone Number'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Business Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Starting Price (₹)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Short Description of Services'),
          ),
          const SizedBox(height: 18),
          if (!widget.isAdminDirectAdd) ...[
            const Text('Past Event Photos * (at least 1 required)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickEventPhoto,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Upload Event Photo'),
            ),
            if (_eventPhotoPaths.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _eventPhotoPaths
                    .asMap()
                    .entries
                    .map(
                      (entry) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(entry.value),
                              width: 76,
                              height: 76,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _eventPhotoPaths.removeAt(entry.key)),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: AevumTheme.espresso,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 12, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickProofDoc,
              icon: const Icon(Icons.badge_outlined),
              label: Text(_proofDocName ?? 'Upload Owner ID / Shop Proof (optional)'),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AevumTheme.roseGold,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(widget.isAdminDirectAdd
                ? 'Add Vendor Now'
                : 'Submit Documents for Verification'),
          ),
        ],
      ),
    );
  }
}
