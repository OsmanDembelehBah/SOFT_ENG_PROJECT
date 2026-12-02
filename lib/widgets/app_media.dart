import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import 'app_svg.dart';

/// Displays real photography from Unsplash URLs or in-memory base64 data URIs
/// with clean loading placeholders and resilient offline/test fallbacks.
class AppPhoto extends StatelessWidget {
  final String? imageSource;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final AppSvgIcon fallbackIcon;

  const AppPhoto({
    super.key,
    required this.imageSource,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = AppSvgIcon.motorcycle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget child;

    if (imageSource != null && imageSource!.startsWith('data:image')) {
      final bytes = _decodeDataUri(imageSource!);
      if (bytes != null) {
        child = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildPlaceholder(isDark),
        );
      } else {
        child = _buildPlaceholder(isDark);
      }
    } else if (imageSource != null && imageSource!.startsWith('http')) {
      child = Image.network(
        imageSource!,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, imgChild, progress) {
          if (progress == null) return imgChild;
          return Container(
            width: width,
            height: height,
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _buildPlaceholder(isDark),
      );
    } else {
      child = _buildPlaceholder(isDark);
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
              : const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
        ),
      ),
      child: Center(
        child: AppSvg(
          fallbackIcon,
          size: (height != null && height! < 90) ? 24 : 36,
          color: isDark ? const Color(0xFF64748B) : const Color(0xFF475569),
        ),
      ),
    );
  }

  static Uint8List? _decodeDataUri(String uri) {
    try {
      final commaIdx = uri.indexOf(',');
      if (commaIdx == -1) return null;
      return base64Decode(uri.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }
}

/// Real user avatar with photo support and a clean human silhouette placeholder
/// when no image is chosen or network is unavailable.
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final String? fallbackInitials;
  final Color? borderColor;
  final double borderWidth;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.radius = 22,
    this.fallbackInitials,
    this.borderColor,
    this.borderWidth = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final diameter = radius * 2;
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget inner;
    if (hasImage && imageUrl!.startsWith('data:image')) {
      final bytes = AppPhoto._decodeDataUri(imageUrl!);
      inner = bytes != null
          ? Image.memory(
              bytes,
              width: diameter,
              height: diameter,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _buildHumanPlaceholder(isDark),
            )
          : _buildHumanPlaceholder(isDark);
    } else if (hasImage && imageUrl!.startsWith('http')) {
      inner = Image.network(
        imageUrl!,
        width: diameter,
        height: diameter,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildHumanPlaceholder(isDark);
        },
        errorBuilder: (_, _, _) => _buildHumanPlaceholder(isDark),
      );
    } else {
      inner = _buildHumanPlaceholder(isDark);
    }

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? AppTheme.primaryGreen,
                width: borderWidth,
              )
            : null,
      ),
      child: ClipOval(child: inner),
    );
  }

  Widget _buildHumanPlaceholder(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
      child: Center(
        child: AppSvg(
          AppSvgIcon.userPlaceholder,
          size: radius * 1.15,
          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        ),
      ),
    );
  }
}
