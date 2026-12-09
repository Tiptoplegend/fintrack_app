import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fintrack_app/providers/theme.dart';

/// Fundelyn logo and wordmark.
abstract final class FundelynBrand {
  static const Color brandDark = AppColors.brandDark;
  static const Color brandGreen = AppColors.brandGreen;

  static const String markOnDark = 'assets/brand/mark_on_dark.svg';
  static const String markOnLight = 'assets/brand/mark_on_light.svg';
  static const String layerBottom = 'assets/brand/mark_layer_bottom.svg';
  static const String layerTop = 'assets/brand/mark_layer_top.svg';
  static const String layerSwoosh = 'assets/brand/mark_layer_swoosh.svg';

  static const String iconPrimary = 'assets/brand/icon_primary.png';
  static const String iconLight = 'assets/brand/icon_light.png';
  static const String iconMono = 'assets/brand/icon_mono.png';
  static const String lockupRaster = 'assets/brand/lockup.png';

  /// Matches the dark green inside `icon_primary` (splash + icon tile).
  static const Color splashIconGreen = Color(0xFF00523C);
}

enum FundelynMarkVariant { onDarkBackground, onLightBackground }

/// Static F mark (SVG).
class FundelynMark extends StatelessWidget {
  const FundelynMark({
    super.key,
    this.size = 120,
    this.variant = FundelynMarkVariant.onDarkBackground,
  });

  final double size;
  final FundelynMarkVariant variant;

  @override
  Widget build(BuildContext context) {
    final asset = variant == FundelynMarkVariant.onDarkBackground
        ? FundelynBrand.markOnDark
        : FundelynBrand.markOnLight;
    return SvgPicture.asset(asset, width: size, height: size);
  }
}

/// Full lockup: mark + divider + “Fundelyn”.
class FundelynLockup extends StatelessWidget {
  const FundelynLockup({
    super.key,
    this.height = 56,
    this.onDarkBackground = true,
  });

  final double height;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final markSize = height * 1.05;
    final textColor =
        onDarkBackground ? Colors.white : FundelynBrand.brandDark;
    final dividerColor = onDarkBackground
        ? Colors.white.withValues(alpha: 0.35)
        : Colors.black.withValues(alpha: 0.12);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FundelynMark(
          size: markSize,
          variant: onDarkBackground
              ? FundelynMarkVariant.onDarkBackground
              : FundelynMarkVariant.onLightBackground,
        ),
        SizedBox(width: height * 0.22),
        Container(
          width: 1.5,
          height: height * 0.72,
          color: dividerColor,
        ),
        SizedBox(width: height * 0.28),
        Text(
          'Fundelyn',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: height * 0.62,
            height: 1,
            letterSpacing: -0.5,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

/// Splash: 3D brand app icon — clipped (no JPEG white matte), gentle intro animation.
class FundelynMarkAnimated extends StatefulWidget {
  const FundelynMarkAnimated({
    super.key,
    this.size = 118,
    this.controller,
  });

  /// ~118pt keeps `icon_primary.png` (~295px) sharp on 3× devices.
  final double size;
  final AnimationController? controller;

  @override
  State<FundelynMarkAnimated> createState() => _FundelynMarkAnimatedState();
}

class _FundelynMarkAnimatedState extends State<FundelynMarkAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController _ownedController;
  late bool _ownsController;

  late Animation<double> _fadeIn;
  late Animation<double> _scaleIn;
  late Animation<double> _lift;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ownedController = widget.controller ??
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1400),
        );

    if (_ownsController) {
      _ownedController.forward();
    }

    _bindAnimations(_ownedController);
  }

  AnimationController get _activeController =>
      widget.controller ?? _ownedController;

  void _bindAnimations(AnimationController controller) {
    _fadeIn = CurvedAnimation(
      parent: controller,
      curve: const Interval(0, 0.55, curve: Curves.easeOut),
    );
    _scaleIn = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.08, 0.85, curve: Curves.easeOutBack),
    );
    _lift = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.2, 1, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didUpdateWidget(covariant FundelynMarkAnimated oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (_ownsController) {
        _ownedController.dispose();
      }
      _ownsController = widget.controller == null;
      _ownedController = widget.controller ??
          AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1400),
          );
      if (_ownsController) {
        _ownedController.forward();
      }
      _bindAnimations(_ownedController);
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _ownedController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.size;
    final radius = side * 0.223;

    return AnimatedBuilder(
      animation: _activeController,
      builder: (context, _) {
        final fade = _fadeIn.value.clamp(0.0, 1.0);
        final scale = 0.78 + 0.22 * _scaleIn.value;
        final liftY = 10 * (1 - _lift.value);

        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, liftY),
            child: Transform.scale(
              scale: scale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Image.asset(
                  FundelynBrand.iconPrimary,
                  width: side,
                  height: side,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}