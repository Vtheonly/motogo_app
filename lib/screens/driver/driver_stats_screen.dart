import 'package:flutter/material.dart';

class DriverStatsScreen extends StatefulWidget {
  const DriverStatsScreen({super.key});

  @override
  State<DriverStatsScreen> createState() => _DriverStatsScreenState();
}

class _DriverStatsScreenState extends State<DriverStatsScreen> {
  int _selectedDayIndex = 2; // Default to Wednesday

  final List<Map<String, dynamic>> _weeklyData = [
    {'day': 'Mon', 'earnings': 2200.0, 'trips': 6, 'hours': 4.2},
    {'day': 'Tue', 'earnings': 3400.0, 'trips': 9, 'hours': 5.0},
    {'day': 'Wed', 'earnings': 4200.0, 'trips': 12, 'hours': 6.5},
    {'day': 'Thu', 'earnings': 2900.0, 'trips': 8, 'hours': 4.8},
    {'day': 'Fri', 'earnings': 1500.0, 'trips': 4, 'hours': 2.5},
    {'day': 'Sat', 'earnings': 0.0, 'trips': 0, 'hours': 0.0},
    {'day': 'Sun', 'earnings': 4200.0, 'trips': 15, 'hours': 8.0},
  ];

  @override
  Widget build(BuildContext context) {
    final selectedData = _weeklyData[_selectedDayIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Weekly Performance', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatBadge('Total Earnings', '18,400 DZD', Icons.monetization_on_outlined),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatBadge('Completed', '54 Trips', Icons.motorcycle_outlined),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Earnings Overview (Tap to Inspect)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            
            // Touch-sensitive Interactive Bar Chart
            Container(
              height: 180,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(_weeklyData.length, (index) {
                  final item = _weeklyData[index];
                  final double val = item['earnings'] as double;
                  final maxVal = 5000.0;
                  final double pct = val / maxVal;
                  final isSelected = index == _selectedDayIndex;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDayIndex = index;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 24,
                          height: pct == 0 ? 8 : (pct * 120),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF6F6BFF) : const Color(0xFF6F6BFF).withOpacity(0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['day'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.black : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
            
            // Dynamic Inspector Tooltip Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Details: ${selectedData['day']}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF6F6BFF)),
                      ),
                      const Icon(Icons.touch_app, size: 16, color: Colors.grey),
                    ],
                  ),
                  const Divider(height: 20),
                  _buildInspectorRow('Day Revenue', '${selectedData['earnings']} DZD'),
                  const SizedBox(height: 8),
                  _buildInspectorRow('Completed Trips', '${selectedData['trips']} rides'),
                  const SizedBox(height: 8),
                  _buildInspectorRow('Log Hours', '${selectedData['hours']} hours'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectorRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _buildStatBadge(String title, String val, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF6F6BFF).withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF6F6BFF)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 4),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}