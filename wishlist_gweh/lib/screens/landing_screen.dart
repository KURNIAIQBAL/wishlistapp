import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/neo_brutalism.dart';
import '../widgets/neo_widgets.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  // 🔹 GlobalKey untuk menangani pembukaan Drawer dari Hamburger Menu
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: NeoColors.background,
      drawer: _buildDrawer(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔹 Header / Navigation
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    // Mobile → Hamburger
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(bottom: BorderSide(color: Colors.black, width: 3)),
                        boxShadow: [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'sources/wishlist-logo.webp',
                                height: 36,
                                width: 36,
                                errorBuilder: (_, __, ___) => const Icon(Icons.stars, size: 36),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'WISHLIST GWEH',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                            ],
                          ),
                          // 🔹 HAMBURGER BUTTON
                          IconButton(
                            icon: const Icon(Icons.menu, size: 28, color: Colors.black),
                            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Desktop → Full menu
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(bottom: BorderSide(color: Colors.black, width: 3)),
                        boxShadow: [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'sources/wishlist-logo.webp',
                                height: 40,
                                width: 40,
                                errorBuilder: (_, __, ___) => const Icon(Icons.stars, size: 40),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'WISHLIST GWEH',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                              ),
                            ],
                          ),
                          Row(
                            children: const [
                              _NavItem(title: 'Tentang'),
                              SizedBox(width: 20),
                              _NavItem(title: 'Fitur'),
                              SizedBox(width: 20),
                              _NavItem(title: 'Proyek'),
                              SizedBox(width: 20),
                              _NavItem(title: 'Review'),
                            ],
                          ),
                          NeoButton(
                            text: 'Get Started',
                            color: NeoColors.secondary,
                            textColor: Colors.white,
                            icon: Icons.arrow_forward,
                            onPressed: () => Navigator.pushNamed(context, '/login'),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),

              const SizedBox(height: 40),

              // 🔹 Hero Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: const [
                    _AnimatedHeroTitle(),
                    SizedBox(height: 16),
                    Text(
                      'Gabungkan teknologi dan kreativitas untuk wujudkan impian finansialmu.',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🔹 Stats Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: const [
                    _StatBox(title: '200+', subtitle: 'Pengguna aktif'),
                    _StatBox(title: '10+', subtitle: 'Fitur'),
                    _StatBox(title: '800+', subtitle: 'Wishlist'),
                    _StatBox(title: '150+', subtitle: 'Target Tercapai'),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🔹 Feature Cards Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildFeatureCard(
                      icon: Icons.star_border,
                      title: 'Kelola Impian',
                      description: 'Buat dan kelola daftar impian kamu dengan mudah',
                    ),
                    const SizedBox(height: 16),
                    _buildFeatureCard(
                      icon: Icons.image_outlined,
                      title: 'Tambah Media',
                      description: 'Unggah foto dan suara untuk setiap impian',
                    ),
                    const SizedBox(height: 16),
                    _buildFeatureCard(
                      icon: Icons.flag_outlined,
                      title: 'Pantau Progress',
                      description: 'Lacak progress hingga wujud impianmu',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

      

              const SizedBox(height: 40),

              // 🔹 Contact Form Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Contact Us', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 16),
                    TextField(decoration: _inputDecoration('Nama')),
                    const SizedBox(height: 12),
                    TextField(decoration: _inputDecoration('Email')),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: _inputDecoration('Pesan'),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 20),
                    NeoButton(
                      text: 'Kirim Pesan',
                      color: NeoColors.secondary,
                      textColor: Colors.white,
                      icon: Icons.send,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🔹 Footer / Copyright Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.black, width: 3)),
                  boxShadow: [BoxShadow(color: Colors.black, offset: Offset(0, -2))],
                ),
                child: const Center(
                  child: Text(
                    '© Muhammad Karunia Iqbal',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Drawer Neobrutalism
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        color: NeoColors.background,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Colors.black, width: 3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('WISHLIST GWEH', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                  SizedBox(height: 4),
                  Text('Menu Navigasi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.black),
              title: const Text('Tentang', style: TextStyle(fontWeight: FontWeight.w800)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline, color: Colors.black),
              title: const Text('Fitur', style: TextStyle(fontWeight: FontWeight.w800)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.work_outline, color: Colors.black),
              title: const Text('Proyek', style: TextStyle(fontWeight: FontWeight.w800)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.rate_review_outlined, color: Colors.black),
              title: const Text('Review', style: TextStyle(fontWeight: FontWeight.w800)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Feature Card Widget Helper
  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 3))],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: NeoColors.primary,
              border: Border.all(color: Colors.black, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 28, color: Colors.black),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Input Decoration Helper
  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.black, width: 3),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

// 🔹 WIDGET ANIMASI TEKS BERGAYA NEOBRUTALISM
class _AnimatedHeroTitle extends StatefulWidget {
  const _AnimatedHeroTitle();

  @override
  State<_AnimatedHeroTitle> createState() => _AnimatedHeroTitleState();
}

class _AnimatedHeroTitleState extends State<_AnimatedHeroTitle> {
  final List<String> _titles = [
    'Bangun Impianmu! 🚀',
    'Lacak Progress-mu! 📊',
    'Wujudkan Bersama! ✨',
  ];
  int _currentIndex = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _titles.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.4),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey<int>(_currentIndex),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE600), // Kuning Pop Neobrutalism
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
        ),
        child: Text(
          _titles[_currentIndex],
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// 🔹 HELPER WIDGETS
class _NavItem extends StatelessWidget {
  final String title;
  const _NavItem({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String subtitle;

  const _StatBox({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}