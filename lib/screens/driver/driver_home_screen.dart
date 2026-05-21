import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_bottom_nav.dart';
import '../../widgets/under_construction_placeholder.dart';
import '../profile/profile_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  int _currentIndex = 0;
  bool _isOnline = false;

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDriveContent();
      case 1:
        return const UnderConstructionPlaceholder(featureName: 'Requests');
      case 2:
        return const UnderConstructionPlaceholder(featureName: 'Stats');
      case 3:
        return const ProfileScreen();
      default:
        return _buildDriveContent();
    }
  }

  Widget _buildDriveContent() {
    return Stack(
      children: [
        // Driver Map Background
        Positioned.fill(
          child: FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
              initialZoom: AppConstants.defaultZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.motogo.app',
              ),
              // Driver marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: const LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
                    width: 50,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _isOnline ? AppTheme.primaryColor : Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: (_isOnline ? AppTheme.primaryColor : Colors.grey).withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ]
                      ),
                      child: const Icon(Icons.two_wheeler_rounded, color: Colors.white, size: 24),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),

        // Top Header Area (Online Toggle & Earnings)
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Earnings Glass Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                      )
                    ]
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.successColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '2,450 DZD',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Profile Icon
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                      )
                    ]
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.person_outline, color: AppTheme.textPrimary),
                    onPressed: () {
                      setState(() {
                        _currentIndex = 3; // Switch to Account/Profile tab
                      });
                    },
                  ),
                )
              ],
            ),
          ),
        ),

        // Bottom Sheet (Online/Offline Controls)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 100), // Padding for BottomNav
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  _isOnline ? "You're Online" : "You're Offline",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _isOnline ? AppTheme.primaryColor : AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isOnline ? "Searching for rides and deliveries..." : "Go online to start receiving requests",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                
                // Big Toggle Button
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isOnline = !_isOnline;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _isOnline ? Colors.white : AppTheme.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _isOnline ? AppTheme.primaryColor : Colors.transparent,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (_isOnline ? AppTheme.primaryColor : AppTheme.primaryColor).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        )
                      ]
                    ),
                    child: Icon(
                      Icons.power_settings_new_rounded,
                      size: 40,
                      color: _isOnline ? AppTheme.primaryColor : Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _isOnline ? "TAP TO GO OFFLINE" : "TAP TO GO ONLINE",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Stack(
        children: [
          _buildBody(),

          // Bottom Nav
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedBottomNav(
              currentIndex: _currentIndex,
              onTap: (idx) => setState(() => _currentIndex = idx),
              items: const [
                AnimatedNavItem(icon: Icons.drive_eta_outlined, activeIcon: Icons.drive_eta_rounded, label: 'Drive'),
                AnimatedNavItem(icon: Icons.list_alt_outlined, activeIcon: Icons.list_alt_rounded, label: 'Requests'),
                AnimatedNavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Stats'),
                AnimatedNavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Account'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
