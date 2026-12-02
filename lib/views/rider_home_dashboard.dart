import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../data/bike_catalog.dart';
import '../models/daily_log.dart';
import '../models/union_announcement.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/status_pill.dart';
import 'bike_catalog_screen.dart';
import 'bike_detail_screen.dart';
import 'disputes_screen.dart';
import 'payment_gateway_screen.dart';
import 'payment_receipt_screen.dart';
import 'rider_ledger_screen.dart';
import 'rider_profile_screen.dart';

/// Rider Home Dashboard: clean rider & motorcycle card with real photo,
/// compliance summary, quick-pay actions, Motorcycle Types gallery, and recent payments.
class RiderHomeDashboard extends StatelessWidget {
  const RiderHomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthController>();
    final union = context.watch<UnionController>();

    final currentRider = auth.currentRider ?? (union.riders.isNotEmpty ? union.riders.first : null);
    final currentBike = auth.currentBike ??
        (currentRider != null && union.bikes.isNotEmpty
            ? union.bikes.firstWhere(
                (b) => b.riderId == currentRider.id,
                orElse: () => union.bikes.first,
              )
            : (union.bikes.isNotEmpty ? union.bikes.first : null));

    final bikeLogs = currentBike != null
        ? union.dailyLogs.where((l) => l.bikeId == currentBike.id).toList()
        : <DailyLog>[];

    final announcements = union.announcements;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Assigned Motorcycle & Compliance Card with Real Photo
          _buildBikeOverviewCard(
            context: context,
            rider: currentRider,
            bike: currentBike,
            isDark: isDark,
          ),

          const SizedBox(height: 22),

