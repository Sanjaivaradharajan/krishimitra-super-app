import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../core/services/product_service.dart';
import '../../models/product_model.dart';
import '../marketplace/add_product_screen.dart';

/// The real Home Dashboard: greeting, live weather placeholder card,
/// feature grid, and a live count of the farmer's own listings
/// pulled straight from Firestore.
///
/// [onNavigateToTab] lets feature-grid tiles that map to a bottom-nav
/// tab (Marketplace, Profile) switch tabs instead of pushing a new
/// route, matching how the rest of the shell navigates.
class HomeDashboardScreen extends StatelessWidget {
  final void Function(int tabIndex)? onNavigateToTab;

  const HomeDashboardScreen({super.key, this.onNavigateToTab});

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is coming in the next build.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final user = auth.userModel;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                              Text(
                                user?.name.isNotEmpty == true ? user!.name : 'Farmer',
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.12),
                          child: Text(
                            (user?.name.isNotEmpty == true ? user!.name[0] : 'F').toUpperCase(),
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _SearchBarStub(onTap: () => onNavigateToTab?.call(1)),
                    const SizedBox(height: 18),
                    _WeatherCardStub(onTap: () => _comingSoon(context, 'Weather')),
                    const SizedBox(height: 22),
                    Text(
                      'Services',
                      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildListDelegate([
                  _FeatureTile(
                    icon: Icons.wb_sunny_outlined,
                    label: 'Weather',
                    onTap: () => _comingSoon(context, 'Weather'),
                  ),
                  _FeatureTile(
                    icon: Icons.storefront_outlined,
                    label: 'Marketplace',
                    onTap: () => onNavigateToTab?.call(1),
                  ),
                  _FeatureTile(
                    icon: Icons.camera_alt_outlined,
                    label: 'Crop Scan',
                    onTap: () => _comingSoon(context, 'AI Crop Detection'),
                  ),
                  _FeatureTile(
                    icon: Icons.person_outline,
                    label: 'My Profile',
                    onTap: () => onNavigateToTab?.call(3),
                  ),
                  _FeatureTile(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    onTap: () => _comingSoon(context, 'Notifications'),
                  ),
                  _FeatureTile(
                    icon: theme.isDarkMode ? Icons.dark_mode : Icons.light_mode_outlined,
                    label: 'Dark Mode',
                    onTap: () => theme.toggleTheme(!theme.isDarkMode),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
                child: Text(
                  'Your Listings',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _MyListingsSummary(uid: user?.uid),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _SearchBarStub extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchBarStub({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.lightCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: AppColors.textSecondaryLight),
            const SizedBox(width: 10),
            Text(
              'Search the marketplace',
              style: GoogleFonts.poppins(fontSize: 13.5, color: AppColors.textSecondaryLight),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherCardStub extends StatelessWidget {
  final VoidCallback onTap;
  const _WeatherCardStub({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppColors.sunriseGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 36),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weather module',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'Tap to see what\'s coming next',
                    style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.9), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FeatureTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primaryGreen),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Small live summary card showing how many products this farmer has
/// posted, with a shortcut to post a new one. Pulls straight from
/// Firestore via [ProductService.streamMyProducts].
class _MyListingsSummary extends StatelessWidget {
  final String? uid;
  const _MyListingsSummary({required this.uid});

  @override
  Widget build(BuildContext context) {
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<List<ProductModel>>(
      stream: ProductService().streamMyProducts(uid!),
      builder: (context, snapshot) {
        final count = snapshot.data?.length ?? 0;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.inventory_2_outlined, color: AppColors.accentYellow),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snapshot.connectionState == ConnectionState.waiting
                            ? 'Loading...'
                            : '$count product${count == 1 ? '' : 's'} posted',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Manage your marketplace listings',
                        style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.textSecondaryLight),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddProductScreen()),
                    );
                  },
                  child: const Text('+ Sell'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
