import 'package:flutter/material.dart';

import '../marketplace/add_product_screen.dart';
import '../marketplace/marketplace_screen.dart';
import '../profile/profile_screen.dart';
import 'home_dashboard_screen.dart';

/// Root shell shown once a user is authenticated + verified.
/// Holds the bottom navigation bar and swaps between the Home,
/// Marketplace, and Profile tabs. "Sell" is a quick-action button
/// that pushes the Add Product flow directly rather than being a
/// persistent tab, since it's a one-off action, not a browsable view.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeDashboardScreen(onNavigateToTab: _goToTab),
      const MarketplaceScreen(),
      const _SellTabPlaceholder(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            // "Sell" isn't a real tab — jump straight into Add Product
            // and keep the bottom nav's visual selection on whichever
            // tab was already active underneath it.
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddProductScreen()),
            );
            return;
          }
          _goToTab(index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), activeIcon: Icon(Icons.storefront), label: 'Market'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Sell'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

/// Never actually shown — tapping the "Sell" tab pushes AddProductScreen
/// as a route instead of switching to this. It exists only so the
/// IndexedStack has a widget at index 2.
class _SellTabPlaceholder extends StatelessWidget {
  const _SellTabPlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
