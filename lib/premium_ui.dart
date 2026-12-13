import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main.dart';

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);

class PremiumBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool safeArea;
  final bool scrollable;

  const PremiumBackground({
    super.key,
    required this.child,
    this.padding,
    this.safeArea = true,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? EdgeInsets.zero,
      child: child,
    );

    return Stack(
      children: [
        const _DarkAmbientBackground(),
        safeArea
            ? SafeArea(
                child: scrollable
                    ? SingleChildScrollView(child: content)
                    : content,
              )
            : scrollable
                ? SingleChildScrollView(child: content)
                : content,
      ],
    );
  }
}

class _DarkAmbientBackground extends StatelessWidget {
  const _DarkAmbientBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0E0807),
                  Color(0xFF1B0F0C),
                  Color(0xFF271711),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -100,
          child: _orb(260, kGold.withOpacity(.14)),
        ),
        Positioned(
          top: 190,
          left: -130,
          child: _orb(300, kCoffee.withOpacity(.12)),
        ),
        Positioned(
          bottom: -140,
          right: -120,
          child: _orb(320, kMocha.withOpacity(.10)),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.08),
            ),
          ),
        ),
      ],
    );
  }

  Widget _orb(double size, Color color) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 55, sigmaY: 55),
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool animated;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 28,
    this.color,
    this.animated = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? kCard.withOpacity(.72),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(.07)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.22),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    return animated
        ? card.animate().fadeIn(duration: 420.ms).slideY(begin: .08)
        : card;
  }
}

class PremiumButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;

  const PremiumButton({
    super.key,
    required this.text,
    required this.onTap,
    this.icon,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kGold, kCoffee, Color(0xFF6B3F28)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: kGold.withOpacity(.18),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 20),
                  gapW(9),
                ],
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconColor = kGold,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBox(icon: icon, color: iconColor, size: 50),
        gapW(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.title(title, size: 20),
              gap(4),
              AppText.body(subtitle, size: 12),
            ],
          ),
        ),
      ],
    );
  }
}

class IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  const IconBox({
    super.key,
    required this.icon,
    required this.color,
    this.size = 46,
    this.iconSize = 23,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(size * .36),
        border: Border.all(color: color.withOpacity(.16)),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final bool active;
  final String activeText;
  final String passiveText;

  const StatusBadge({
    super.key,
    required this.active,
    this.activeText = 'Hazır',
    this.passiveText = 'Tükendi',
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? kMint : kSoftRed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withOpacity(.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: color,
            size: 15,
          ),
          gapW(6),
          Text(
            active ? activeText : passiveText,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class AppText {
  static Widget title(
    String value, {
    double size = 24,
    int? maxLines,
    TextAlign? align,
  }) {
    return Text(
      value,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textAlign: align,
      style: TextStyle(
        color: kCream,
        fontSize: size,
        fontWeight: FontWeight.w900,
        letterSpacing: -.35,
        height: 1.08,
      ),
    );
  }

  static Widget body(
    String value, {
    double size = 13,
    int? maxLines,
    TextAlign? align,
    Color? color,
  }) {
    return Text(
      value,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textAlign: align,
      style: TextStyle(
        color: color ?? kLatte.withOpacity(.72),
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    );
  }

  static Widget label(
    String value, {
    double size = 12,
    Color? color,
  }) {
    return Text(
      value,
      style: TextStyle(
        color: color ?? kCream,
        fontSize: size,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class PremiumInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;

  const PremiumInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: kCream,
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: kGold, size: 20),
      ),
    );
  }
}

class PremiumFormField extends StatelessWidget {
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final FormFieldSetter<String> onSaved;
  final FormFieldValidator<String> validator;

  const PremiumFormField({
    super.key,
    required this.hint,
    required this.icon,
    required this.onSaved,
    required this.validator,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: obscureText,
      keyboardType: keyboardType,
      onSaved: onSaved,
      validator: validator,
      style: const TextStyle(
        color: kCream,
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: kGold, size: 20),
      ),
    );
  }
}

Widget premiumDivider(String text) {
  return Row(
    children: [
      Expanded(child: Divider(color: Colors.white.withOpacity(.08))),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          style: TextStyle(
            color: kLatte.withOpacity(.55),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      Expanded(child: Divider(color: Colors.white.withOpacity(.08))),
    ],
  );
}

Widget premiumChip({
  required String label,
  required bool selected,
  VoidCallback? onTap,
  IconData? icon,
}) {
  return GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: selected
            ? const LinearGradient(colors: [kGold, kCoffee])
            : null,
        color: selected ? null : kCardSoft.withOpacity(.78),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: selected ? kGold.withOpacity(.28) : Colors.white.withOpacity(.07),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: selected ? Colors.white : kLatte,
              size: 15,
            ),
            gapW(6),
          ],
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : kCream.withOpacity(.82),
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget appLogoBox({double size = 74}) {
  return Container(
    height: size,
    width: size,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [kGold, kCoffee, kEspresso],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(size * .34),
      boxShadow: [
        BoxShadow(
          color: kGold.withOpacity(.20),
          blurRadius: 28,
          offset: const Offset(0, 16),
        ),
      ],
    ),
    child: Icon(
      Icons.local_cafe_rounded,
      color: Colors.white,
      size: size * .50,
    ),
  );
}