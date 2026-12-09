import 'package:flutter/gestures.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Shared colors and widgets for Sign In / Sign Up screens.
abstract final class AuthColors {
  static const primaryDark = Color(0xFF005341);
  static const primary = Color(0xFF43A047);
  static const link = Color(0xFF2563EB);
  static const title = Color(0xFF111827);
  static const subtitle = Color(0xFF6B7280);
  static const fieldBorder = Color(0xFF9CA3AF);
  static const bodyBackground = Color(0xFFFFFFFF);
  static const fieldFill = Color(0xFFF9FAFB);
}

/// Full-screen auth layout (no green app bar) so it matches the reference mock.
class AuthScreenShell extends StatelessWidget {
  const AuthScreenShell({
    super.key,
    required this.child,
    this.onBack,
  });

  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.bodyBackground,
      body: SafeArea(
        child: child,
      ),
    );
  }
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        child: InkWell(
          onTap: onPressed ?? () => Navigator.maybePop(context),
          borderRadius: BorderRadius.circular(12),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(CupertinoIcons.back, size: 22, color: AuthColors.title),
          ),
        ),
      ),
    );
  }
}

class AuthPageHeader extends StatelessWidget {
  const AuthPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AuthColors.title,
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            color: AuthColors.subtitle,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffix,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputAction? textInputAction;

  static const _fieldRadius = 28.0;

  static InputDecorationTheme _authFieldTheme(BuildContext context) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_fieldRadius),
      borderSide: const BorderSide(color: AuthColors.fieldBorder),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: AuthColors.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      hintStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        color: Colors.grey.shade500,
      ),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: AuthColors.primaryDark, width: 1.5),
      ),
      errorBorder: outline.copyWith(
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: outline.copyWith(
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AuthColors.title,
          ),
        ),
        const SizedBox(height: 10),
        Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: _authFieldTheme(context),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: obscureText,
            textInputAction: textInputAction,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: prefixIcon == null
                  ? null
                  : Icon(prefixIcon, color: AuthColors.subtitle, size: 22),
              suffixIcon: suffix,
            ),
          ),
        ),
      ],
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthColors.primaryDark,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AuthColors.primaryDark.withValues(alpha: 0.45),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.text,
    required this.onTap,
    this.alignment = Alignment.centerRight,
  });

  final String text;
  final VoidCallback onTap;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: AuthColors.link,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class AuthFooterPrompt extends StatelessWidget {
  const AuthFooterPrompt({
    super.key,
    required this.leading,
    required this.actionLabel,
    required this.onAction,
  });

  final String leading;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        text: TextSpan(
          text: leading,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: AuthColors.subtitle,
          ),
          children: [
            TextSpan(
              text: actionLabel,
              style: const TextStyle(
                color: AuthColors.link,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = onAction,
            ),
          ],
        ),
      ),
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey.shade400)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Or',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AuthColors.subtitle,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey.shade400)),
      ],
    );
  }
}

/// Shown when Google / Apple sign-in is not enabled yet.
void showAuthSocialComingSoon(BuildContext context, String provider) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$provider sign-in is coming soon.'),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class _AuthSoonBadge extends StatelessWidget {
  const _AuthSoonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AuthColors.fieldFill,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Text(
        'Soon',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AuthColors.subtitle,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    super.key,
    required this.onPressed,
    this.compact = false,
    this.comingSoon = false,
  });

  final VoidCallback? onPressed;
  final bool compact;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    final label = compact ? 'Google' : 'Continue with Google';
    final labelColor =
        comingSoon ? AuthColors.subtitle : Colors.grey.shade900;

    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Opacity(
          opacity: comingSoon ? 0.55 : 1,
          child: Image.asset('assets/google_icon0.png', width: 22, height: 22),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: compact ? 14 : 16,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
        if (comingSoon) const _AuthSoonBadge(),
      ],
    );

    return SizedBox(
      width: compact ? null : double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: comingSoon
            ? () => showAuthSocialComingSoon(context, 'Google')
            : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: comingSoon ? AuthColors.fieldFill : Colors.white,
          side: BorderSide(
            color: comingSoon ? Colors.grey.shade300 : Colors.grey.shade400,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: child,
      ),
    );
  }
}

class AuthAppleButton extends StatelessWidget {
  const AuthAppleButton({
    super.key,
    required this.onPressed,
    this.comingSoon = false,
  });

  final VoidCallback? onPressed;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    final fg = comingSoon ? AuthColors.subtitle : Colors.black;

    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: comingSoon
            ? () => showAuthSocialComingSoon(context, 'Apple')
            : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: comingSoon ? AuthColors.fieldFill : Colors.white,
          side: BorderSide(
            color: comingSoon ? Colors.grey.shade300 : Colors.grey.shade400,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.apple, size: 22, color: fg),
            const SizedBox(width: 8),
            Text(
              'Apple',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
            if (comingSoon) const _AuthSoonBadge(),
          ],
        ),
      ),
    );
  }
}

class AuthLoadingOverlay extends StatelessWidget {
  const AuthLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.45),
      child: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}