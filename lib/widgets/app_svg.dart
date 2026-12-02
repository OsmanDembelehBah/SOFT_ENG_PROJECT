import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Crisp SVG icon set for TransitFlow SL loaded from real `.svg` files in `assets/icons/`.
enum AppSvgIcon {
  motorcycle,
  helmet,
  shieldCheck,
  shieldOutline,
  checkCircle,
  clock,
  alertTriangle,
  xCircle,
  home,
  homeFilled,
  receipt,
  receiptFilled,
  mapPin,
  mapPinFilled,
  barChart,
  barChartFilled,
  user,
  userPlaceholder,
  userCheck,
  bell,
  creditCard,
  wallet,
  calendar,
  gavel,
  fileText,
  search,
  plus,
  plusCircle,
  arrowLeft,
  arrowRight,
  chevronRight,
  menu,
  logout,
  switchHorizontal,
  eye,
  eyeOff,
  lock,
  phone,
  badge,
  camera,
  image,
  qrCode,
  share,
  download,
  info,
  megaphone,
  check,
  close,
  gauge,
  lightbulb,
  tire,
  wrench,
  layers,
  globe,
  google,
  mail,
  upload,
}

class AppSvg extends StatelessWidget {
  final AppSvgIcon icon;
  final double size;
  final Color? color;

  const AppSvg(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
  });

  static const Set<AppSvgIcon> _multicolorIcons = {
    AppSvgIcon.google,
  };

  static const Map<AppSvgIcon, String> _assetFiles = {
    AppSvgIcon.motorcycle: 'assets/icons/motorcycle.svg',
    AppSvgIcon.helmet: 'assets/icons/helmet.svg',
    AppSvgIcon.shieldCheck: 'assets/icons/shield_check.svg',
    AppSvgIcon.shieldOutline: 'assets/icons/shield_outline.svg',
    AppSvgIcon.checkCircle: 'assets/icons/check_circle.svg',
    AppSvgIcon.clock: 'assets/icons/clock.svg',
    AppSvgIcon.alertTriangle: 'assets/icons/alert_triangle.svg',
    AppSvgIcon.xCircle: 'assets/icons/x_circle.svg',
    AppSvgIcon.home: 'assets/icons/home.svg',
    AppSvgIcon.homeFilled: 'assets/icons/home_filled.svg',
    AppSvgIcon.receipt: 'assets/icons/receipt.svg',
    AppSvgIcon.receiptFilled: 'assets/icons/receipt_filled.svg',
    AppSvgIcon.mapPin: 'assets/icons/map_pin.svg',
    AppSvgIcon.mapPinFilled: 'assets/icons/map_pin_filled.svg',
    AppSvgIcon.barChart: 'assets/icons/bar_chart.svg',
    AppSvgIcon.barChartFilled: 'assets/icons/bar_chart_filled.svg',
    AppSvgIcon.user: 'assets/icons/user.svg',
    AppSvgIcon.userPlaceholder: 'assets/icons/user_placeholder.svg',
    AppSvgIcon.userCheck: 'assets/icons/user_check.svg',
    AppSvgIcon.bell: 'assets/icons/bell.svg',
    AppSvgIcon.creditCard: 'assets/icons/credit_card.svg',
    AppSvgIcon.wallet: 'assets/icons/wallet.svg',
    AppSvgIcon.calendar: 'assets/icons/calendar.svg',
    AppSvgIcon.gavel: 'assets/icons/gavel.svg',
    AppSvgIcon.fileText: 'assets/icons/file_text.svg',
    AppSvgIcon.search: 'assets/icons/search.svg',
    AppSvgIcon.plus: 'assets/icons/plus.svg',
    AppSvgIcon.plusCircle: 'assets/icons/plus_circle.svg',
    AppSvgIcon.arrowLeft: 'assets/icons/arrow_left.svg',
    AppSvgIcon.arrowRight: 'assets/icons/arrow_right.svg',
    AppSvgIcon.chevronRight: 'assets/icons/chevron_right.svg',
    AppSvgIcon.menu: 'assets/icons/menu.svg',
    AppSvgIcon.logout: 'assets/icons/logout.svg',
    AppSvgIcon.switchHorizontal: 'assets/icons/switch_horizontal.svg',
    AppSvgIcon.eye: 'assets/icons/eye.svg',
    AppSvgIcon.eyeOff: 'assets/icons/eye_off.svg',
    AppSvgIcon.lock: 'assets/icons/lock.svg',
    AppSvgIcon.phone: 'assets/icons/phone.svg',
    AppSvgIcon.badge: 'assets/icons/badge.svg',
    AppSvgIcon.camera: 'assets/icons/camera.svg',
    AppSvgIcon.image: 'assets/icons/image.svg',
    AppSvgIcon.qrCode: 'assets/icons/qr_code.svg',
    AppSvgIcon.share: 'assets/icons/share.svg',
    AppSvgIcon.download: 'assets/icons/download.svg',
    AppSvgIcon.info: 'assets/icons/info.svg',
    AppSvgIcon.megaphone: 'assets/icons/megaphone.svg',
    AppSvgIcon.check: 'assets/icons/check.svg',
    AppSvgIcon.close: 'assets/icons/close.svg',
    AppSvgIcon.gauge: 'assets/icons/gauge.svg',
    AppSvgIcon.lightbulb: 'assets/icons/lightbulb.svg',
    AppSvgIcon.tire: 'assets/icons/tire.svg',
    AppSvgIcon.wrench: 'assets/icons/wrench.svg',
    AppSvgIcon.layers: 'assets/icons/layers.svg',
    AppSvgIcon.globe: 'assets/icons/globe.svg',
    AppSvgIcon.google: 'assets/icons/google.svg',
    AppSvgIcon.mail: 'assets/icons/mail.svg',
    AppSvgIcon.upload: 'assets/icons/upload.svg',
  };

  @override
  Widget build(BuildContext context) {
    final assetPath = _assetFiles[icon] ?? 'assets/icons/info.svg';
    final isMulticolor = _multicolorIcons.contains(icon) && color == null;
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        assetPath,
        width: size,
        height: size,
        colorFilter: isMulticolor
            ? null
            : ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      ),
    );
  }
}