          // 2. Direct Union Payments
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Direct Union Payments',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentGatewayScreen(
                        preselectedRiderId: currentRider?.id,
                        preselectedBikeId: currentBike?.id,
                      ),
                    ),
                  );
                },
                icon: const AppSvg(
                  AppSvgIcon.arrowRight,
                  size: 15,
                  color: AppTheme.primaryGreen,
                ),
                label: const Text('Pay Now'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildQuickPayGrid(context, currentRider, currentBike, isDark),

          const SizedBox(height: 24),

          // 3. Motorcycle Types & Fleet Gallery (Real Bike Images & Types)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Motorcycle Types',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BikeCatalogScreen()),
                  );
                },
                child: const Text('View All (84)'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildBikeTypesSection(context, isDark),

          const SizedBox(height: 24),

          // 4. Union Notice (Single clean card)
          if (announcements.isNotEmpty) ...[
            _buildAnnouncementCard(announcements.first, isDark),
            const SizedBox(height: 22),
          ],

          // 5. Recent Payments & Receipts
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Payments',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RiderLedgerScreen(
                        rider: currentRider,
                        bike: currentBike,
                      ),
                    ),
                  );
                },
                child: const Text('Full Ledger'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (bikeLogs.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
                ),
              ),
              child: const Center(
                child: Text(
                  'No payments recorded for this motorcycle yet.',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bikeLogs.length > 3 ? 3 : bikeLogs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) => _buildLogTile(context, bikeLogs[idx], isDark),
            ),

          const SizedBox(height: 20),

          // 6. Appeal / Support Banner
          _buildSupportBanner(context, isDark, currentRider, currentBike),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildBikeOverviewCard({
    required BuildContext context,
    required dynamic rider,
    required dynamic bike,
    required bool isDark,
  }) {
    final status = bike?.inspectionStatus ?? 'PENDING';
    final totalDues = bike?.totalDuesPaid ?? 0.0;
    final String? bikeImg = bike?.resolvedImageUrl;

    return Card(
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Real bike photograph header
          Stack(
            children: [
              AppPhoto(
                imageSource: bikeImg ?? BikeCatalog.heroRiderStreet,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.1),
                        Colors.black.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: StatusPill(status: status),
              ),
              Positioned(
                bottom: 12,
                left: 14,
                right: 14,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bike != null ? '${bike.plateNumber} • ${bike.model}' : 'Okada Fleet',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${bike?.bikeType ?? "Standard Commuter"} • ${rider?.zoneName ?? "Lumley Junction"}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Dues Paid',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AppTheme.formatLeones(totalDues),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RiderProfileScreen(rider: rider),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Profile', style: TextStyle(fontSize: 12.5)),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (bike != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BikeDetailScreen(bike: bike),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(64, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Bike Specs', style: TextStyle(fontSize: 12.5)),
                        ),
                      ],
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

  Widget _buildQuickPayGrid(
      BuildContext context, dynamic rider, dynamic bike, bool isDark) {
    final shortcuts = [
      {
        'title': 'Daily Levy',
        'amount': 25000.0,
        'amountStr': 'Le 25,000',
        'code': 'DAILY_LEVY',
        'icon': AppSvgIcon.calendar,
        'color': AppTheme.primaryGreen,
      },
      {
        'title': 'Safety Fine',
        'amount': 15000.0,
        'amountStr': 'Le 15,000',
        'code': 'SAFETY_FINE',
        'icon': AppSvgIcon.gavel,
        'color': AppTheme.statusPending,
      },
      {
        'title': 'Annual Permit',
        'amount': 100000.0,
        'amountStr': 'Le 100,000',
        'code': 'ANNUAL_PERMIT',
        'icon': AppSvgIcon.badge,
        'color': AppTheme.accentBlue,
      },
      {
        'title': 'Custom Amount',
        'amount': 0.0,
        'amountStr': 'Enter Le',
        'code': 'CUSTOM_PAYMENT',
        'icon': AppSvgIcon.creditCard,
        'color': AppTheme.accentCyan,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: shortcuts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, idx) {
        final item = shortcuts[idx];
        final color = item['color'] as Color;
        return Card(
          color: isDark ? const Color(0xFF161E2E) : Colors.white,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentGatewayScreen(
                    preselectedRiderId: rider?.id,
                    preselectedBikeId: bike?.id,
                    preselectedFeeCode: item['code'] as String,
                    preselectedAmount: (item['amount'] as double) > 0
                        ? item['amount'] as double
                        : null,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(13.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: AppSvg(item['icon'] as AppSvgIcon, size: 17, color: color),
                      ),
                      AppSvg(
                        AppSvgIcon.chevronRight,
                        size: 16,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        item['amountStr'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBikeTypesSection(BuildContext context, bool isDark) {
    return SizedBox(
      height: 205,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: BikeCatalog.activeBikeTypes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, idx) {
          final spec = BikeCatalog.activeBikeTypes[idx];
          return SizedBox(
            width: 185,
            child: Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => showBikeTypeDetailSheet(context, spec),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        AppPhoto(
                          imageSource: spec.imageUrl,
                          height: 112,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          bottom: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              spec.typeName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spec.model,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            spec.engineSpec,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            spec.seatCapacity,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnnouncementCard(UnionAnnouncement announcement, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppSvg(AppSvgIcon.megaphone, color: AppTheme.accentBlue, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  announcement.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  announcement.priority,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppTheme.accentBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            announcement.message,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogTile(BuildContext context, DailyLog log, bool isDark) {
    return Card(
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const AppSvg(AppSvgIcon.receipt, color: AppTheme.primaryGreen, size: 18),
        ),
        title: Text(
          log.feeTypeName ?? 'Union Levy',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        subtitle: Text(
          '${log.logCode} • ${AppTheme.formatDate(log.paidAt)}',
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppTheme.formatLeones(log.amount),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Receipt',
              style: TextStyle(fontSize: 10.5, color: AppTheme.accentBlue),
            ),
          ],
        ),
        onTap: () {
          final union = context.read<UnionController>();
          final receipt = union.receipts.firstWhere(
            (r) => r.dailyLogId == log.id,
            orElse: () => union.receipts.first,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PaymentReceiptScreen(receipt: receipt, dailyLog: log),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSupportBanner(
      BuildContext context, bool isDark, dynamic rider, dynamic bike) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.goldenAmber.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const AppSvg(AppSvgIcon.info, color: AppTheme.goldenAmber, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fine or Inspection Appeal?',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Submit an appeal to your station committee.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DisputesScreen(
                    defaultRiderId: rider?.id,
                    defaultBikeId: bike?.id,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.goldenAmber,
              foregroundColor: Colors.white,
              minimumSize: const Size(64, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Appeal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
