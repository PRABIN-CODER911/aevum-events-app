import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/sample_data.dart';
import 'models/aevum_models.dart';
import 'screens/become_vendor_screen.dart';
import 'screens/custom_package_builder_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/my_events_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/role_dashboards.dart';
import 'screens/settings_screen.dart';
import 'screens/vendor_detail_screen.dart';
import 'theme/aevum_theme.dart';
import 'widgets/aevum_logo.dart';

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safely initialize Supabase only when public URL + Anon Key are supplied via --dart-define.
  // NEVER embed the service_role key inside the Flutter app.
  if (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
  }

  runApp(const AevumApp());
}

class AevumApp extends StatelessWidget {
  const AevumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AEVUM Events',
      debugShowCheckedModeBanner: false,
      theme: AevumTheme.light,
      home: const AevumShell(),
    );
  }
}

class AevumShell extends StatefulWidget {
  const AevumShell({super.key});

  @override
  State<AevumShell> createState() => _AevumShellState();
}

class _AevumShellState extends State<AevumShell> {
  UserRole _role = UserRole.customer;
  int _tabIndex = 0;
  String _exploreCategory = 'All';
  final List<Vendor> _vendors = List.of(kSampleVendors);
  final Set<String> _favorites = {'v-atelier-verve'};
  final List<CustomPackageDraft> _requests = [
    const CustomPackageDraft(
      id: 'req-royal-bday',
      title: 'Royal Blue & Silver 30th Milestone',
      eventType: 'Milestone Birthday',
      eventDate: '2027-02-20',
      location: 'Taj Krishna Ballroom, Hyderabad',
      guestCount: 300,
      totalBudget: 650000,
      services: ['Stage Production', 'Decoration', 'Photography', 'Catering'],
      requirements:
          'Curved royal blue velvet stage, white floral entrance, cold fireworks subject to venue permit.',
      designReferences: [],
    ),
  ];

  void _toggleFavorite(String id) {
    setState(() {
      if (_favorites.contains(id)) {
        _favorites.remove(id);
      } else {
        _favorites.add(id);
      }
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: AevumTheme.espresso,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openBuilder({Vendor? preselectedVendor}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomPackageBuilderScreen(
          preselectedVendor: preselectedVendor,
          onSubmit: (draft) {
            setState(() {
              _requests.insert(0, draft);
              _tabIndex = 2;
            });
            final toText = draft.targetVendorName ??
                'matching ${draft.services.join(', ')} vendors';
            _showMessage('Quotation sent to $toText.');
          },
        ),
      ),
    );
  }

  void _openVendorDetail(Vendor vendor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => StatefulBuilder(
          builder: (_, setRouteState) => VendorDetailScreen(
            vendor: vendor,
            isSaved: _favorites.contains(vendor.id),
            onToggleFavorite: () {
              _toggleFavorite(vendor.id);
              setRouteState(() {});
            },
            onRequestQuotation: () {
              Navigator.of(routeContext).pop();
              _openBuilder(preselectedVendor: vendor);
            },
          ),
        ),
      ),
    );
  }

  void _openBecomeVendor({bool isAdminDirectAdd = false}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BecomeVendorScreen(
          isAdminDirectAdd: isAdminDirectAdd,
          onSubmitVendor: (vendor) {
            setState(() => _vendors.insert(0, vendor));
            if (isAdminDirectAdd) {
              _showMessage('${vendor.businessName} added to Explore.');
            } else {
              _showMessage(
                'Application submitted! Admin can approve it in Settings → Admin Console.',
              );
            }
          },
        ),
      ),
    );
  }

  void _approveVendor(String vendorId) {
    setState(() {
      final idx = _vendors.indexWhere((v) => v.id == vendorId);
      if (idx != -1) {
        _vendors[idx] = _vendors[idx].copyWith(
          approvalStatus: 'approved',
          verified: true,
        );
      }
    });
    _showMessage('Vendor approved and now visible to customers.');
  }

  void _rejectVendor(String vendorId) {
    setState(() {
      final idx = _vendors.indexWhere((v) => v.id == vendorId);
      if (idx != -1) {
        _vendors[idx] = _vendors[idx].copyWith(approvalStatus: 'rejected');
      }
    });
    _showMessage('Vendor application rejected.');
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (settingsContext) => SettingsScreen(
          currentRole: _role,
          pendingVendorCount:
              _vendors.where((v) => v.approvalStatus == 'pending').length,
          onOpenBecomeVendor: () => _openBecomeVendor(),
          onSwitchRole: (next) {
            Navigator.of(settingsContext).pop();
            setState(() => _role = next);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_role != UserRole.customer) {
      return RoleDashboardScreen(
        role: _role,
        vendors: _vendors,
        requests: _requests,
        onReturnCustomer: () => setState(() => _role = UserRole.customer),
        onAdminAddVendor: () => _openBecomeVendor(isAdminDirectAdd: true),
        onApproveVendor: _approveVendor,
        onRejectVendor: _rejectVendor,
      );
    }

    final screens = [
      HomeScreen(
        vendors: _vendors,
        offers: kSampleOffers,
        favorites: _favorites,
        onToggleFavorite: _toggleFavorite,
        onSelectVendor: _openVendorDetail,
        onOpenBuilder: () => _openBuilder(),
        onOpenExplore: () => setState(() {
          _exploreCategory = 'All';
          _tabIndex = 1;
        }),
        onSelectCategory: (cat) => setState(() {
          _exploreCategory = cat;
          _tabIndex = 1;
        }),
      ),
      ExploreScreen(
        vendors: _vendors,
        favorites: _favorites,
        initialCategory: _exploreCategory,
        onToggleFavorite: _toggleFavorite,
        onSelectVendor: _openVendorDetail,
      ),
      MyEventsScreen(
        requests: _requests,
        onOpenBuilder: () => _openBuilder(),
      ),
      FavoritesScreen(
        vendors: _vendors,
        favorites: _favorites,
        onToggleFavorite: _toggleFavorite,
        onSelectVendor: _openVendorDetail,
      ),
      ProfileScreen(
        eventCount: _requests.length,
        savedCount: _favorites.length,
        onOpenSettings: _openSettings,
        onOpenEvents: () => setState(() => _tabIndex = 2),
        onOpenSaved: () => setState(() => _tabIndex = 3),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            AevumLogo(size: 30),
            SizedBox(width: 10),
            Text('AEVUM'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: () => _openBuilder(),
              style: TextButton.styleFrom(
                backgroundColor: AevumTheme.espresso,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('New Quote', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
      body: screens[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explore'),
          NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note),
              label: 'Events'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Saved'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
