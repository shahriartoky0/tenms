import 'package:flutter/material.dart';

/// A bundled raster image (png / jpg / jpeg / webp / gif) from `AppAssets`.
///
/// Decodes at display size rather than the source size (the bundled
/// illustrations are 1024 px), clips to [borderRadius] if given, and shows a
/// "no image" icon instead of crashing for an unsupported file or a failed
/// load. Decorative (hidden from screen readers) unless [semanticLabel] is set.
class AppAssetImage extends StatelessWidget {
  const AppAssetImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.color,
    this.semanticLabel,
    this.borderRadius,
    this.dimInDark = false,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Tints the image (blend mode `srcIn`); also the fallback icon's colour.
  final Color? color;
  final String? semanticLabel;
  final BorderRadius? borderRadius;

  /// Darkens the picture in a dark theme, so illustrations painted on pale
  /// backgrounds don't glow. Not for the brand logo.
  final bool dimInDark;

  /// RGB × 0.7, alpha untouched.
  static const _dim = ColorFilter.matrix([
    0.7, 0, 0, 0, 0, //
    0, 0.7, 0, 0, 0, //
    0, 0, 0.7, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  static const _raster = {'png', 'jpg', 'jpeg', 'webp', 'gif'};

  @override
  Widget build(BuildContext context) {
    final extension = path.contains('.')
        ? path.split('.').last.toLowerCase()
        : '';
    if (!_raster.contains(extension)) return _fallback();

    final w = width;
    final image = Image.asset(
      path,
      width: w,
      height: height,
      fit: fit,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      cacheWidth: (w != null && w.isFinite)
          ? (w * MediaQuery.devicePixelRatioOf(context)).round()
          : null,
      errorBuilder: (_, _, _) => _fallback(),
    );
    final dimmed = dimInDark && Theme.of(context).brightness == Brightness.dark
        ? ColorFiltered(colorFilter: _dim, child: image)
        : image;
    final radius = borderRadius;
    return radius == null
        ? dimmed
        : ClipRRect(borderRadius: radius, child: dimmed);
  }

  /// `Icon` uses its size as a font size, which must be finite: a caller may
  /// pass `width: double.infinity` to fill its parent, so fall back to the
  /// ambient icon size then.
  Widget _fallback() {
    final w = width;
    return Icon(
      Icons.image_not_supported_outlined,
      size: (w != null && w.isFinite) ? w : null,
      color: color,
    );
  }
}
