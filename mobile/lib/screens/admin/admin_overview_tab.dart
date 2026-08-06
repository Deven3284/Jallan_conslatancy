import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../services/auth_service.dart';
import '../../services/customers_service.dart';
import '../../models/customer.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_loader.dart';
import '../../widgets/premium_card.dart';
import 'customer_detail_screen.dart';
import '../../utils/page_transitions.dart';

class AdminOverviewTab extends StatefulWidget {
  final VoidCallback onNavigateToCustomers;

  const AdminOverviewTab({super.key, required this.onNavigateToCustomers});

  @override
  State<AdminOverviewTab> createState() => _AdminOverviewTabState();
}

class _AdminOverviewTabState extends State<AdminOverviewTab> {
  final _customersService = CustomersService();
  late Future<List<Customer>> _customersFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final token = context.read<AuthService>().accessToken!;
    setState(() {
      _customersFuture = _customersService.fetchCustomers(token: token);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Customer>>(
      future: _customersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: ShimmerLoader(itemCount: 4, itemHeight: 120),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded,
                    size: 48, color: AppColors.textMuted),
                const SizedBox(height: 16),
                Text('Failed to load dashboard',
                    style: GoogleFonts.poppins(
                        fontSize: 15, color: AppColors.textSecondary)),
                TextButton(
                  onPressed: _loadData,
                  child: const Text('Retry'),
                )
              ],
            ),
          );
        }

        final customers = snapshot.data ?? [];
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => _loadData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMetricsGrid(customers),
                const SizedBox(height: 16),
                _buildStatusOverview(customers),
                const SizedBox(height: 16),
                _buildUpcomingDeadlines(customers),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricsGrid(List<Customer> customers) {
    int loanProcessing = 0;
    int docsPending = 0;
    int sanctioned = 0;

    for (var c in customers) {
      final status = c.currentStatus.name.toLowerCase();
      if (status.contains('processing')) loanProcessing++;
      if (status.contains('pending')) docsPending++;
      if (status.contains('sanction')) sanctioned++;
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildMetricCard('Total Customers', customers.length, Colors.black87, Icons.people_outline_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricCard('Under Processing', loanProcessing, Colors.blue, Icons.hourglass_empty_rounded)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildMetricCard('Documents Pending', docsPending, Colors.orange, Icons.folder_open_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricCard('Sanction Approved', sanctioned, Colors.green, Icons.check_circle_outline_rounded)),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, int count, Color valueColor, IconData icon) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: valueColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: valueColor, size: 20),
              ),
              Text(
                count.toString(),
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                height: 1.2),
            maxLines: 2,
            overflow: TextOverflow.visible,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusOverview(List<Customer> customers) {
    final Map<String, int> counts = {};
    for (var c in customers) {
      final s = c.currentStatus.name;
      counts[s] = (counts[s] ?? 0) + 1;
    }

    final Map<String, Color> statusColors = {
      'Loan Processing': Colors.green, // from image, processing is green/yellow/red? Image: Under Processing=green, Docs Pending=red? Wait, in image, docs pending=68 (red), Under processing=32 (green). So green for processing.
      'Under Processing': Colors.green,
      'Documents Pending': Colors.red,
      'Sanctioned': Colors.green,
      'Sanction Approved': Colors.green,
      'Disbursed': Colors.blue,
    };

    final validCounts = counts.entries.where((e) => e.value > 0).toList();
    validCounts.sort((a, b) => b.value.compareTo(a.value));

    // Custom colors for Donut chart from Screenshot 1:
    // Green, Red, Yellow, Blue
    final chartColors = [
      Colors.green,
      Colors.red,
      Colors.amber,
      Colors.blue,
    ];
    for (int i = 0; i < validCounts.length; i++) {
       statusColors[validCounts[i].key] = chartColors[i % chartColors.length];
    }

    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Overview',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          if (validCounts.isEmpty)
            const SizedBox(
                height: 150,
                child: Center(child: Text('No status data available')))
          else
            Row(
              children: [
                SizedBox(
                  width: 130,
                  height: 130,
                  child: CustomPaint(
                    painter: _PieChartPainter(
                      data: counts,
                      colors: statusColors,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: validCounts.map((entry) {
                      final c = statusColors[entry.key] ?? Colors.grey;
                      final percent =
                          (entry.value / customers.length * 100).toStringAsFixed(1);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.rectangle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${entry.value} ($percent%)',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildUpcomingDeadlines(List<Customer> customers) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final upcoming = customers.where((c) {
      if (c.customerDeadline == null) return false;
      final diff = c.customerDeadline!.difference(today).inDays;
      return diff >= 0 && diff <= 10;
    }).toList();

    upcoming.sort((a, b) => a.customerDeadline!.compareTo(b.customerDeadline!));
    final topUpcoming = upcoming.take(3).toList();

    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upcoming Deadlines',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          if (topUpcoming.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text('No upcoming deadlines in the next 10 days.',
                    style: GoogleFonts.poppins(
                        color: AppColors.textMuted, fontSize: 13)),
              ),
            )
          else
            ...topUpcoming.map((c) {
              final daysLeft = c.customerDeadline!.difference(today).inDays;
              final daysStr = daysLeft == 0
                  ? 'Today'
                  : (daysLeft == 1 ? '1 Day Left' : '$daysLeft Days Left');
              final isCritical = daysLeft <= 3;
              final df = DateFormat('dd MMM yyyy');

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      fadeSlideRoute(CustomerDetailScreen(customerId: c.id)),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.firmName?.isNotEmpty == true
                                    ? c.firmName!
                                    : c.fullName,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Customer Deadline: ${df.format(c.customerDeadline!)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          daysStr,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isCritical ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onNavigateToCustomers,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'View All Deadlines',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final Map<String, int> data;
  final Map<String, Color> colors;

  _PieChartPainter({required this.data, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final double total = data.values.fold(0, (sum, val) => sum + val);
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    final strokeWidth = radius * 0.45; // Donut thickness

    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    double startAngle = -pi / 2; // Start from top

    for (var entry in data.entries) {
      if (entry.value == 0) continue;

      final sweepAngle = (entry.value / total) * 2 * pi;
      final paint = Paint()
        ..color = colors[entry.key] ?? Colors.grey
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return true; // Simple approach, always repaint on rebuild
  }
}
