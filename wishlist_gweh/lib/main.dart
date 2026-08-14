import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase, User, AuthState;
import 'screens/home_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/neo_brutalism.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const fallbackSupabaseUrl = 'https://nswfmjkpagoblstvunwc.supabase.co';
  const fallbackSupabaseKey = 'sb_publishable_kGXt9SH63nEvOtmm4jTVCA_YW3MJzLv';

  String supabaseUrl = const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: fallbackSupabaseUrl,
  );
  String supabasePublishableKey = const String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: fallbackSupabaseKey,
  );

  if (!kIsWeb) {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Ignore missing .env in non-web runs; allow --dart-define values to be used.
    }

    supabaseUrl = dotenv.env['SUPABASE_URL'] ?? supabaseUrl;
    supabasePublishableKey =
        dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
            dotenv.env['SUPABASE_ANON_KEY'] ??
            supabasePublishableKey;
  }

  if (supabaseUrl.isEmpty || supabaseUrl.contains('your-project')) {
    supabaseUrl = fallbackSupabaseUrl;
  }

  if (supabasePublishableKey.isEmpty ||
      supabasePublishableKey.contains('your-anon-key') ||
      supabasePublishableKey.contains('your-publishable-key')) {
    supabasePublishableKey = fallbackSupabaseKey;
  }

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wishlist App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: NeoColors.primary),
        useMaterial3: true,
      ),
      home: StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          // While loading auth state, show landing screen as default
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LandingScreen();
          }

          // If user is logged in, show main app
          if (snapshot.hasData && snapshot.data!.session != null) {
            return const MainNavigation();
          }

          // Otherwise show landing screen
          return const LandingScreen();
        },
      ),
      routes: {
        '/landing': (context) => const LandingScreen(),
        '/login': (context) => const LoginScreen(),
        '/main': (context) => const MainNavigation(),
      },
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  User? _currentUser;
  bool _isLoading = true;
  late StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _currentUser = Supabase.instance.client.auth.currentUser;
    
    // Listen for auth changes
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (mounted) {
        setState(() {
          _currentUser = data.session?.user;
        });
      }
    });
    
    _isLoading = false;
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: NeoColors.background,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // If user is logged in, go to main app
    if (_currentUser != null) {
      return const MainNavigation();
    }

    // Otherwise show landing page
    return const LandingScreen();
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  User? _currentUser;
  late StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _currentUser = Supabase.instance.client.auth.currentUser;
    
    // Listen for auth changes
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      setState(() {
        _currentUser = data.session?.user;
        // Reset to home tab when auth state changes
        _currentIndex = 0;
      });
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Build pages dynamically based on current auth state
    final List<Widget> pages = [
      const HomeScreen(),
      _currentUser != null ? const ProfileScreen() : const LoginScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.black, width: 3),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.black54,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile / Login',
            ),
          ],
        ),
      ),
    );
  }
}
