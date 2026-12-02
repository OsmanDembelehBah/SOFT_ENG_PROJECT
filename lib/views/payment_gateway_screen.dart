import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../models/fee_type.dart';
import '../widgets/app_svg.dart';
import 'payment_receipt_screen.dart';

/// Direct Union Payment Gateway Screen
class PaymentGatewayScreen extends StatefulWidget {
  final String? preselectedRiderId;
  final String? preselectedBikeId;
  final String? preselectedFeeCode;
  final double? preselectedAmount;

  const PaymentGatewayScreen({
    super.key,
    this.preselectedRiderId,
    this.preselectedBikeId,
    this.preselectedFeeCode,
    this.preselectedAmount,
  });

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  String? _selectedBikeId;
  String? _selectedRiderId;
  String? _selectedFeeTypeId;
  String _selectedPaymentMethod = 'CASH_OFFICIAL';

  final TextEditingController _customAmountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  double _resolvedAmount = 25000.00;
  bool _isCustomAmount = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSelections());
  }

  void _initSelections() {
    final union = context.read<UnionController>();
    final auth = context.read<AuthController>();

    String? riderId = widget.preselectedRiderId ?? auth.currentRider?.id;
    if (riderId == null && union.riders.isNotEmpty) {
      riderId = union.riders.first.id;
    }

    String? bikeId = widget.preselectedBikeId ?? auth.currentBike?.id;
    if (bikeId == null && riderId != null && union.bikes.isNotEmpty) {
      final b = union.bikes.firstWhere(
        (bk) => bk.riderId == riderId,
        orElse: () => union.bikes.first,
      );
      bikeId = b.id;
    }

    FeeType? fee;
    if (widget.preselectedFeeCode != null) {
      fee = union.feeTypes.firstWhere(
        (f) => f.code == widget.preselectedFeeCode,
        orElse: () => union.feeTypes.first,
      );
    } else {
      fee = union.feeTypes.firstWhere(
        (f) => f.code == 'DAILY_LEVY',
        orElse: () => union.feeTypes.first,
      );
    }

    setState(() {
      _selectedRiderId = riderId;
      _selectedBikeId = bikeId;
      _selectedFeeTypeId = fee?.id;
      _isCustomAmount = fee?.isCustomAllowed ?? false;

      if (widget.preselectedAmount != null && widget.preselectedAmount! > 0) {
        _resolvedAmount = widget.preselectedAmount!;
        _customAmountController.text = widget.preselectedAmount!.toStringAsFixed(2);
      } else {
        _resolvedAmount = fee?.defaultAmount ?? 25000.0;
        if (_isCustomAmount) {
          _customAmountController.text = '25000.00';
          _resolvedAmount = 25000.00;
        }
      }
    });
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onFeeTypeChanged(FeeType fee) {
    setState(() {
      _selectedFeeTypeId = fee.id;
      _isCustomAmount = fee.isCustomAllowed;
      _validationError = null;
      _resolvedAmount = fee.isCustomAllowed
          ? (double.tryParse(_customAmountController.text) ?? 0.0)
          : fee.defaultAmount;
    });
  }

  void _validateAndSubmit() async {
    setState(() => _validationError = null);

    if (_selectedBikeId == null || _selectedRiderId == null || _selectedFeeTypeId == null) {
      setState(() => _validationError = 'Please select a motorcycle and fee category.');
      return;
    }

    double finalAmount = _resolvedAmount;
    if (_isCustomAmount) {
      final parsed = double.tryParse(_customAmountController.text.trim());
      if (parsed == null || parsed <= 0) {
        setState(() => _validationError = 'Please enter a valid positive amount.');
        return;
      }
      finalAmount = parsed;
    }

    if (finalAmount <= 0) {
      setState(() => _validationError = 'Amount must be greater than Le 0.00.');
      return;
    }

    final union = context.read<UnionController>();
    final auth = context.read<AuthController>();

    try {
      final result = await union.processPayment(
        bikeId: _selectedBikeId!,
        riderId: _selectedRiderId!,
        feeTypeId: _selectedFeeTypeId!,
        amount: finalAmount,
        paymentMethod: _selectedPaymentMethod,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        recorderProfileId: auth.currentProfile?.id,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentReceiptScreen(
            receipt: result['receipt'],
            dailyLog: result['daily_log'],
            isNewPayment: true,
          ),
        ),
      );
    } catch (e) {
      setState(() => _validationError = e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();
    final bikes = union.bikes;
    final feeTypes = union.feeTypes;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Pay Union Dues'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Motorcycle selector
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Motorcycle & Rider',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedBikeId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.motorcycle, size: 18),
                        ),
                        labelText: 'Select Motorcycle',
                      ),
                      items: bikes.map((b) {
                        return DropdownMenuItem<String>(
                          value: b.id,
                          child: Text(
                            '${b.plateNumber} (${b.riderName ?? "Rider"} - ${b.model})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final selectedBike = bikes.firstWhere((b) => b.id == val);
                          setState(() {
                            _selectedBikeId = val;
                            _selectedRiderId = selectedBike.riderId;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Fee category
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fee Category',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    RadioGroup<String>(
                      groupValue: _selectedFeeTypeId,
                      onChanged: (val) {
                        if (val == null) return;
                        final fee = feeTypes.firstWhere((f) => f.id == val);
                        _onFeeTypeChanged(fee);
                      },
                      child: Column(
                        children: feeTypes.map((fee) {
                          final isSelected = fee.id == _selectedFeeTypeId;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryGreen.withValues(alpha: 0.08)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryGreen
                                    : (isDark
                                        ? const Color(0xFF273244)
                                        : const Color(0xFFE2E8F0)),
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: RadioListTile<String>(
                              value: fee.id,
                              activeColor: AppTheme.primaryGreen,
                              title: Text(
                                fee.name,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                fee.description ?? '',
                                style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                              ),
                              secondary: Text(
                                fee.isCustomAllowed
                                    ? 'Custom'
                                    : AppTheme.formatLeones(fee.defaultAmount),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: isSelected ? AppTheme.primaryGreen : null,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (_isCustomAmount) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _customAmountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Custom Amount (Le)',
                          prefixText: 'Le ',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(13),
                            child: AppSvg(AppSvgIcon.wallet, size: 18),
                          ),
                          hintText: 'e.g. 50000.00',
                        ),
                        onChanged: (val) {
                          final parsed = double.tryParse(val.trim());
                          setState(() => _resolvedAmount = parsed ?? 0.0);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Payment Method & Notes
            Card(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Method',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPaymentMethod,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.creditCard, size: 18),
                        ),
                        labelText: 'Channel',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'CASH_OFFICIAL',
                          child: Text('Cash at Station Marshal', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'ORANGE_MONEY',
                          child: Text('Orange Money SL', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'AFRICEL_MONEY',
                          child: Text('Africell Money (Afrimoney)', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'CARD',
                          child: Text('Debit / ATM Card', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'ONLINE',
                          child: Text('Bank / Online Transfer', overflow: TextOverflow.ellipsis),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedPaymentMethod = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'e.g. Morning terminal levy',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.fileText, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Total Summary
            Container(
              padding: const EdgeInsets.all(16),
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
                  const Text(
                    'Total Payable',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  Text(
                    AppTheme.formatLeones(_resolvedAmount),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),

            if (_validationError != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.statusFlagged.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.statusFlagged),
                ),
                child: Row(
                  children: [
                    const AppSvg(
                      AppSvgIcon.alertTriangle,
                      color: AppTheme.statusFlagged,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _validationError!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.statusFlagged,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: union.isLoading ? null : _validateAndSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: union.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                    )
                  : Text('Confirm & Pay ${AppTheme.formatLeones(_resolvedAmount)}'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
