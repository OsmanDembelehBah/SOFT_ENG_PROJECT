import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../models/bike.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/status_pill.dart';
import 'disputes_screen.dart';
import 'payment_gateway_screen.dart';
import 'safety_inspection_screen.dart';

/// Motorcycle Fleet & Bike Detail Screen with real bike photography, specs, and safety checklist.
class BikeDetailScreen extends StatelessWidget {
  final Bike bike;

  const BikeDetailScreen({super.key, required this.bike});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormatter = NumberFormat.currency(symbol: 'Le ', decimalDigits: 2);
    final union = context.watch<UnionController>();
    final auth = context.watch<AuthController>();

    final currentBike = union.bikes.firstWhere(
      (b) => b.id == bike.id,
      orElse: () => bike,
    );

    final inspections = union.inspections.where((i) => i.bikeId == currentBike.id).toList();
    final latestInspection = inspections.isNotEmpty ? inspections.first : null;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(currentBike.plateNumber),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const AppSvg(AppSvgIcon.gavel, size: 20),
            tooltip: 'File Dispute',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DisputesScreen(
                    defaultRiderId: currentBike.riderId,
                    defaultBikeId: currentBike.id,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Bike Photo + Plate Card
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      AppPhoto(
                        imageSource: currentBike.resolvedImageUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AppSvg(
                                AppSvgIcon.motorcycle,
                                color: Colors.white,
                                size: 15,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                currentBike.plateNumber,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: StatusPill(status: currentBike.inspectionStatus, isLarge: true),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentBike.model,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currentBike.bikeType} • ${currentBike.manufactureYear} • ${currentBike.color}',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Financial Summary Card
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cumulative Union Dues Paid',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const AppSvg(
                          AppSvgIcon.checkCircle,
                          color: AppTheme.primaryGreen,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      currencyFormatter.format(currentBike.totalDuesPaid),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentGatewayScreen(
                                preselectedBikeId: currentBike.id,
                                preselectedRiderId: currentBike.riderId,
                                preselectedFeeCode: 'DAILY_LEVY',
                                preselectedAmount: 25000.0,
                              ),
                            ),
                          );
                        },
                        icon: const AppSvg(AppSvgIcon.wallet, size: 17, color: Colors.white),
                        label: const Text('Pay Daily Levy'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Technical Specifications
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Motorcycle Specifications',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    _specRow('Bike Type', currentBike.bikeType, isDark),
                    _divider(isDark),
                    _specRow('Make', currentBike.make, isDark),
                    _divider(isDark),
                    _specRow('Model', currentBike.model, isDark),
                    _divider(isDark),
                    _specRow(
                      'Chassis Number',
                      currentBike.chassisNumber ?? 'CH-${currentBike.plateNumber}',
                      isDark,
                    ),
                    _divider(isDark),
                    _specRow('Body Colour', currentBike.color, isDark),
                    _divider(isDark),
                    _specRow('Model Year', currentBike.manufactureYear.toString(), isDark),
                    _divider(isDark),
                    _specRow('Assigned Terminal', currentBike.zoneName ?? 'Central Zone', isDark),
                    _divider(isDark),
                    _specRow('Registered Rider', currentBike.riderName ?? 'Station Member', isDark),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 4-Point Road Safety Checklist
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '4-Point Safety Checklist',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        if (auth.isAdmin || auth.isInspector)
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SafetyInspectionScreen(preselectedBikeId: currentBike.id),
                                ),
                              );
                            },
                            icon: const AppSvg(
                              AppSvgIcon.shieldCheck,
                              size: 16,
                              color: AppTheme.accentBlue,
                            ),
                            label: const Text('Inspect'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _checklistRow(
                      icon: AppSvgIcon.gauge,
                      title: 'Dual Braking System',
                      subtitle: 'Front disc & rear drum response',
                      isOk: latestInspection?.brakesOk ?? currentBike.isPassed,
                    ),
                    _divider(isDark),
                    _checklistRow(
                      icon: AppSvgIcon.lightbulb,
                      title: 'Headlight & Signals',
                      subtitle: 'Headbeam, brake light, indicators',
                      isOk: latestInspection?.lightsOk ?? currentBike.isPassed,
                    ),
                    _divider(isDark),
                    _checklistRow(
                      icon: AppSvgIcon.tire,
                      title: 'Tyre Tread & Pressure',
                      subtitle: 'Minimum 2.0mm tread depth',
                      isOk: latestInspection?.tiresOk ?? currentBike.isPassed,
                    ),
                    _divider(isDark),
                    _checklistRow(
                      icon: AppSvgIcon.helmet,
                      title: 'Dual Certified Helmets',
                      subtitle: 'Rider & passenger helmets',
                      isOk: latestInspection?.helmetGearOk ?? currentBike.isPassed,
                    ),
                  ],
                ),
              ),
            ),

            if (inspections.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Inspections',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      ...inspections.take(3).map((insp) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: (insp.isPassed
                                          ? AppTheme.primaryGreen
                                          : AppTheme.statusFlagged)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: AppSvg(
                                  insp.isPassed
                                      ? AppSvgIcon.checkCircle
                                      : AppSvgIcon.alertTriangle,
                                  color: insp.isPassed
                                      ? AppTheme.primaryGreen
                                      : AppTheme.statusFlagged,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      insp.inspectionCode,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                    Text(
                                      '${insp.inspectorName ?? "Safety Marshal"} • ${DateFormat("dd MMM yyyy").format(insp.inspectedAt)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusPill(status: insp.status),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DisputesScreen(
                            defaultRiderId: currentBike.riderId,
                            defaultBikeId: currentBike.id,
                          ),
                        ),
                      );
                    },
                    icon: const AppSvg(AppSvgIcon.gavel, size: 16),
                    label: const Text('File Dispute'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SafetyInspectionScreen(preselectedBikeId: currentBike.id),
                        ),
                      );
                    },
                    icon: const AppSvg(AppSvgIcon.shieldCheck, size: 16, color: Colors.white),
                    label: const Text('Safety Check'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _specRow(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _checklistRow({
    required AppSvgIcon icon,
    required String title,
    required String subtitle,
    required bool isOk,
  }) {
    return Row(
      children: [
        AppSvg(icon, size: 19, color: isOk ? AppTheme.primaryGreen : AppTheme.statusFlagged),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            ],
          ),
        ),
        AppSvg(
          isOk ? AppSvgIcon.checkCircle : AppSvgIcon.xCircle,
          color: isOk ? AppTheme.primaryGreen : AppTheme.statusFlagged,
          size: 18,
        ),
      ],
    );
  }

  Widget _divider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Divider(
        height: 1,
        color: isDark ? const Color(0xFF273244) : const Color(0xFFF1F5F9),
      ),
    );
  }
}
