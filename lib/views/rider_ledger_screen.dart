import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../models/bike.dart';
import '../models/rider.dart';
import '../widgets/app_svg.dart';
import 'payment_gateway_screen.dart';
import 'payment_receipt_screen.dart';

/// Personal Payment Ledger Screen
class RiderLedgerScreen extends StatefulWidget {
  final Rider? rider;
  final Bike? bike;

  const RiderLedgerScreen({super.key, this.rider, this.bike});

  @override
  State<RiderLedgerScreen> createState() => _RiderLedgerScreenState();
}

class _RiderLedgerScreenState extends State<RiderLedgerScreen> {
  String _selectedFeeFilter = 'ALL';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();
    final auth = context.watch<AuthController>();

    final effectiveRider = widget.rider ?? auth.currentRider;
    final targetBike = widget.bike ??
        (widget.rider == null ? auth.currentBike : null) ??
        (effectiveRider != null && union.bikes.isNotEmpty
            ? union.bikes.firstWhere(
                (b) => b.riderId == effectiveRider.id,
                orElse: () => union.bikes.first,
              )
            : (union.bikes.isNotEmpty ? union.bikes.first : null));

    final targetRider = effectiveRider ??
        (targetBike != null && union.riders.isNotEmpty
            ? union.riders.firstWhere(
                (r) => r.id == targetBike.riderId,
                orElse: () => union.riders.first,
              )
            : null);

    final allBikeLogs = targetBike != null
        ? union.dailyLogs.where((l) => l.bikeId == targetBike.id).toList()
        : union.dailyLogs;

    final filteredLogs = allBikeLogs.where((l) {
      final matchesFee = _selectedFeeFilter == 'ALL' || l.feeTypeCode == _selectedFeeFilter;
      final matchesQuery = _searchQuery.isEmpty ||
          l.logCode.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (l.feeTypeName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          l.paymentMethod.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFee && matchesQuery;
    }).toList();

    final totalPaid = allBikeLogs.fold(0.0, (sum, l) => sum + l.amount);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('${targetBike?.plateNumber ?? "Bike"} Ledger'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const AppSvg(AppSvgIcon.plusCircle, size: 20, color: AppTheme.primaryGreen),
            tooltip: 'Make Payment',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentGatewayScreen(
                    preselectedRiderId: targetRider?.id,
                    preselectedBikeId: targetBike?.id,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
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
                    const SizedBox(height: 4),
                    Text(
                      AppTheme.formatLeones(totalPaid),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${allBikeLogs.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      const Text(
                        'Payments',
                        style: TextStyle(fontSize: 10.5, color: AppTheme.primaryGreen),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by log code or fee type...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(13),
                  child: AppSvg(AppSvgIcon.search, size: 18),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),

          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildFilterChip('All Fees', 'ALL'),
                const SizedBox(width: 8),
                _buildFilterChip('Daily Levy', 'DAILY_LEVY'),
                const SizedBox(width: 8),
                _buildFilterChip('Safety Fine', 'SAFETY_FINE'),
                const SizedBox(width: 8),
                _buildFilterChip('Annual Permit', 'ANNUAL_PERMIT'),
                const SizedBox(width: 8),
                _buildFilterChip('Custom', 'CUSTOM_PAYMENT'),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: filteredLogs.isEmpty
                ? const Center(
                    child: Text(
                      'No payment records found.',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredLogs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final log = filteredLogs[idx];
                      return Card(
                        color: isDark ? const Color(0xFF161E2E) : Colors.white,
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          leading: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const AppSvg(
                              AppSvgIcon.receipt,
                              color: AppTheme.primaryGreen,
                              size: 19,
                            ),
                          ),
                          title: Text(
                            log.feeTypeName ?? 'Union Fee',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${log.logCode} • ${log.paymentMethod}',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                              Text(
                                AppTheme.formatDate(log.paidAt),
                                style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                              ),
                            ],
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
                            final receipt = union.receipts.firstWhere(
                              (r) => r.dailyLogId == log.id,
                              orElse: () => union.receipts.first,
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PaymentReceiptScreen(
                                  receipt: receipt,
                                  dailyLog: log,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String code) {
    final isSelected = _selectedFeeFilter == code;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
          color: isSelected ? Colors.white : null,
        ),
      ),
      selected: isSelected,
      selectedColor: AppTheme.primaryGreen,
      onSelected: (_) => setState(() => _selectedFeeFilter = code),
    );
  }
}
