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
import 'screens/partner_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quick_booking_screen.dart';
import 'screens/role_dashboards.dart';
import 'screens/settings_screen.dart';
import 'screens/tickets_screen.dart';
import 'screens/vendor_detail_screen.dart';
import 'theme/muvea_theme.dart';
import 'widgets/aevum_logo.dart';
import 'widgets/muvea_living_canvas.dart';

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
      title: 'MUVEA Events',
      debugShowCheckedModeBanner: false,
      theme: MuveaTheme.light,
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
  int _tabIndex = 0; // 0=Home, 1=Explore, 2=Create(action), 3=My Events, 4=Profile
  double _scrollOffset = 0;
  String _exploreCategory = 'All';

  final List<Vendor> _vendors = List.of(kSampleVendors);
  final Set<String> _favorites = {'v-atelier-verve'};
  final List<QuickBookingRecord> _quickBookings = [];
  final List<PartnerEventDraft> _partnerEvents = [];
  final List<DigitalTicketPass> _tickets = [];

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
        backgroundColor: MuveaTheme.productionBlack,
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
              _tabIndex = 3;
            });
            final toText = draft.targetVendorName ??
                'matching ${draft.services.join(', ')} vendors';
            _showMessage('Quotation sent to $toText.');
          },
        ),
      ),
    );
  }

  void _openQuickBooking() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuickBookingScreen(
          history: _quickBookings,
          onBooked: (record) {
            setState(() => _quickBookings.insert(0, record));
            _showMessage(
              'Quick Booking ${record.id} submitted (${record.tierLabel}). Vendor assignment pending.',
            );
          },
        ),
      ),
    );
  }

  void _openPartnerVersion() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PartnerScreen(
          events: _partnerEvents,
          onCreateEvent: (draft) {
            setState(() => _partnerEvents.insert(0, draft));
          },
        ),
      ),
    );
  }

  void _openTickets() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => StatefulBuilder(
          builder: (_, setRouteState) => TicketsScreen(
            tickets: _tickets,
            onBuyTicket: (ticket) {
              setState(() => _tickets.insert(0, ticket));
              setRouteState(() {});
            },
            onValidateCode: (code) {
              final idx = _tickets.indexWhere((t) => t.code.toUpperCase() == code);
              if (idx == -1) {
                return 'Rejected: Pass code $code was not found.';
              }
              final existing = _tickets[idx];
              if (existing.checkedIn) {
                return 'Blocked (Duplicate): Already checked in at ${existing.checkedInAt ?? 'earlier'}.';
              }
              final ts = TimeOfDay.now().format(context);
              setState(() {
                _tickets[idx] = existing.copyWith(checkedIn: true, checkedInAt: ts);
              });
              setRouteState(() {});
              return 'Accepted: ${existing.eventTitle} ($code) checked in at $ts.';
            },
          ),
        ),
      ),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('FAVORITES')),
          body: FavoritesScreen(
            vendors: _vendors,
            favorites: _favorites,
            onToggleFavorite: _toggleFavorite,
            onSelectVendor: _openVendorDetail,
          ),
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

    final Widget activeBody;
    switch (_tabIndex) {
      case 1:
        activeBody = ExploreScreen(
          vendors: _vendors,
          favorites: _favorites,
          initialCategory: _exploreCategory,
          onToggleFavorite: _toggleFavorite,
          onSelectVendor: _openVendorDetail,
        );
        break;
      case 3:
        activeBody = MyEventsScreen(
          requests: _requests,
          onOpenBuilder: () => _openBuilder(),
        );
        break;
      case 4:
        activeBody = ProfileScreen(
          eventCount: _requests.length + _quickBookings.length,
          savedCount: _favorites.length,
          onOpenSettings: _openSettings,
          onOpenEvents: () => setState(() => _tabIndex = 3),
          onOpenSaved: _openFavorites,
        );
        break;
      default:
        activeBody = HomeScreen(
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
          onOpenQuickBooking: _openQuickBooking,
          onOpenPartner: _openPartnerVersion,
          onOpenTickets: _openTickets,
          onOpenProfile: () => setState(() => _tabIndex = 4),
          onScrollChanged: (px) {
            if ((px - _scrollOffset).abs() > 3) {
              setState(() => _scrollOffset = px);
            }
          },
        );
    }

    return Scaffold(
      appBar: _tabIndex == 0
          ? null
          : AppBar(
              title: const Row(
                children: [
                  AevumLogo(size: 30),
                  SizedBox(width: 10),
                  Text('MUVEA'),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'MUVEA Tickets',
                  onPressed: _openTickets,
                  icon: const Icon(Icons.confirmation_num_outlined,
                      color: MuveaTheme.deepBurgundy),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    tooltip: 'Settings',
                    onPressed: _openSettings,
                    icon: const Icon(Icons.settings_outlined,
                        color: MuveaTheme.productionBlack),
                  ),
                ),
              ],
            ),
      body: MuveaLivingCanvas(
        scrollOffset: _scrollOffset,
        child: activeBody,
      ),
      extendBody: true,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: SizedBox(
          height: 76,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 62,
                decoration: BoxDecoration(
                  color: MuveaTheme.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: MuveaTheme.softBorder),
                  boxShadow: [
                    BoxShadow(
                      color: MuveaTheme.deepBurgundy.withValues(alpha: 0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavTab(
                      icon: _tabIndex == 0 ? Icons.home : Icons.home_outlined,
                      label: 'Home',
                      active: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                    _NavTab(
                      icon: _tabIndex == 1 ? Icons.explore : Icons.explore_outlined,
                      label: 'Explore',
                      active: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                    const SizedBox(width: 54),
                    _NavTab(
                      icon: _tabIndex == 3 ? Icons.event_note : Icons.event_note_outlined,
                      label: 'My Events',
                      active: _tabIndex == 3,
                      onTap: () => setState(() => _tabIndex = 3),
                    ),
                    _NavTab(
                      icon: _tabIndex == 4 ? Icons.person : Icons.person_outline,
                      label: 'Profile',
                      active: _tabIndex == 4,
                      onTap: () => setState(() => _tabIndex = 4),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: GestureDetector(
                  onTap: () => _openBuilder(),
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: MuveaTheme.deepBurgundy,
                      shape: BoxShape.circle,
                      border: Border.all(color: MuveaTheme.warmIvory, width: 3.5),
                      boxShadow: [
                        BoxShadow(
                          color: MuveaTheme.deepBurgundy.withValues(alpha: 0.34),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add, color: MuveaTheme.white, size: 28),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? MuveaTheme.deepBurgundy : const Color(0xFF5C4942);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
            if (active)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 22,
                height: 1.6,
                decoration: BoxDecoration(
                  color: MuveaTheme.deepBurgundy,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
