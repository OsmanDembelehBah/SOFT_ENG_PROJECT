import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../data/bike_catalog.dart';
import '../models/bike.dart';
import '../models/profile.dart';
import '../models/rider.dart';
import '../widgets/app_svg.dart';
import '../widgets/profile_photo_picker.dart';
import '../widgets/transit_flow_logo.dart';
import 'register_rider_screen.dart';

enum _AuthMode { login, register, reset }

/// Teal-header & white-card Authentication Screen for TransitFlow SL.
class AuthScreen extends StatefulWidget {
  final bool isModal;
  const AuthScreen({super.key, this.isModal = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _AuthMode _mode = _AuthMode.login;

  final FocusNode _queryFocusNode = FocusNode();
  final TextEditingController _queryController = TextEditingController(text: 'R001');
  final TextEditingController _passwordController = TextEditingController(text: 'password123');

  // Register form controllers
  final TextEditingController _regRiderCodeController = TextEditingController();
  final TextEditingController _regFullNameController = TextEditingController();
  final TextEditingController _regPhoneController = TextEditingController();
  final TextEditingController _regLicenseController = TextEditingController();
  final TextEditingController _regPlateController = TextEditingController();
  final TextEditingController _regPasswordController = TextEditingController();

  // Reset controller
  final TextEditingController _resetQueryController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureRegPassword = true;
  String? _selectedRegZoneId;
  BikeTypeSpec _selectedRegBikeSpec = BikeCatalog.activeBikeTypes.first;
  String? _regAvatarUrl;
  String? _feedbackMessage;
  bool _isSuccessFeedback = false;

  @override
  void initState() {
    super.initState();
    final union = context.read<UnionController>();
    _regRiderCodeController.text = union.suggestNextRiderCode();
    if (union.stations.isNotEmpty) {
      _selectedRegZoneId = union.stations.first.id;
    }
  }

  @override
  void dispose() {
    _queryFocusNode.dispose();
    _queryController.dispose();
    _passwordController.dispose();
    _regRiderCodeController.dispose();
    _regFullNameController.dispose();
    _regPhoneController.dispose();
    _regLicenseController.dispose();
    _regPlateController.dispose();
    _regPasswordController.dispose();
    _resetQueryController.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode next) {
    setState(() {
      _mode = next;
      _feedbackMessage = null;
    });
  }

  Future<void> _handleSignIn(AuthController auth) async {
    setState(() => _feedbackMessage = null);

    final success = await auth.signInWithCredentials(
      query: _queryController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (success) {
      if (widget.isModal) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      setState(() {
        _feedbackMessage = auth.errorMessage ?? 'Invalid credentials. Please try again.';
        _isSuccessFeedback = false;
      });
    }
  }

  Future<void> _handleGoogleContinue(AuthController auth) async {
    setState(() => _feedbackMessage = null);
    final success = await auth.signInWithGoogle();
    if (!mounted) return;
    if (success) {
      if (widget.isModal) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      setState(() {
        _feedbackMessage = auth.errorMessage ?? 'Could not sign in with Google.';
        _isSuccessFeedback = false;
      });
    }
  }

  void _handleEmailContinue(AuthController auth) {
    final q = _queryController.text.trim();
    if (q.contains('@') && _passwordController.text.trim().isNotEmpty) {
      _handleSignIn(auth);
      return;
    }
    _queryController.clear();
    _queryFocusNode.requestFocus();
    setState(() {
      _feedbackMessage = 'Enter your email address and password above, then tap Login.';
      _isSuccessFeedback = true;
    });
  }

  Future<void> _handleRegister(AuthController auth, UnionController union) async {
    setState(() => _feedbackMessage = null);

    final riderCode = _regRiderCodeController.text.trim();
    final fullName = _regFullNameController.text.trim();
    final phone = _regPhoneController.text.trim();
    final license = _regLicenseController.text.trim();
    final plate = _regPlateController.text.trim();
    final password = _regPasswordController.text.trim();

    if (riderCode.isEmpty ||
        fullName.isEmpty ||
        phone.isEmpty ||
        license.isEmpty ||
        plate.isEmpty ||
        password.isEmpty) {
      setState(() {
        _feedbackMessage = 'Please complete all registration fields.';
        _isSuccessFeedback = false;
      });
      return;
    }

    try {
      final zoneId = _selectedRegZoneId ?? union.stations.first.id;
      final res = await union.registerRiderWithBike(
        riderCode: riderCode,
        fullName: fullName,
        phoneNumber: phone,
        licenseNumber: license,
        zoneId: zoneId,
        password: password,
        plateNumber: plate,
        model: _selectedRegBikeSpec.model,
        make: _selectedRegBikeSpec.make,
        bikeType: _selectedRegBikeSpec.typeName,
        color: _selectedRegBikeSpec.typicalColor,
        imageUrl: _selectedRegBikeSpec.imageUrl,
        avatarUrl: _regAvatarUrl,
      );

      final profile = res['profile'] as Profile;
      final rider = res['rider'] as Rider;
      final bike = res['bike'] as Bike;

      auth.setAuthenticatedSession(profile: profile, rider: rider, bike: bike);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, ${rider.fullName} (${rider.riderCode})'),
          backgroundColor: AppTheme.primaryTeal,
        ),
      );
      if (widget.isModal) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      setState(() {
        _feedbackMessage = e.toString().replaceAll('Exception: ', '');
        _isSuccessFeedback = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthController>();
    final cardSurface = isDark ? const Color(0xFF0F172A) : Colors.white;

    final bodyContent = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryTealDark,
            AppTheme.primaryTeal,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTealHeader(),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: cardSurface,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 24,
                                offset: const Offset(0, -6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              22,
                              26,
                              22,
                              24 + MediaQuery.viewPaddingOf(context).bottom,
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              child: Column(
                                key: ValueKey(_mode),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_feedbackMessage != null) _buildFeedbackBanner(),
                                  if (_mode == _AuthMode.login)
                                    _buildLoginCardContent(auth, isDark),
                                  if (_mode == _AuthMode.register)
                                    _buildRegisterCardContent(auth, isDark),
                                  if (_mode == _AuthMode.reset)
                                    _buildResetCardContent(isDark),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    if (widget.isModal) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.88,
            child: bodyContent,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.primaryTealDark,
      body: bodyContent,
    );
  }

  Widget _buildTealHeader() {
    final String heading;
    final String subheading;
    switch (_mode) {
      case _AuthMode.login:
        heading = 'TransitFlow SL';
        subheading = 'Freetown Okada Union Portal';
        break;
      case _AuthMode.register:
        heading = 'Join TransitFlow SL';
        subheading = 'Register your rider photo, bike & station';
        break;
      case _AuthMode.reset:
        heading = 'Account Recovery';
        subheading = 'Reset access via station verification';
        break;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        children: [
          if (widget.isModal)
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const AppSvg(AppSvgIcon.close, size: 20, color: Colors.white),
              ),
            ),
          const TransitFlowLogo(
            size: 62,
            variant: TransitFlowLogoVariant.light,
          ),
          const SizedBox(height: 14),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subheading,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackBanner() {
    final tone = _isSuccessFeedback ? AppTheme.primaryTeal : AppTheme.statusFlagged;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          AppSvg(
            _isSuccessFeedback ? AppSvgIcon.checkCircle : AppSvgIcon.alertTriangle,
            color: tone,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _feedbackMessage!,
              style: TextStyle(
                fontSize: 12.5,
                color: tone,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCardContent(AuthController auth, bool isDark) {
    final mutedText = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final borderColor = isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Sign in with your Email, Rider ID, or Bike Plate',
          style: TextStyle(fontSize: 13, color: mutedText),
        ),
        const SizedBox(height: 20),

        TextField(
          controller: _queryController,
          focusNode: _queryFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Email or Rider ID',
            hintText: 'e.g. R001, BKE-101, or rider@transitflow.sl',
            prefixIcon: Padding(
              padding: EdgeInsets.all(13),
              child: AppSvg(AppSvgIcon.mail, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (!auth.isLoading) _handleSignIn(auth);
          },
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Enter your password',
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
        ),

        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _switchMode(_AuthMode.reset),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryTeal,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            ),
            child: const Text(
              'Forgot Password?',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 6),

        ElevatedButton(
          onPressed: auth.isLoading ? null : () => _handleSignIn(auth),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: auth.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                )
              : const Text(
                  'Login',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
        ),

        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Don't Have An Account? ",
              style: TextStyle(fontSize: 13, color: mutedText),
            ),
            GestureDetector(
              onTap: () => _switchMode(_AuthMode.register),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Text(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryTeal,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        Row(
          children: [
            Expanded(child: Divider(color: borderColor, thickness: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Or Continue With',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: mutedText,
                ),
              ),
            ),
            Expanded(child: Divider(color: borderColor, thickness: 1)),
          ],
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _socialContinueButton(
                label: 'Google',
                icon: const AppSvg(AppSvgIcon.google, size: 19),
                isDark: isDark,
                onTap: auth.isLoading ? null : () => _handleGoogleContinue(auth),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _socialContinueButton(
                label: 'Email',
                icon: AppSvg(
                  AppSvgIcon.mail,
                  size: 19,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
                isDark: isDark,
                onTap: auth.isLoading ? null : () => _handleEmailContinue(auth),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _socialContinueButton({
    required String label,
    required Widget icon,
    required bool isDark,
    required VoidCallback? onTap,
  }) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: isDark ? const Color(0xFF161E2E) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
        side: BorderSide(
          color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterCardContent(AuthController auth, bool isDark) {
    final union = context.watch<UnionController>();
    final mutedText = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Create Account',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Upload your individual photo and register your bike details',
          style: TextStyle(fontSize: 13, color: mutedText),
        ),
        const SizedBox(height: 16),

        // Individual Photo Upload Section
        ProfilePhotoPicker(
          selectedAvatarUrl: _regAvatarUrl,
          title: 'Individual Photo',
          subtitle: 'Upload your portrait or choose a rider photo',
          onAvatarChanged: (val) => setState(() => _regAvatarUrl = val),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _regFullNameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            hintText: 'e.g. Mohamed Lamin Kamara',
            prefixIcon: Padding(
              padding: EdgeInsets.all(13),
              child: AppSvg(AppSvgIcon.user, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 11),

        Row(
          children: [
            Expanded(
              flex: 4,
              child: TextField(
                controller: _regRiderCodeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Rider ID',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(13),
                    child: AppSvg(AppSvgIcon.badge, size: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 6,
              child: TextField(
                controller: _regPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '+232 76 554433',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(13),
                    child: AppSvg(AppSvgIcon.phone, size: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),

        TextField(
          controller: _regLicenseController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: "Driver's Licence Number",
            hintText: 'e.g. SL-LIC-7007',
            prefixIcon: Padding(
              padding: EdgeInsets.all(13),
              child: AppSvg(AppSvgIcon.creditCard, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 11),

        DropdownButtonFormField<String>(
          initialValue: _selectedRegZoneId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Assigned Freetown Station',
            prefixIcon: Padding(
              padding: EdgeInsets.all(13),
              child: AppSvg(AppSvgIcon.mapPin, size: 18),
            ),
          ),
          items: union.stations
              .map((z) => DropdownMenuItem(
                    value: z.id,
                    child: Text('${z.name} (${z.zoneCode})', overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (val) => setState(() => _selectedRegZoneId = val),
        ),
        const SizedBox(height: 11),

        Row(
          children: [
            Expanded(
              flex: 5,
              child: TextField(
                controller: _regPlateController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Bike Plate',
                  hintText: 'BKE-707',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(13),
                    child: AppSvg(AppSvgIcon.motorcycle, size: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 6,
              child: DropdownButtonFormField<String>(
                initialValue: _selectedRegBikeSpec.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Bike Model',
                ),
                items: BikeCatalog.activeBikeTypes
                    .map((spec) => DropdownMenuItem(
                          value: spec.id,
                          child: Text(spec.model, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (val) {
                  final found = BikeCatalog.activeBikeTypes.firstWhere(
                    (s) => s.id == val,
                    orElse: () => BikeCatalog.activeBikeTypes.first,
                  );
                  setState(() => _selectedRegBikeSpec = found);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),

        TextField(
          controller: _regPasswordController,
          obscureText: _obscureRegPassword,
          decoration: InputDecoration(
            labelText: 'Create Password (min 4 chars)',
            prefixIcon: const Padding(
              padding: EdgeInsets.all(13),
              child: AppSvg(AppSvgIcon.lock, size: 18),
            ),
            suffixIcon: IconButton(
              icon: AppSvg(
                _obscureRegPassword ? AppSvgIcon.eyeOff : AppSvgIcon.eye,
                size: 18,
              ),
              onPressed: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
            ),
          ),
        ),
        const SizedBox(height: 18),

        ElevatedButton(
          onPressed: union.isLoading ? null : () => _handleRegister(auth, union),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: union.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                )
              : const Text(
                  'Sign Up',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
        ),
        const SizedBox(height: 10),

        OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RegisterRiderScreen(
                  initialRiderCode: _regRiderCodeController.text,
                  initialFullName: _regFullNameController.text,
                  initialPhoneNumber: _regPhoneController.text,
                  initialLicenseNumber: _regLicenseController.text,
                  initialPlateNumber: _regPlateController.text,
                  initialAvatarUrl: _regAvatarUrl,
                ),
              ),
            );
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Full Registration (Bike Gallery & Specs)'),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Already have an account? ',
              style: TextStyle(fontSize: 13, color: mutedText),
            ),
            GestureDetector(
              onTap: () => _switchMode(_AuthMode.login),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryTeal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResetCardContent(bool isDark) {
    final mutedText = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Forgot Password?',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Enter your registered email, Rider ID, or phone number to request a password reset through your station coordinator.',
          style: TextStyle(fontSize: 13.5, height: 1.45, color: mutedText),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _resetQueryController,
          decoration: const InputDecoration(
            labelText: 'Email, Rider ID, or Phone Number',
            hintText: 'e.g. R001 or +232 76 123456',
            prefixIcon: Padding(
              padding: EdgeInsets.all(13),
              child: AppSvg(AppSvgIcon.phone, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () {
            if (_resetQueryController.text.trim().isEmpty) {
              setState(() {
                _feedbackMessage = 'Please enter your Email, Rider ID, or Phone Number.';
                _isSuccessFeedback = false;
              });
              return;
            }
            setState(() {
              _feedbackMessage =
                  'Reset request sent to your station coordinator for verification.';
              _isSuccessFeedback = true;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryTeal,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text(
            'Send Reset Request',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => _switchMode(_AuthMode.login),
            icon: const AppSvg(
              AppSvgIcon.arrowLeft,
              size: 16,
              color: AppTheme.primaryTeal,
            ),
            label: const Text(
              'Back to Login',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryTeal,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
