import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../widgets/service_grid_card.dart';
import '../../widgets/under_construction_placeholder.dart';
import '../profile/profile_screen.dart';
import 'map_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _currentIndex = 0;

  Widget _buildBody(dynamic user) {
    switch (_currentIndex) {
      case 0:
        return _buildHomeContent(user);
      case 1:
        return const UnderConstructionPlaceholder(featureName: 'Activity');
      case 2:
        return const UnderConstructionPlaceholder(featureName: 'Wallet');
      case 3:
        return const ProfileScreen();
      default:
        return _buildHomeContent(user);
    }
  }

  Widget _buildHomeContent(dynamic user) {
    return Stack(
      children: [
        // Background Map Preview
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.45,
          child: FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
              initialZoom: AppConstants.defaultZoom,
              interactionOptions: InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.motogo.app',
              ),
              // Gradient overlay to fade into white background
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.backgroundColor.withOpacity(0.1),
                        AppTheme.backgroundColor.withOpacity(0.8),
                        AppTheme.backgroundColor,
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Profile & Greeting
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      backgroundImage: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                          ? NetworkImage(user.photoUrl!)
                          : null,
                      child: user?.photoUrl == null || user!.photoUrl!.isEmpty
                          ? const Icon(Icons.person, color: AppTheme.primaryColor)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good Morning,',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        Text(
                          user?.name?.isNotEmpty == true ? user!.name! : 'Rider',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          )
                        ]
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textPrimary),
                        onPressed: () {},
                      ),
                    )
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapScreen(isCustomer: true)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppTheme.primaryColor),
                        const SizedBox(width: 12),
                        Text(
                          'Where to?',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.schedule_rounded, size: 16, color: AppTheme.textPrimary),
                              const SizedBox(width: 4),
                              Text(
                                'Now',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Services Grid
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                    children: [
                      ServiceGridCard(
                        icon: Icons.two_wheeler_rounded,
                        title: 'Ride',
                        subtitle: 'Fast motorcycle ride',
                        gradientColors: const [Color(0xFF6C63FF), Color(0xFF3F3D56)],
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen(isCustomer: true)));
                        },
                      ),
                      ServiceGridCard(
                        icon: Icons.local_shipping_rounded,
                        title: 'Delivery',
                        subtitle: 'Send packages',
                        gradientColors: const [Color(0xFFFF6B6B), Color(0xFFEE5253)],
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen(isCustomer: true)));
                        },
                      ),
                      ServiceGridCard(
                        icon: Icons.shopping_bag_rounded,
                        title: 'Errands',
                        subtitle: 'We buy for you',
                        gradientColors: const [Color(0xFF00D2FF), Color(0xFF3A7BD5)],
                        onTap: () {},
                      ),
                      ServiceGridCard(
                        icon: Icons.storefront_rounded,
                        title: 'Stores',
                        subtitle: 'Food & Groceries',
                        gradientColors: const [Color(0xFF1DD1A1), Color(0xFF10AC84)],
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().userModel;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          _buildBody(user),
          
          // Bottom Nav
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedBottomNav(
              currentIndex: _currentIndex,
              onTap: (idx) => setState(() => _currentIndex = idx),
              items: const [
                AnimatedNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
                AnimatedNavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: 'Activity'),
                AnimatedNavItem(icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet_rounded, label: 'Wallet'),
                AnimatedNavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Profile'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
