import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

// =====================================================================
//  BACKGROUND: STARRY SKY + NEBULA
// =====================================================================
class StarfieldBackground extends StatefulWidget {
  final Widget child;
  final bool animate;

  const StarfieldBackground({
    super.key,
    required this.child,
    this.animate = true,
  });

  @override
  State<StarfieldBackground> createState() => _StarfieldBackgroundState();
}

class _StarfieldBackgroundState extends State<StarfieldBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _ctrl.repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Purple & blue nebulae
          const Positioned(
            top: -120,
            right: -100,
            child: _Nebula(size: 360, color: Color(0xFF5B3FA8)),
          ),
          const Positioned(
            bottom: -140,
            left: -120,
            child: _Nebula(size: 380, color: Color(0xFF1F4F8F)),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _StarPainter(_ctrl)),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Nebula extends StatelessWidget {
  final double size;
  final Color color;

  const _Nebula({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.38),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.anim) : super(repaint: anim);

  final Animation<double> anim;

  static final List<(double, double, double, double)> _stars = () {
    final rnd = math.Random(7);
    return List.generate(
      90,
      (_) => (
        rnd.nextDouble(),
        rnd.nextDouble(),
        rnd.nextDouble() * 1.3 + 0.3,
        rnd.nextDouble(),
      ),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final t = anim.value * 2 * math.pi;
    for (final (x, y, r, phase) in _stars) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t + phase * 12));
      paint.color = Colors.white.withValues(alpha: 0.75 * twinkle);
      final c = Offset(x * size.width, y * size.height);
      canvas.drawCircle(c, r, paint);
      // Large stars get a cross sparkle
      if (r > 1.4) {
        paint.color = AppTheme.goldLight.withValues(alpha: 0.35 * twinkle);
        paint.strokeWidth = 0.6;
        canvas.drawLine(c.translate(-r * 3, 0), c.translate(r * 3, 0), paint);
        canvas.drawLine(c.translate(0, -r * 3), c.translate(0, r * 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => false;
}

// =====================================================================
//  PANELS / CARDS
// =====================================================================
/// Dark glass panel with cut corners and a thin gold border.
class HsrPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double cut;
  final Color borderColor;
  final Color? glowColor;
  final Gradient gradient;

  const HsrPanel({
    super.key,
    required this.child,
    this.padding,
    this.cut = 14,
    this.borderColor = AppTheme.cardBorder,
    this.glowColor,
    this.gradient = AppTheme.cardGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: ShapeDecoration(
        gradient: gradient,
        shape: AppTheme.chamfer(
          cut: cut,
          side: BorderSide(color: borderColor),
        ),
        shadows: [
          AppTheme.shadowMd,
          if (glowColor != null) AppTheme.glow(glowColor!, alpha: 0.18),
        ],
      ),
      child: child,
    );
  }
}

/// Legacy name, kept for compatibility.
class GlowCard extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final double glowRadius;
  final EdgeInsetsGeometry? padding;

  const GlowCard({
    super.key,
    required this.child,
    this.glowColor = AppTheme.accent,
    this.glowRadius = 12,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return HsrPanel(padding: padding, glowColor: glowColor, child: child);
  }
}

// =====================================================================
//  BUTTONS
// =====================================================================
enum HsrButtonStyle { cream, gold, ghost, danger }

/// Cream pill button with a round icon on the left, game-menu style.
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;
  final HsrButtonStyle style;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 50,
    this.icon,
    this.style = HsrButtonStyle.cream,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    final (Gradient? gradient, Color? fill, Color fg, BorderSide side) =
        switch (style) {
          HsrButtonStyle.cream => (
            AppTheme.creamGradient,
            null,
            AppTheme.ink,
            BorderSide.none,
          ),
          HsrButtonStyle.gold => (
            AppTheme.primaryGradient,
            null,
            AppTheme.ink,
            BorderSide.none,
          ),
          HsrButtonStyle.ghost => (
            null,
            const Color(0x14FFFFFF),
            AppTheme.textPrimary,
            const BorderSide(color: AppTheme.cardBorder),
          ),
          HsrButtonStyle.danger => (
            null,
            AppTheme.error.withValues(alpha: 0.12),
            AppTheme.error,
            BorderSide(color: AppTheme.error.withValues(alpha: 0.6)),
          ),
        };

    return Opacity(
      opacity: enabled || isLoading ? 1 : 0.45,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            gradient: gradient,
            color: fill,
            shape: StadiumBorder(side: side),
            shadows: enabled && gradient != null
                ? [AppTheme.glow(AppTheme.gold, alpha: 0.25, blur: 16)]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: enabled ? onPressed : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    // Icon circle on the left
                    Container(
                      width: height - 16,
                      height: height - 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: fg.withValues(alpha: 0.1),
                        border: Border.all(color: fg.withValues(alpha: 0.35)),
                      ),
                      child: isLoading
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: fg,
                              ),
                            )
                          : Icon(
                              icon ?? Icons.radio_button_checked_rounded,
                              size: 16,
                              color: fg,
                            ),
                    ),
                    Expanded(
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.buttonText.copyWith(color: fg),
                      ),
                    ),
                    SizedBox(width: height - 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small round icon button (back, close, etc.).
class HsrIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final String? tooltip;

  const HsrIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.color = AppTheme.textPrimary,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: const Color(0x1AFFFFFF),
      shape: const CircleBorder(side: BorderSide(color: AppTheme.lineSoft)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 19, color: color),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

// =====================================================================
//  TEXT & DECORATION
// =====================================================================
/// Small diamond used as a title ornament.
class Diamond extends StatelessWidget {
  final double size;
  final Color color;
  final bool filled;

  const Diamond({
    super.key,
    this.size = 8,
    this.color = AppTheme.gold,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? color : null,
          border: Border.all(color: color, width: 1),
        ),
      ),
    );
  }
}

