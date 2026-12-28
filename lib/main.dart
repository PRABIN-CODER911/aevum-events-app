import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/sample_data.dart';
import 'models/aevum_models.dart';
import 'screens/custom_package_builder_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/my_events_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/role_dashboards.dart';
import 'theme/aevum_theme.dart';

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
      requirements: 'Curved royal blue velvet stage, white floral entrance, cold fireworks subject to venue permit.',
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

  void _openBuilder() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomPackageBuilderScreen(
          onSubmit: (draft) => setState(() {
            _requests.insert(0, draft);
            _tabIndex = 2;
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_role != UserRole.customer) {
      return RoleDashboardScreen(
        role: _role,
        vendors: kSampleVendors,
        requests: _requests,
        onReturnCustomer: () => setState(() => _role = UserRole.customer),
      );
    }

    final screens = [
      HomeScreen(
        vendors: kSampleVendors,
        offers: kSampleOffers,
        favorites: _favorites,
        onToggleFavorite: _toggleFavorite,
        onOpenBuilder: _openBuilder,
        onOpenExplore: () => setState(() {
          _exploreCategory = 'All';
          _tabIndex = 1;
        }),
        onSelectCategory: (cat) => setState(() {
          _exploreCategory = cat;
          _tabIndex = 1;
        }),
        onTalkToPlanner: () => setState(() => _tabIndex = 4),
      ),
      ExploreScreen(
        vendors: kSampleVendors,
        favorites: _favorites,
        initialCategory: _exploreCategory,
        onToggleFavorite: _toggleFavorite,
      ),
      MyEventsScreen(
        requests: _requests,
        onOpenBuilder: _openBuilder,
      ),
      FavoritesScreen(
        vendors: kSampleVendors,
        favorites: _favorites,
        onToggleFavorite: _toggleFavorite,
      ),
      ProfileScreen(
        currentRole: _role,
        onSwitchRole: (next) => setState(() => _role = next),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('AEVUM'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _openBuilder,
              style: TextButton.styleFrom(
                backgroundColor: AevumTheme.espresso,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Build Package', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
      body: screens[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: 'My Events'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
