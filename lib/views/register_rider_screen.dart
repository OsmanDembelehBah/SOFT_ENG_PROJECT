import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../data/bike_catalog.dart';
import '../models/bike.dart';
import '../models/profile.dart';
import '../models/rider.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/profile_photo_picker.dart';

/// Full Rider & Motorcycle Registration Screen with Photo Picker and Bike Type Gallery.
class RegisterRiderScreen extends StatefulWidget {
  final String? initialRiderCode;
  final String? initialFullName;
  final String? initialPlateNumber;
  final String? initialPhoneNumber;
  final String? initialLicenseNumber;
  final String? initialAvatarUrl;

  const RegisterRiderScreen({
    super.key,
    this.initialRiderCode,
    this.initialFullName,
    this.initialPlateNumber,
    this.initialPhoneNumber,
    this.initialLicenseNumber,
    this.initialAvatarUrl,
  });

  @override
  State<RegisterRiderScreen> createState() => _RegisterRiderScreenState();
}

class _RegisterRiderScreenState extends State<RegisterRiderScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _riderCodeCtrl;
  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _licenseCtrl;
  late final TextEditingController _plateCtrl;
  late final TextEditingController _modelCtrl;
  final TextEditingController _chassisCtrl = TextEditingController();
  final TextEditingController _emergencyNameCtrl = TextEditingController();
  final TextEditingController _emergencyPhoneCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();

  String? _selectedZoneId;
  BikeTypeSpec _selectedBikeSpec = BikeCatalog.activeBikeTypes.first;
  String _selectedColor = 'Red';
  int _selectedYear = 2024;
  String? _avatarUrl;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final union = context.read<UnionController>();
    final suggestedCode = union.suggestNextRiderCode();

    _riderCodeCtrl = TextEditingController(
      text: (widget.initialRiderCode != null && widget.initialRiderCode!.trim().isNotEmpty)
          ? widget.initialRiderCode!.trim().toUpperCase()
          : suggestedCode,
    );
    _fullNameCtrl = TextEditingController(text: widget.initialFullName ?? '');
    _phoneCtrl = TextEditingController(text: widget.initialPhoneNumber ?? '');
    _licenseCtrl = TextEditingController(text: widget.initialLicenseNumber ?? '');
    _plateCtrl = TextEditingController(text: widget.initialPlateNumber ?? '');
    _modelCtrl = TextEditingController(text: _selectedBikeSpec.model);
    _avatarUrl = widget.initialAvatarUrl;

    if (union.stations.isNotEmpty) {
      _selectedZoneId = union.stations.first.id;
    }
  }

  @override
  void dispose() {
    _riderCodeCtrl.dispose();
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _licenseCtrl.dispose();
    _plateCtrl.dispose();
    _modelCtrl.dispose();
    _chassisCtrl.dispose();
    _emergencyNameCtrl.dispose();
    _emergencyPhoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;
    if (_selectedZoneId == null) {
      setState(() => _errorMessage = 'Please select a Freetown station zone.');
      return;
    }

    final union = context.read<UnionController>();
    final auth = context.read<AuthController>();

    try {
      final result = await union.registerRiderWithBike(
        riderCode: _riderCodeCtrl.text.trim(),
        fullName: _fullNameCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        licenseNumber: _licenseCtrl.text.trim(),
        zoneId: _selectedZoneId!,
        password: _passwordCtrl.text.trim(),
        plateNumber: _plateCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        make: _selectedBikeSpec.make,
        bikeType: _selectedBikeSpec.typeName,
        color: _selectedColor,
        manufactureYear: _selectedYear,
        chassisNumber: _chassisCtrl.text.trim().isEmpty ? null : _chassisCtrl.text.trim(),
        imageUrl: _selectedBikeSpec.imageUrl,
        avatarUrl: _avatarUrl,
        emergencyContactName:
            _emergencyNameCtrl.text.trim().isEmpty ? null : _emergencyNameCtrl.text.trim(),
        emergencyContactPhone:
            _emergencyPhoneCtrl.text.trim().isEmpty ? null : _emergencyPhoneCtrl.text.trim(),
      );

      final profile = result['profile'] as Profile;
      final rider = result['rider'] as Rider;
      final bike = result['bike'] as Bike;

      auth.setAuthenticatedSession(profile: profile, rider: rider, bike: bike);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registered ${rider.fullName} (${bike.plateNumber})'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final union = context.watch<UnionController>();
    final stations = union.stations;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Rider Registration'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfilePhotoPicker(
                  selectedAvatarUrl: _avatarUrl,
                  title: 'Rider Profile Photo',
                  subtitle: 'Attach your photo or keep placeholder',
                  onAvatarChanged: (val) => setState(() => _avatarUrl = val),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.statusFlagged.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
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
                            _errorMessage!,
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

                const SizedBox(height: 16),

                // Section 1: Rider Identity
                _sectionCard(
                  isDark: isDark,
                  title: '1. Rider Identity & Station',
                  icon: AppSvgIcon.badge,
                  children: [
                    TextFormField(
                      controller: _riderCodeCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Rider Union ID *',
                        hintText: 'e.g. R007',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.qrCode, size: 18),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Rider ID is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _fullNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        hintText: 'e.g. Mohamed Lamin Kamara',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.user, size: 18),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number *',
                        hintText: 'e.g. +232 76 554433',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.phone, size: 18),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Phone number is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _licenseCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Driver\'s Licence Number *',
                        hintText: 'e.g. SL-LIC-7007',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.creditCard, size: 18),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Driver\'s licence number is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedZoneId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Assigned Freetown Station *',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.mapPin, size: 18),
                        ),
                      ),
                      items: stations.map((z) {
                        return DropdownMenuItem(
                          value: z.id,
                          child: Text(
                            '${z.name} (${z.zoneCode})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedZoneId = val),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Section 2: Visual Bike Type Selector + Specs
                _sectionCard(
                  isDark: isDark,
                  title: '2. Select Bike Type & Details',
                  icon: AppSvgIcon.motorcycle,
                  children: [
                    SizedBox(
                      height: 132,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: BikeCatalog.activeBikeTypes.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final spec = BikeCatalog.activeBikeTypes[idx];
                          final selected = spec.id == _selectedBikeSpec.id;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedBikeSpec = spec;
                                _modelCtrl.text = spec.model;
                                _selectedColor = spec.typicalColor;
                              });
                            },
                            child: Container(
                              width: 146,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? AppTheme.primaryGreen
                                      : (isDark
                                          ? const Color(0xFF273244)
                                          : const Color(0xFFE2E8F0)),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(10),
                                    ),
                                    child: AppPhoto(
                                      imageSource: spec.imageUrl,
                                      height: 76,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(7),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          spec.typeName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: selected ? AppTheme.primaryGreen : null,
                                          ),
                                        ),
                                        Text(
                                          spec.model,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _plateCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'License Plate Number *',
                        hintText: 'e.g. BKE-707',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.badge, size: 18),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Plate number is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _modelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Motorcycle Model *',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.motorcycle, size: 18),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Model is required' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedColor,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Colour'),
                            items: const [
                              DropdownMenuItem(value: 'Red', child: Text('Red')),
                              DropdownMenuItem(value: 'Blue', child: Text('Blue')),
                              DropdownMenuItem(value: 'Black', child: Text('Black')),
                              DropdownMenuItem(value: 'Yellow', child: Text('Yellow')),
                              DropdownMenuItem(value: 'Silver', child: Text('Silver')),
                              DropdownMenuItem(value: 'White', child: Text('White')),
                            ],
                            onChanged: (v) => setState(() => _selectedColor = v ?? 'Red'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _selectedYear,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Year'),
                            items: [2026, 2025, 2024, 2023, 2022, 2021, 2020]
                                .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                                .toList(),
                            onChanged: (v) => setState(() => _selectedYear = v ?? 2024),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _chassisCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Chassis / VIN (Optional)',
                        hintText: 'Auto-generated if left blank',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Section 3: Security & Emergency Contact
                _sectionCard(
                  isDark: isDark,
                  title: '3. Security & Emergency Contact',
                  icon: AppSvgIcon.lock,
                  children: [
                    TextFormField(
                      controller: _emergencyNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Emergency Contact Name (Optional)',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.user, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emergencyPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Emergency Contact Phone (Optional)',
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.phone, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Create Password *',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.lock, size: 18),
                        ),
                        suffixIcon: IconButton(
                          icon: AppSvg(
                            _obscurePassword ? AppSvgIcon.eyeOff : AppSvgIcon.eye,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().length < 4)
                          ? 'Password must be at least 4 characters'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmPasswordCtrl,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password *',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.all(13),
                          child: AppSvg(AppSvgIcon.lock, size: 18),
                        ),
                        suffixIcon: IconButton(
                          icon: AppSvg(
                            _obscureConfirm ? AppSvgIcon.eyeOff : AppSvgIcon.eye,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                      validator: (v) =>
                          (v != _passwordCtrl.text) ? 'Passwords do not match' : null,
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                ElevatedButton.icon(
                  onPressed: union.isLoading ? null : _submitRegistration,
                  icon: const AppSvg(AppSvgIcon.checkCircle, size: 18, color: Colors.white),
                  label: union.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Complete Registration'),
                ),

                const SizedBox(height: 10),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Sign In'),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required bool isDark,
    required String title,
    required AppSvgIcon icon,
    required List<Widget> children,
  }) {
    return Card(
      color: isDark ? const Color(0xFF161E2E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppSvg(icon, size: 18, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}