/// Fading gold line with a diamond in the middle.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key});

  @override
  Widget build(BuildContext context) {
    Widget line(bool reverse) => Expanded(
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: reverse
                ? [AppTheme.gold.withValues(alpha: 0.6), Colors.transparent]
                : [Colors.transparent, AppTheme.gold.withValues(alpha: 0.6)],
          ),
        ),
      ),
    );
    return Row(
      children: [
        line(false),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Diamond(size: 6, filled: false),
        ),
        line(true),
      ],
    );
  }
}

/// Page title: small gold eyebrow + large wide-tracked title.
class PageTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;

  const PageTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Diamond(size: 6),
                  const SizedBox(width: 8),
                  Text(eyebrow.toUpperCase(), style: AppTheme.eyebrow),
                ],
              ),
              const SizedBox(height: 6),
              Text(title, style: AppTheme.headingLarge),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 18, color: AppTheme.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle!, style: AppTheme.caption),
                ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

class RarityStars extends StatelessWidget {
  final int stars;
  final double size;

  const RarityStars({super.key, required this.stars, this.size = 12});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.rarityColors(stars).$1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        stars,
        (_) => Icon(
          Icons.star_rounded,
          size: size,
          color: color,
          shadows: [Shadow(color: color, blurRadius: 6)],
        ),
      ),
    );
  }
}

IconData resourceTypeIcon(String type) {
  switch (type) {
    case ResourceType.lightCone:
      return Icons.style_rounded;
    case ResourceType.stellarJade:
      return Icons.diamond_rounded;
    case ResourceType.trailblazePower:
      return Icons.bolt_rounded;
    case ResourceType.relics:
      return Icons.shield_moon_rounded;
    case ResourceType.credits:
      return Icons.toll_rounded;
    case ResourceType.honkaiStarRail:
      return Icons.confirmation_number_rounded;
    default:
      return Icons.auto_awesome_rounded;
  }
}

/// True for in-game item icons / Light Cone art (transparent PNGs that should
/// be shown whole on a backdrop, not cropped like a photo).
bool isGameArt(String url) => url.contains('/StarRailRes/');

