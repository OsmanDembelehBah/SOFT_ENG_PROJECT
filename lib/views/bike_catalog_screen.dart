import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../data/bike_catalog.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/status_pill.dart';

/// Full Motorcycle Types & Fleet Catalog Screen showcasing the 6 commercial types
/// and 84 varied fleet variants (Bajaj Boxer 150, TVS Star HLX, TVS Star, Haojue 125,
/// TVS XL 100, Honda Ace 125, etc.) with real photography and technical specs.
class BikeCatalogScreen extends StatefulWidget {
  const BikeCatalogScreen({super.key});

  @override
  State<BikeCatalogScreen> createState() => _BikeCatalogScreenState();
}

class _BikeCatalogScreenState extends State<BikeCatalogScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _searchQuery = '';
  String _selectedTypeFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final types = BikeCatalog.activeBikeTypes;
    final fleet = BikeCatalog.fleetSpecs;

    final filteredFleet = fleet.where((item) {
      final matchesType = _selectedTypeFilter == 'ALL' ||
          item.bikeType.toLowerCase() == _selectedTypeFilter.toLowerCase();
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.code.toLowerCase().contains(q) ||
          item.model.toLowerCase().contains(q) ||
          item.make.toLowerCase().contains(q) ||
          item.color.toLowerCase().contains(q) ||
          item.zoneName.toLowerCase().contains(q);
      return matchesType && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Bikes & Fleet Specs',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryTeal,
          labelColor: AppTheme.primaryTeal,
          unselectedLabelColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          tabs: [
            Tab(text: 'Bike Types (${types.length})'),
            Tab(text: 'Fleet Specs (${fleet.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTypesList(types, isDark),
          _buildFleetSpecsList(filteredFleet, types, isDark),
        ],
      ),
    );
  }

  Widget _buildTypesList(List<BikeTypeSpec> types, bool isDark) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: types.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final spec = types[index];
        return Card(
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
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          spec.typeName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              spec.model,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            spec.make,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryTeal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        spec.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _specBadge(AppSvgIcon.gauge, spec.engineSpec, isDark),
                          _specBadge(AppSvgIcon.user, spec.seatCapacity, isDark),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFleetSpecsList(
    List<BikeFleetSpec> filteredFleet,
    List<BikeTypeSpec> types,
    bool isDark,
  ) {
    final filterLabels = ['ALL', ...types.map((t) => t.typeName).toSet()];

    return Column(
      children: [
        Container(
          color: isDark ? const Color(0xFF161E2E) : Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search model, make, color, code, or station...',
                  isDense: true,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: AppSvg(AppSvgIcon.search, size: 18),
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filterLabels.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final label = filterLabels[idx];
                    final selected = _selectedTypeFilter == label;
                    return ChoiceChip(
                      label: Text(label == 'ALL' ? 'All (${BikeCatalog.fleetSpecs.length})' : label),
                      selected: selected,
                      selectedColor: AppTheme.primaryTeal.withValues(alpha: 0.14),
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? AppTheme.primaryTeal
                            : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)),
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppTheme.primaryTeal
                            : (isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0)),
                      ),
                      onSelected: (_) => setState(() => _selectedTypeFilter = label),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredFleet.isEmpty
              ? const Center(
                  child: Text(
                    'No fleet specs match your filter.',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredFleet.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = filteredFleet[index];
                    return Card(
                      color: isDark ? const Color(0xFF161E2E) : Colors.white,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _showFleetSpecSheet(context, item),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppPhoto(
                              imageSource: item.imageUrl,
                              width: 112,
                              height: 112,
                              fit: BoxFit.cover,
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item.code,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryTeal,
                                          ),
                                        ),
                                        StatusPill(status: item.inspectionStatus),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.model,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.bikeType} • ${item.color} • ${item.year}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const AppSvg(
                                          AppSvgIcon.gauge,
                                          size: 12,
                                          color: AppTheme.primaryTeal,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${item.engineSpec} • ${item.zoneName}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _specBadge(AppSvgIcon icon, String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvg(
            icon,
            size: 13,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  void _showFleetSpecSheet(BuildContext context, BikeFleetSpec item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161E2E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: AppPhoto(
                imageSource: item.imageUrl,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${item.code} • ${item.bikeType}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                      ),
                      StatusPill(status: item.inspectionStatus),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.model,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _detailRow('Make', item.make),
                  _detailRow('Engine', item.engineSpec),
                  _detailRow('Colour / Year', '${item.color} (${item.year})'),
                  _detailRow('Capacity', item.seatCapacity),
                  _detailRow('Station Zone', item.zoneName),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Close'),
                    ),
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

void showBikeTypeDetailSheet(BuildContext context, BikeTypeSpec spec) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161E2E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: AppPhoto(
              imageSource: spec.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    spec.typeName,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryTeal,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  spec.model,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  spec.description,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 16),
                _detailRow('Manufacturer', spec.make),
                _detailRow('Engine', spec.engineSpec),
                _detailRow('Capacity', spec.seatCapacity),
                _detailRow('Common Color', spec.typicalColor),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _detailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
