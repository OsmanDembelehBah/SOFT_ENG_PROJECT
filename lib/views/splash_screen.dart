import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/union_controller.dart';
import '../data/bike_catalog.dart';
import '../services/supabase_service.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import '../widgets/transit_flow_logo.dart';

/// Clean, editorial launch screen with real rider photography and brand identity.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    _bootstrapApp();
  }

  Future<void> _bootstrapApp() async {
    try {
      final ok = await SupabaseService().initialize();
      if (ok) {
        await SupabaseService().syncAllFromSupabase();
        if (mounted) {
          context.read<UnionController>().notifyDataSynced();
        }
      }
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/onboarding');
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Real rider photography backdrop
          const Opacity(
            opacity: 0.34,
            child: AppPhoto(
              imageSource: BikeCatalog.heroRiderStreet,
              fit: BoxFit.cover,
              fallbackIcon: AppSvgIcon.motorcycle,
            ),
          ),

          // Deep clean gradient overlay
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0B1120).withValues(alpha: 0.65),
                  const Color(0xFF0B1120).withValues(alpha: 0.94),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),

                    const TransitFlowLogo(
                      size: 86,
                      variant: TransitFlowLogoVariant.teal,
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'TransitFlow SL',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Commercial Motorcycle Union & Compliance Platform',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFFCBD5E1),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                      ),
                      child: const Text(
                        'Freetown & Urban Centres • Sierra Leone',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFE2E8F0),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const Spacer(),

                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, '/onboarding'),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
