import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_theme.dart';
import '../data/bike_catalog.dart';
import 'app_media.dart';
import 'app_svg.dart';

/// Allows users to attach a real photo (from gallery/camera, URL, or real rider presets)
/// or explicitly keep a clean human silhouette placeholder.
class ProfilePhotoPicker extends StatelessWidget {
  final String? selectedAvatarUrl;
  final ValueChanged<String?> onAvatarChanged;
  final String title;
  final String subtitle;

  const ProfilePhotoPicker({
    super.key,
    required this.selectedAvatarUrl,
    required this.onAvatarChanged,
    this.title = 'Profile Photo',
    this.subtitle = 'Use your real photo or keep placeholder',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasCustomPhoto =
        selectedAvatarUrl != null && selectedAvatarUrl!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161E2E) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF273244) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _openPickerSheet(context),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                UserAvatar(
                  imageUrl: selectedAvatarUrl,
                  radius: 28,
                  borderColor: hasCustomPhoto
                      ? AppTheme.primaryGreen
                      : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                  borderWidth: 2,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF161E2E) : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const AppSvg(
                      AppSvgIcon.camera,
                      size: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasCustomPhoto ? 'Real photo attached' : subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: hasCustomPhoto
                        ? AppTheme.primaryGreen
                        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                    fontWeight: hasCustomPhoto ? FontWeight.w600 : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => _openPickerSheet(context),
            icon: const AppSvg(
              AppSvgIcon.upload,
              size: 14,
              color: AppTheme.primaryTeal,
            ),
            label: Text(
              hasCustomPhoto ? 'Change' : 'Upload',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryTeal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFromDevice(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 640,
        imageQuality: 82,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
      final dataUri = 'data:image/$ext;base64,${base64Encode(bytes)}';
      onAvatarChanged(dataUri);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not access photo: $e'),
            backgroundColor: AppTheme.statusFlagged,
          ),
        );
      }
    }
  }

  void _openPickerSheet(BuildContext context) {
    final urlController = TextEditingController(
      text: (selectedAvatarUrl != null && selectedAvatarUrl!.startsWith('http'))
          ? selectedAvatarUrl!
          : '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161E2E) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Text(
                    'Choose Rider Photo',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upload your own photo, choose a rider portrait, or use the clean placeholder.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Device Upload Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickFromDevice(ctx, ImageSource.gallery),
                          icon: const AppSvg(AppSvgIcon.image, size: 17),
                          label: const Text('Gallery'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickFromDevice(ctx, ImageSource.camera),
                          icon: const AppSvg(AppSvgIcon.camera, size: 17),
                          label: const Text('Camera'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    'Or select a rider portrait',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 62,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: BikeCatalog.riderPortraitPresets.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, index) {
                        if (index == 0) {
                          final isPlaceholderSelected = selectedAvatarUrl == null ||
                              selectedAvatarUrl!.trim().isEmpty;
                          return GestureDetector(
                            onTap: () {
                              onAvatarChanged(null);
                              Navigator.pop(ctx);
                            },
                            child: Column(
                              children: [
                                UserAvatar(
                                  imageUrl: null,
                                  radius: 22,
                                  borderWidth: isPlaceholderSelected ? 2.5 : 1,
                                  borderColor: isPlaceholderSelected
                                      ? AppTheme.primaryGreen
                                      : const Color(0xFFCBD5E1),
                                ),
                                const SizedBox(height: 3),
                                const Text('Placeholder', style: TextStyle(fontSize: 10)),
                              ],
                            ),
                          );
                        }

                        final preset = BikeCatalog.riderPortraitPresets[index - 1];
                        final url = preset['url']!;
                        final isSelected = selectedAvatarUrl == url;
                        return GestureDetector(
                          onTap: () {
                            onAvatarChanged(url);
                            Navigator.pop(ctx);
                          },
                          child: Column(
                            children: [
                              UserAvatar(
                                imageUrl: url,
                                radius: 22,
                                borderWidth: isSelected ? 2.5 : 0,
                                borderColor: AppTheme.primaryGreen,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                preset['label']!,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: urlController,
                          decoration: const InputDecoration(
                            labelText: 'Or paste image URL',
                            hintText: 'https://...',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final trimmed = urlController.text.trim();
                          onAvatarChanged(trimmed.isEmpty ? null : trimmed);
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(64, 46),
                        ),
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
