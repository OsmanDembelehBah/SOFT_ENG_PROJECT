import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../models/rider.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/status_pill.dart';
import 'bike_detail_screen.dart';
import 'disputes_screen.dart';
import 'rider_ledger_screen.dart';

/// Rider Compliance & Licence Profile Screen with real rider photo / placeholder.
class RiderProfileScreen extends StatelessWidget {
  final Rider? rider;

  const RiderProfileScreen({super.key, this.rider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();
    final auth = context.watch<AuthController>();

    final targetRider = rider ??
        auth.currentRider ??
        (union.riders.isNotEmpty ? union.riders.first : null);
    final linkedBike = targetRider != null && union.bikes.isNotEmpty
        ? union.bikes.firstWhere(
            (b) => b.riderId == targetRider.id,
            orElse: () => union.bikes.first,
          )
        : null;

    if (targetRider == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rider Profile')),
        body: const Center(child: Text('No rider profile found.')),
      );
    }

    final avatarUrl = (auth.currentRider?.id == targetRider.id)
        ? (auth.currentProfile?.avatarUrl ?? targetRider.avatarUrl)
        : targetRider.avatarUrl;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Rider Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const AppSvg(AppSvgIcon.gavel, size: 20),
            tooltip: 'File Appeal',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DisputesScreen(
                    defaultRiderId: targetRider.id,
                    defaultBikeId: linkedBike?.id,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Top Header Card with Real Rider Photo
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      UserAvatar(
                        imageUrl: avatarUrl,
                        radius: 34,
                        borderColor: AppTheme.primaryGreen,
                        borderWidth: 2,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              targetRider.fullName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${targetRider.riderCode} • ${targetRider.phoneNumber}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                targetRider.zoneName ?? 'Freetown Terminal',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildHeaderStat('Status', targetRider.status, AppTheme.primaryGreen),
                      _buildHeaderStat(
                        'Dues Paid',
                        AppTheme.formatLeones(targetRider.totalDuesPaid ?? 0.0),
                        isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      _buildHeaderStat(
                        'Inspection',
                        targetRider.inspectionStatus ?? 'PENDING',
                        AppTheme.goldenAmber,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Licence & Identity Verification Card
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        AppSvg(AppSvgIcon.badge, color: AppTheme.accentBlue, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Licence & Identity',
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    _buildInfoRow('Driver\'s Licence #', targetRider.licenseNumber,
                        isHighlight: true),
                    _buildInfoRow('Rider Union ID', targetRider.riderCode),
                    _buildInfoRow(
                        'Registered', AppTheme.formatDateOnly(targetRider.registeredAt)),
                    _buildInfoRow('Station Terminal', targetRider.zoneName ?? 'Lumley Junction'),
                    _buildInfoRow('City', 'Freetown, Sierra Leone'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Emergency Contact Card
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        AppSvg(AppSvgIcon.phone, color: AppTheme.statusPending, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Emergency Contact',
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    _buildInfoRow(
                      'Contact Name',
                      targetRider.emergencyContactName ?? 'Not provided',
                    ),
                    _buildInfoRow(
                      'Contact Phone',
                      targetRider.emergencyContactPhone ?? 'Not provided',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Linked Motorcycle Card with Real Bike Photo
            if (linkedBike != null)
              Card(
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppPhoto(
                      imageSource: linkedBike.resolvedImageUrl,
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  AppSvg(
                                    AppSvgIcon.motorcycle,
                                    color: AppTheme.primaryGreen,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Assigned Motorcycle',
                                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                              StatusPill(status: linkedBike.inspectionStatus),
                            ],
                          ),
                          const Divider(height: 22),
                          _buildInfoRow('Plate Number', linkedBike.plateNumber, isHighlight: true),
                          _buildInfoRow('Bike Type', linkedBike.bikeType),
                          _buildInfoRow('Make & Model', '${linkedBike.make} ${linkedBike.model}'),
                          _buildInfoRow(
                              'Colour & Year', '${linkedBike.color} • ${linkedBike.manufactureYear}'),
                          _buildInfoRow('Chassis / VIN', linkedBike.chassisNumber ?? 'N/A'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BikeDetailScreen(bike: linkedBike),
                                      ),
                                    );
                                  },
                                  child: const Text('Bike Specs'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => RiderLedgerScreen(
                                          rider: targetRider,
                                          bike: linkedBike,
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Bike Ledger'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w600,
                color: isHighlight ? AppTheme.primaryGreen : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
