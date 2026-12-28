import 'package:flutter/material.dart';
import '../theme/aevum_theme.dart';
import '../widgets/aevum_logo.dart';

class ProfileScreen extends StatefulWidget {
  final int eventCount;
  final int savedCount;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenEvents;
  final VoidCallback onOpenSaved;

  const ProfileScreen({
    super.key,
    required this.eventCount,
    required this.savedCount,
    required this.onOpenSettings,
    required this.onOpenEvents,
    required this.onOpenSaved,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'AEVUM Guest';
  String _email = 'Add your email';
  String _phone = 'Add your phone number';
  String _city = 'Add your city';

  Future<void> _editProfile() async {
    final nameCtrl = TextEditingController(text: _name == 'AEVUM Guest' ? '' : _name);
    final emailCtrl = TextEditingController(text: _email == 'Add your email' ? '' : _email);
    final phoneCtrl = TextEditingController(text: _phone == 'Add your phone number' ? '' : _phone);
    final cityCtrl = TextEditingController(text: _city == 'Add your city' ? '' : _city);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AevumTheme.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Edit Customer Profile',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cityCtrl,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AevumTheme.roseGold,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      setState(() {
        _name = nameCtrl.text.trim().isEmpty ? 'AEVUM Guest' : nameCtrl.text.trim();
        _email = emailCtrl.text.trim().isEmpty ? 'Add your email' : emailCtrl.text.trim();
        _phone = phoneCtrl.text.trim().isEmpty ? 'Add your phone number' : phoneCtrl.text.trim();
        _city = cityCtrl.text.trim().isEmpty ? 'Add your city' : cityCtrl.text.trim();
      });
    }

    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    cityCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // Customer Profile Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AevumTheme.champagne,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AevumTheme.borderWarm),
          ),
          child: Row(
            children: [
              const AevumLogo(size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Customer',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AevumTheme.roseGold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _editProfile,
                icon: const Icon(Icons.edit_outlined, color: AevumTheme.espresso),
                tooltip: 'Edit profile',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Customer Activity Summary
        Row(
          children: [
            Expanded(
              child: _summaryTile(
                label: 'My Events',
                value: '${widget.eventCount}',
                onTap: widget.onOpenEvents,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryTile(
                label: 'Saved Vendors',
                value: '${widget.savedCount}',
                onTap: widget.onOpenSaved,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Customer Contact Details
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AevumTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AevumTheme.borderWarm),
          ),
          child: Column(
            children: [
              _detailRow(Icons.email_outlined, 'Email', _email),
              const Divider(height: 22, color: AevumTheme.champagne),
              _detailRow(Icons.phone_outlined, 'Phone', _phone),
              const Divider(height: 22, color: AevumTheme.champagne),
              _detailRow(Icons.location_on_outlined, 'City', _city),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Settings Entry (Become a vendor & role options live inside Settings)
        Container(
          decoration: BoxDecoration(
            color: AevumTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AevumTheme.borderWarm),
          ),
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            leading: const Icon(Icons.settings_outlined, color: AevumTheme.espresso),
            title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.chevron_right),
            onTap: widget.onOpenSettings,
          ),
        ),
      ],
    );
  }

  Widget _summaryTile({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AevumTheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AevumTheme.borderWarm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 12, color: AevumTheme.umber)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AevumTheme.roseGold),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AevumTheme.umberLight)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