/// Network image with a themed placeholder.
///
/// Photos fill the box (cover). In-game icons and Light Cone art are shown
/// whole, centered on a soft glow tinted with [glow] (defaults to gold).
class NetImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final String? type;
  final Color? glow;
  final Alignment alignment;

  const NetImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.type,
    this.glow,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
      width: width,
      height: height,
      color: AppTheme.panelHi,
      alignment: Alignment.center,
      child: Icon(
        resourceTypeIcon(type ?? ''),
        color: AppTheme.gold.withValues(alpha: 0.5),
        size: 28,
      ),
    );
    if (url.isEmpty) return fallback();

    if (!isGameArt(url)) {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: (_, _, _) => fallback(),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback(),
      );
    }

    final tint = glow ?? AppTheme.gold;
    final isLightCone = url.contains('light_cone');
    return SizedBox(
      width: width,
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final shortest = box.biggest.shortestSide.isFinite
              ? box.biggest.shortestSide
              : 120.0;
          // Item icons are 128px: keep them crisp instead of upscaling.
          final maxSide = isLightCone ? double.infinity : 150.0;
          final pad = shortest * (isLightCone ? 0.06 : 0.14);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(alignment.x * 0.55, -0.1),
                radius: 0.85,
                colors: [
                  tint.withValues(alpha: 0.32),
                  tint.withValues(alpha: 0.08),
                  AppTheme.bgNavy,
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Align(
                alignment: alignment,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxSide,
                    maxHeight: maxSide,
                  ),
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => Icon(
                      resourceTypeIcon(type ?? ''),
                      color: tint.withValues(alpha: 0.6),
                      size: 28,
                    ),
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                        ? child
                        : Icon(
                            resourceTypeIcon(type ?? ''),
                            color: tint.withValues(alpha: 0.35),
                            size: 28,
                          ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// =====================================================================
//  PRODUCT CARD (Warp-result card style)
// =====================================================================
class ResourceCard extends StatelessWidget {
  final Resource resource;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;

  const ResourceCard({
    super.key,
    required this.resource,
    required this.onTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final stars = resource.rarity;
    final (light, deep) = AppTheme.rarityColors(stars);
    final out = resource.stock <= 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: ShapeDecoration(
          shape: AppTheme.chamfer(
            cut: 16,
            side: BorderSide(color: light.withValues(alpha: 0.45)),
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [deep.withValues(alpha: 0.55), AppTheme.panelSolid],
          ),
          shadows: [AppTheme.glow(light, alpha: 0.15, blur: 14)],
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: AppTheme.chamfer(cut: 16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image + rarity overlay
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColorFiltered(
                      colorFilter: out
                          ? const ColorFilter.mode(
                              Colors.grey,
                              BlendMode.saturation,
                            )
                          : const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.dst,
                            ),
                      child: NetImage(
                        url: resource.image,
                        type: resource.type,
                        glow: light,
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            deep.withValues(alpha: 0.25),
                            AppTheme.panelSolid,
                          ],
                          stops: const [0.4, 0.75, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _TypeBadge(type: resource.type, color: light),
                    ),
                    if (out)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          color: Colors.black54,
                          child: const Text(
                            'SOLD OUT',
                            style: TextStyle(
                              color: AppTheme.error,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 10,
                      bottom: 4,
                      child: RarityStars(stars: stars, size: 13),
                    ),
                  ],
                ),
              ),
              // Rarity color strip
              Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [light, light.withValues(alpha: 0)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatRupiah(resource.price),
                                style: const TextStyle(
                                  color: AppTheme.goldLight,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                out ? 'Out of stock' : 'Stock ${resource.stock}',
                                style: AppTheme.caption.copyWith(
                                  color: out
                                      ? AppTheme.error
                                      : resource.stock <= 5
                                      ? AppTheme.warning
                                      : AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (onAddToCart != null)
                          Material(
                            color: out
                                ? Colors.transparent
                                : AppTheme.gold.withValues(alpha: 0.15),
                            shape: CircleBorder(
                              side: BorderSide(
                                color: out ? AppTheme.textMuted : AppTheme.gold,
                              ),
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: out ? null : onAddToCart,
                              child: Padding(
                                padding: const EdgeInsets.all(7),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: out
                                      ? AppTheme.textMuted
                                      : AppTheme.goldLight,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String type;
  final Color color;

  const _TypeBadge({required this.type, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: ShapeDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        shape: AppTheme.chamfer(
          cut: 5,
          side: BorderSide(color: color.withValues(alpha: 0.6)),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resourceTypeIcon(type), size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            type,
            style: TextStyle(
              color: color,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  FORM
// =====================================================================
class CustomTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int maxLines;
  final String? errorText;
  final TextStyle? textStyle;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? prefixIconColor;
  final Color? suffixIconColor;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  const CustomTextField({
    super.key,
    required this.label,
    this.hint,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.errorText,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.errorStyle,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.prefixIconColor,
    this.suffixIconColor,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.obscureText && !_showPassword,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      onChanged: widget.onChanged,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      cursorColor: AppTheme.gold,
      style:
          widget.textStyle ??
          const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        labelStyle: widget.labelStyle,
        hintStyle: widget.hintStyle,
        errorText: widget.errorText,
        errorStyle: widget.errorStyle,
        fillColor: widget.fillColor,
        prefixIcon: widget.prefixIcon != null
            ? Icon(
                widget.prefixIcon,
                color: widget.prefixIconColor ?? AppTheme.gold,
                size: 20,
              )
            : null,
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: widget.suffixIconColor ?? AppTheme.textSecondary,
                  size: 20,
                ),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              )
            : widget.suffix,
        enabledBorder: widget.borderColor == null
            ? null
            : OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: widget.borderColor!),
              ),
        focusedBorder: widget.focusedBorderColor == null
            ? null
            : OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(
                  color: widget.focusedBorderColor!,
                  width: 1.4,
                ),
              ),
      ),
    );
  }
}

/// Game-style error/info message box.
class NoticeBox extends StatelessWidget {
  final String message;
  final bool isError;
  final VoidCallback? onRetry;

  const NoticeBox({
    super.key,
    required this.message,
    this.isError = true,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppTheme.error : AppTheme.info;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.1),
        shape: AppTheme.chamfer(
          cut: 8,
          side: BorderSide(color: color.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 13, height: 1.35),
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('RETRY')),
        ],
      ),
    );
  }
}

class CustomFormCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? errorMessage;
  final List<Widget> children;
  final VoidCallback? onSubmit;
  final String submitText;
  final IconData? submitIcon;
  final bool isLoading;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final TextStyle? errorStyle;
  final Color borderColor;
  final EdgeInsetsGeometry padding;

  const CustomFormCard({
    super.key,
    required this.title,
    this.subtitle,
    this.errorMessage,
    required this.children,
    this.onSubmit,
    this.submitText = 'Submit',
    this.submitIcon,
    this.isLoading = false,
    this.titleStyle,
    this.subtitleStyle,
    this.errorStyle,
    this.borderColor = AppTheme.cardBorder,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 22),
  });

  @override
  Widget build(BuildContext context) {
    return HsrPanel(
      padding: padding,
      cut: 18,
      borderColor: borderColor,
      glowColor: AppTheme.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Diamond(size: 7),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style:
                      titleStyle ??
                      const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 17),
              child: Text(
                subtitle!,
                style: subtitleStyle ?? AppTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: 16),
          const OrnamentDivider(),
          if (errorMessage != null) ...[
            const SizedBox(height: 16),
            NoticeBox(message: errorMessage!),
          ],
          if (children.isNotEmpty) ...[const SizedBox(height: 18), ...children],
          const SizedBox(height: 24),
          GradientButton(
            text: submitText,
            onPressed: onSubmit,
            isLoading: isLoading,
            icon: submitIcon ?? Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  FILTER CHIPS, BADGES, EMPTY STATES
// =====================================================================
class TypeFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const TypeFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppTheme.ink : AppTheme.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: ShapeDecoration(
          gradient: isSelected ? AppTheme.creamGradient : null,
          color: isSelected ? null : const Color(0x14FFFFFF),
          shape: StadiumBorder(
            side: BorderSide(
              color: isSelected ? Colors.transparent : AppTheme.lineSoft,
            ),
          ),
          shadows: isSelected
              ? [AppTheme.glow(AppTheme.cream, alpha: 0.25, blur: 10)]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color orderStatusColor(String status) {
  switch (status) {
    case OrderStatus.pending:
      return AppTheme.warning;
    case OrderStatus.processing:
      return AppTheme.info;
    case OrderStatus.completed:
      return AppTheme.success;
    case OrderStatus.cancelled:
      return AppTheme.error;
    default:
      return AppTheme.textSecondary;
  }
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = orderStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: c.withValues(alpha: 0.12),
        shape: AppTheme.chamfer(
          cut: 5,
          side: BorderSide(color: c.withValues(alpha: 0.6)),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Diamond(size: 5, color: c),
          const SizedBox(width: 6),
          Text(
            OrderStatus.label(status),
            style: TextStyle(
              color: c,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.gold.withValues(alpha: 0.35),
                ),
                gradient: RadialGradient(
                  colors: [
                    AppTheme.gold.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Icon(icon, size: 40, color: AppTheme.goldLight),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: AppTheme.headingSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

// =====================================================================
//  BOTTOM NAVIGATION
// =====================================================================
class HsrNavItem {
  final IconData icon;
  final String label;
  final int badge;

  const HsrNavItem(this.icon, this.label, {this.badge = 0});
}

class HsrBottomNav extends StatelessWidget {
  final List<HsrNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HsrBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.bgNavy.withValues(alpha: 0.92),
            AppTheme.bgDeep,
          ],
        ),
        border: Border(
          top: BorderSide(color: AppTheme.gold.withValues(alpha: 0.25)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _navButton(items[i], i == currentIndex, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navButton(HsrNavItem item, bool selected, int index) {
    final color = selected ? AppTheme.goldLight : AppTheme.textMuted;
    return InkWell(
      onTap: () => onTap(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: selected ? 1 : 0,
            child: const Diamond(size: 5),
          ),
          const SizedBox(height: 5),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                item.icon,
                color: color,
                size: 22,
                shadows: selected
                    ? [const Shadow(color: AppTheme.gold, blurRadius: 12)]
                    : null,
              ),
              if (item.badge > 0)
                Positioned(
                  right: -8,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.badge}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  SNACKBAR
// =====================================================================
void showHsrSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: error ? AppTheme.error : AppTheme.success,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
}
