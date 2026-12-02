import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/daily_log.dart';
import '../models/payment_receipt.dart';
import '../widgets/app_svg.dart';

/// Clean Digital Payment Receipt Screen
class PaymentReceiptScreen extends StatelessWidget {
  final PaymentReceipt receipt;
  final DailyLog? dailyLog;
  final bool isNewPayment;

  const PaymentReceiptScreen({
    super.key,
    required this.receipt,
    this.dailyLog,
    this.isNewPayment = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Payment Receipt'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const AppSvg(AppSvgIcon.share, size: 20),
            tooltip: 'Share Receipt',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Receipt #${receipt.receiptNumber} copied.'),
                  backgroundColor: AppTheme.primaryGreen,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
        child: Column(
          children: [
            if (isNewPayment)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    AppSvg(AppSvgIcon.checkCircle, color: AppTheme.primaryGreen, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Payment confirmed and receipt issued.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161E2E) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      border: Border(
                        bottom: BorderSide(
                          color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const AppSvg(
                            AppSvgIcon.receipt,
                            color: AppTheme.primaryGreen,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'TransitFlow SL',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Official Union Payment Receipt',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Column(
                      children: [
                        const Text(
                          'AMOUNT PAID',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppTheme.formatLeones(receipt.amount),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        _buildReceiptRow('Receipt Number', receipt.receiptNumber, isBold: true),
                        _buildReceiptRow('Log Code', dailyLog?.logCode ?? 'LOG-VERIFIED'),
                        _buildReceiptRow('Date', AppTheme.formatDate(receipt.issuedAt)),
                        _buildReceiptRow('Category', receipt.feeTypeName ?? 'Union Levy',
                            isBold: true),
                        _buildReceiptRow('Plate Number', receipt.plateNumber ?? 'BKE-101',
                            isHighlight: true),
                        _buildReceiptRow('Rider', receipt.riderName ?? 'Alhaji Bah'),
                        _buildReceiptRow('Rider ID', receipt.riderCode ?? 'R001'),
                        _buildReceiptRow('Method', receipt.paymentMethod ?? 'CASH_OFFICIAL'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const AppSvg(AppSvgIcon.arrowLeft, size: 16),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false),
                    icon: const AppSvg(AppSvgIcon.home, size: 16, color: Colors.white),
                    label: const Text('Home'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value,
      {bool isBold = false, bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: (isBold || isHighlight) ? FontWeight.w700 : FontWeight.w600,
              color: isHighlight ? AppTheme.primaryGreen : null,
            ),
          ),
        ],
      ),
    );
  }
}
