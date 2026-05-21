import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../chat/chat_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text(
                'Activity',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Your recent rides and deliveries',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _ActivityCard(
                    type: 'Ride',
                    icon: Icons.two_wheeler_rounded,
                    from: 'Rue Didouche Mourad, Algiers',
                    to: 'Airport Houari Boumediene',
                    price: '850 DZD',
                    date: 'Today, 09:15 AM',
                    status: 'Completed',
                    statusColor: AppTheme.successColor,
                    gradientColors: const [Color(0xFF6C63FF), Color(0xFF3F3D56)],
                    onChatTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChatScreen(
                            orderId: 'demo_order_1',
                            driverName: 'Youcef B.',
                          ),
                        ),
                      );
                    },
                  ),
                  _ActivityCard(
                    type: 'Delivery',
                    icon: Icons.local_shipping_rounded,
                    from: 'Bab El Oued, Algiers',
                    to: 'Hussein Dey, Algiers',
                    price: '450 DZD',
                    date: 'Yesterday, 02:30 PM',
                    status: 'Completed',
                    statusColor: AppTheme.successColor,
                    gradientColors: const [Color(0xFFFF6B6B), Color(0xFFEE5253)],
                    onChatTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChatScreen(
                            orderId: 'demo_order_2',
                            driverName: 'Karim M.',
                          ),
                        ),
                      );
                    },
                  ),
                  _ActivityCard(
                    type: 'Ride',
                    icon: Icons.two_wheeler_rounded,
                    from: 'Place des Martyrs',
                    to: 'Grande Poste, Algiers',
                    price: '300 DZD',
                    date: 'May 19, 11:00 AM',
                    status: 'Completed',
                    statusColor: AppTheme.successColor,
                    gradientColors: const [Color(0xFF6C63FF), Color(0xFF3F3D56)],
                  ),
                  _ActivityCard(
                    type: 'Delivery',
                    icon: Icons.local_shipping_rounded,
                    from: 'El Biar, Algiers',
                    to: 'Kouba, Algiers',
                    price: '600 DZD',
                    date: 'May 18, 04:45 PM',
                    status: 'Cancelled',
                    statusColor: AppTheme.errorColor,
                    gradientColors: const [Color(0xFFFF6B6B), Color(0xFFEE5253)],
                  ),
                  _ActivityCard(
                    type: 'Ride',
                    icon: Icons.two_wheeler_rounded,
                    from: 'Jardin d\'Essai, Algiers',
                    to: 'Caroubier, Algiers',
                    price: '200 DZD',
                    date: 'May 17, 08:20 AM',
                    status: 'Completed',
                    statusColor: AppTheme.successColor,
                    gradientColors: const [Color(0xFF6C63FF), Color(0xFF3F3D56)],
                  ),
                  const SizedBox(height: 100), // bottom nav padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final String type;
  final IconData icon;
  final String from;
  final String to;
  final String price;
  final String date;
  final String status;
  final Color statusColor;
  final List<Color> gradientColors;
  final VoidCallback? onChatTap;

  const _ActivityCard({
    required this.type,
    required this.icon,
    required this.from,
    required this.to,
    required this.price,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.gradientColors,
    this.onChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: gradientColors),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            date,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Route
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.circle, size: 10, color: AppTheme.successColor),
                        Container(width: 2, height: 24, color: Colors.grey.withOpacity(0.3)),
                        const Icon(Icons.circle, size: 10, color: AppTheme.errorColor),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            from,
                            style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            to,
                            style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  price,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    if (onChatTap != null)
                      GestureDetector(
                        onTap: onChatTap,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppTheme.primaryColor),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.receipt_long_outlined, size: 18, color: AppTheme.primaryColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
