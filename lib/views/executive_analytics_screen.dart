import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/union_controller.dart';
import '../models/audit_trail_log.dart';
import '../models/daily_log.dart';
import '../widgets/app_svg.dart';
import '../widgets/stat_card.dart';
import 'payment_receipt_screen.dart';

/// Executive Analytics & Financial Audit Screen
class ExecutiveAnalyticsScreen extends StatefulWidget {
  const ExecutiveAnalyticsScreen({super.key});

  @override
  State<ExecutiveAnalyticsScreen> createState() => _ExecutiveAnalyticsScreenState();
}

class _ExecutiveAnalyticsScreenState extends State<ExecutiveAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedStationFilter = 'ALL';
  String _logSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormatter = NumberFormat.currency(symbol: 'Le ', decimalDigits: 0);
    final union = context.watch<UnionController>();

    final analytics = union.fetchAnalytics();
    final double totalRevenue = analytics['totalRevenue'] as double? ?? 0.0;
    final double complianceRate = analytics['complianceRate'] as double? ?? 0.0;
    final int totalBikes = analytics['totalBikes'] as int? ?? 0;
    final int inspectedCount = analytics['inspectedCount'] as int? ?? 0;
    final int pendingCount = analytics['pendingCount'] as int? ?? 0;
    final int flaggedCount = analytics['flaggedCount'] as int? ?? 0;
    final List<dynamic> stationBreakdown = analytics['stationBreakdown'] as List<dynamic>? ?? [];

    final dailyLogs = union.dailyLogs;
    final filteredLogs = dailyLogs.where((l) {
      final matchesStation =
          _selectedStationFilter == 'ALL' || l.zoneId == _selectedStationFilter;
      final matchesQuery = _logSearchQuery.isEmpty ||
          l.logCode.toLowerCase().contains(_logSearchQuery.toLowerCase()) ||
          (l.plateNumber?.toLowerCase().contains(_logSearchQuery.toLowerCase()) ?? false) ||
          (l.riderName?.toLowerCase().contains(_logSearchQuery.toLowerCase()) ?? false);
      return matchesStation && matchesQuery;
    }).toList();

    final auditLogs = union.auditLogs;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Audit & Analytics'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const AppSvg(AppSvgIcon.download, size: 20),
            tooltip: 'Export Report',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Audit CSV prepared: Freetown_Union_Ledger.csv'),
                  backgroundColor: AppTheme.primaryGreen,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGreen,
          labelColor: AppTheme.primaryGreen,
          unselectedLabelColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          tabs: const [
            Tab(icon: AppSvg(AppSvgIcon.barChart, size: 18), text: 'Overview'),
            Tab(icon: AppSvg(AppSvgIcon.receipt, size: 18), text: 'Daily Logs'),
            Tab(icon: AppSvg(AppSvgIcon.shieldCheck, size: 18), text: 'Audit Trail'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Overview Tab
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Total Revenue',
                        value: currencyFormatter.format(totalRevenue),
                        subtitle: '${dailyLogs.length} transactions',
                        icon: AppSvgIcon.wallet,
                        iconColor: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        title: 'Compliance',
                        value: '${complianceRate.toStringAsFixed(1)}%',
                        subtitle: '$inspectedCount of $totalBikes bikes',
                        icon: AppSvgIcon.checkCircle,
                        iconColor: complianceRate >= 80
                            ? AppTheme.primaryGreen
                            : AppTheme.goldenAmber,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Card(
                  color: isDark ? const Color(0xFF161E2E) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fleet Inspection Distribution',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _statusSlice('PASSED', inspectedCount, AppTheme.statusPassed, totalBikes),
                            _statusSlice('PENDING', pendingCount, AppTheme.statusPending, totalBikes),
                            _statusSlice('FLAGGED', flaggedCount, AppTheme.statusFlagged, totalBikes),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Row(
                            children: [
                              if (totalBikes > 0) ...[
                                Expanded(
                                  flex: inspectedCount,
                                  child: Container(height: 8, color: AppTheme.statusPassed),
                                ),
                                Expanded(
                                  flex: pendingCount,
                                  child: Container(height: 8, color: AppTheme.statusPending),
                                ),
                                Expanded(
                                  flex: flaggedCount,
                                  child: Container(height: 8, color: AppTheme.statusFlagged),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Card(
                  color: isDark ? const Color(0xFF161E2E) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Station Revenue Breakdown',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Freetown',
                              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...stationBreakdown.map((item) {
                          final zone = item['zone'];
                          final rev = item['revenue'] as double? ?? 0.0;
                          final bCount = item['bikeCount'] as int? ?? 0;
                          final cRate = item['complianceRate'] as double? ?? 0.0;
                          final fraction = totalRevenue > 0 ? (rev / totalRevenue) : 0.0;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${zone.name} (${zone.zoneCode})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                    Text(
                                      currencyFormatter.format(rev),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$bCount motorcycles',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                    Text(
                                      '${cRate.toStringAsFixed(0)}% compliant',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: cRate >= 80
                                            ? AppTheme.primaryGreen
                                            : AppTheme.goldenAmber,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: fraction,
                                    minHeight: 6,
                                    backgroundColor: isDark
                                        ? const Color(0xFF273244)
                                        : const Color(0xFFE2E8F0),
                                    color: AppTheme.primaryGreen,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),

          // Daily Logs Tab
          Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                child: Column(
                  children: [
                    TextField(
                      onChanged: (val) => setState(() => _logSearchQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'Search log code, plate, or rider...',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.search, size: 18),
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _stationFilterChip('ALL', 'All Zones (${dailyLogs.length})'),
                          ...union.stations.map((s) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: _stationFilterChip(s.id, s.name),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filteredLogs.isEmpty
                    ? const Center(
                        child: Text(
                          'No transaction logs found.',
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredLogs.length,
                        itemBuilder: (context, index) => _dailyLogCard(
                          context,
                          filteredLogs[index],
                          union,
                          isDark,
                          currencyFormatter,
                        ),
                      ),
              ),
            ],
          ),

          // Audit Trail Tab
          auditLogs.isEmpty
              ? const Center(
                  child: Text(
                    'No audit entries yet.',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: auditLogs.length,
                  itemBuilder: (context, index) => _auditLogCard(auditLogs[index], isDark),
                ),
        ],
      ),
    );
  }

  Widget _statusSlice(String label, int count, Color color, int total) {
    final pct = total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$count ($pct%)',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  Widget _stationFilterChip(String zoneKey, String label) {
    final isSelected = _selectedStationFilter == zoneKey;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedStationFilter = zoneKey);
      },
      selectedColor: AppTheme.primaryGreen,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
      ),
    );
  }

  Widget _dailyLogCard(
    BuildContext context,
    DailyLog log,
    UnionController union,
    bool isDark,
    NumberFormat currencyFormatter,
  ) {
    final dateFormat = DateFormat('dd MMM yyyy • HH:mm');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        log.plateNumber ?? 'BIKE',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(log.logCode,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  ],
                ),
                Text(
                  currencyFormatter.format(log.amount),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.primaryGreen),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${log.feeTypeName ?? "Levy"} • ${log.riderName ?? "Rider"}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
                  ),
                ),
                Text(
                  log.zoneName ?? 'Freetown',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(height: 1, color: isDark ? const Color(0xFF273244) : const Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateFormat.format(log.paidAt),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                InkWell(
                  onTap: () {
                    final matchedReceipt = union.receipts.firstWhere(
                      (r) => r.dailyLogId == log.id,
                      orElse: () => union.receipts.first,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PaymentReceiptScreen(receipt: matchedReceipt, dailyLog: log),
                      ),
                    );
                  },
                  child: const Text(
                    'View Receipt',
                    style: TextStyle(
                        fontSize: 11.5, color: AppTheme.primaryGreen, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _auditLogCard(AuditTrailLog audit, bool isDark) {
    final dateFormat = DateFormat('dd MMM yyyy • HH:mm:ss');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.accentBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    audit.action,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.accentBlue),
                  ),
                ),
                Text(
                  dateFormat.format(audit.createdAt),
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${audit.actorName ?? "System"} • ${audit.tableName}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (audit.details.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                audit.details.toString(),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
