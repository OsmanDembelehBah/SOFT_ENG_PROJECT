import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/union_controller.dart';
import '../data/bike_catalog.dart';
import '../models/station_zone.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/stat_card.dart';
import 'bike_detail_screen.dart';

/// Stations & Terminals Screen for Freetown's 6 commercial motorcycle zones.
class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});

  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormatter = NumberFormat.currency(symbol: 'Le ', decimalDigits: 0);
    final union = context.watch<UnionController>();

    final stations = union.stations;
    final allBikes = union.bikes;
    final allRiders = union.riders;

    final filteredStations = stations.where((s) {
      return _searchQuery.isEmpty ||
          s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.zoneCode.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.coordinatorName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final totalRevenue = allBikes.fold(0.0, (sum, b) => sum + b.totalDuesPaid);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Station Terminals'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Terminals',
                      value: stations.length.toString(),
                      subtitle: 'Freetown Urban',
                      icon: AppSvgIcon.mapPin,
                      iconColor: AppTheme.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      title: 'Total Fleet',
                      value: allBikes.length.toString(),
                      subtitle: '${allRiders.length} Riders',
                      icon: AppSvgIcon.motorcycle,
                      iconColor: AppTheme.goldenAmber,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: StatCard(
                title: 'Station Dues Collected',
                value: currencyFormatter.format(totalRevenue),
                subtitle: 'All Freetown Zones',
                icon: AppSvgIcon.wallet,
                iconColor: AppTheme.accentBlue,
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search terminal, zone code, or coordinator...',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(13),
                    child: AppSvg(AppSvgIcon.search, size: 18),
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: isDark ? const Color(0xFF161E2E) : Colors.white,
                ),
              ),
            ),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: filteredStations.length,
              itemBuilder: (context, index) {
                final station = filteredStations[index];
                final bikesInStation = allBikes.where((b) => b.zoneId == station.id).toList();
                final revenue = bikesInStation.fold(0.0, (sum, b) => sum + b.totalDuesPaid);
                final compliantCount = bikesInStation.where((b) => b.isInspected).length;
                final complianceRate =
                    bikesInStation.isEmpty ? 0.0 : (compliantCount / bikesInStation.length) * 100;

                return _buildStationCard(
                  context: context,
                  station: station,
                  coordinatorAvatarUrl: BikeCatalog
                      .riderPortraitPresets[index % BikeCatalog.riderPortraitPresets.length]['url'],
                  bikesCount: bikesInStation.length,
                  revenue: revenue,
                  complianceRate: complianceRate,
                  bikesInStation: bikesInStation,
                  isDark: isDark,
                  currencyFormatter: currencyFormatter,
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStationCard({
    required BuildContext context,
    required StationZone station,
    String? coordinatorAvatarUrl,
    required int bikesCount,
    required double revenue,
    required double complianceRate,
    required List<dynamic> bikesInStation,
    required bool isDark,
    required NumberFormat currencyFormatter,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        station.zoneCode,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      station.name,
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (station.isActive ? AppTheme.primaryGreen : Colors.grey)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    station.isActive ? 'ACTIVE' : 'INACTIVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: station.isActive ? AppTheme.primaryGreen : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${station.district} • ${station.city}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _stationStat('Bikes', bikesCount.toString(), AppSvgIcon.motorcycle),
                  _statDivider(isDark),
                  _stationStat('Revenue', currencyFormatter.format(revenue), AppSvgIcon.wallet),
                  _statDivider(isDark),
                  _stationStat(
                    'Compliance',
                    '${complianceRate.toStringAsFixed(0)}%',
                    AppSvgIcon.shieldCheck,
                    color: complianceRate >= 80 ? AppTheme.primaryGreen : AppTheme.goldenAmber,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      UserAvatar(imageUrl: coordinatorAvatarUrl, radius: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              station.coordinatorName,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Terminal Marshal • ${station.phoneContact ?? "+232 76 000000"}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showCoordinatorContactDialog(context, station),
                  icon: const AppSvg(AppSvgIcon.phone, size: 14),
                  label: const Text('Contact'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),

            if (bikesInStation.isNotEmpty) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _showStationFleetSheet(context, station, bikesInStation),
                icon: const AppSvg(
                  AppSvgIcon.layers,
                  size: 15,
                  color: AppTheme.primaryGreen,
                ),
                label: Text('View $bikesCount Assigned Bikes'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stationStat(String label, String value, AppSvgIcon icon, {Color? color}) {
    return Column(
      children: [
        AppSvg(icon, size: 15, color: color ?? const Color(0xFF64748B)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _statDivider(bool isDark) {
    return Container(
      height: 28,
      width: 1,
      color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
    );
  }

  void _showCoordinatorContactDialog(BuildContext context, StationZone station) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('${station.name} Marshal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                station.coordinatorName,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 6),
              Text('Phone: ${station.phoneContact ?? "Not listed"}'),
              const SizedBox(height: 4),
              Text('Zone Code: ${station.zoneCode}'),
              Text('District: ${station.district}, ${station.city}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Dialing ${station.coordinatorName} (${station.phoneContact})'),
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                );
              },
              icon: const AppSvg(AppSvgIcon.phone, size: 15, color: Colors.white),
              label: const Text('Call'),
            ),
          ],
        );
      },
    );
  }

  void _showStationFleetSheet(BuildContext context, StationZone station, List<dynamic> bikes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.7,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161E2E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${station.name} Fleet',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${bikes.length} registered motorcycles',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const AppSvg(AppSvgIcon.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(height: 22),
              Expanded(
                child: ListView.separated(
                  itemCount: bikes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (c, i) {
                    final b = bikes[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: AppPhoto(
                        imageSource: b.resolvedImageUrl,
                        width: 56,
                        height: 44,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      title: Text(
                        '${b.plateNumber} • ${b.model}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      subtitle: Text(
                        '${b.bikeType} • ${b.riderName ?? "Unassigned"}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      trailing: const AppSvg(AppSvgIcon.chevronRight, size: 18),
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BikeDetailScreen(bike: b)),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
