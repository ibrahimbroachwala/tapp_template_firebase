import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../extensions/extensions.dart';

/// One widget for every image source. It picks the loader from [source]:
/// - `https://…png/jpg/webp` → cached network image (cached_network_image)
/// - `https://….svg`         → network SVG
/// - `assets/….svg`          → asset SVG
/// - `assets/….png`          → asset image
/// - null / empty             → [fallback]
///
///   AppImage('assets/images/logo.svg', height: 48)
///   AppImage(user.photoUrl, width: 80, height: 80, circle: true,
///       fallback: const Icon(Icons.person_rounded))
///
/// While loading it shows [placeholder]; on error (or no source) it shows [fallback].
/// Both default to a neutral box in the theme's colors.
class AppImage extends StatelessWidget {
  const AppImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.circle = false,
    this.borderRadius,
    this.placeholder,
    this.fallback,
  });

  final String? source;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Clips to a circle (avatars). Overrides [borderRadius].
  final bool circle;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final image = _image(context);
    if (circle) return ClipOval(child: image);
    if (borderRadius != null) return ClipRRect(borderRadius: borderRadius!, child: image);
    return image;
  }

  Widget _image(BuildContext context) {
    final src = source;
    if (src == null || src.isEmpty) return _fallback(context);

    final isNetwork = src.startsWith('http://') || src.startsWith('https://');
    final isSvg = Uri.tryParse(src)?.path.toLowerCase().endsWith('.svg') ?? false;
    Widget error(BuildContext context, Object _, [Object? _]) => _fallback(context);

    if (isSvg) {
      return isNetwork
          ? SvgPicture.network(
              src,
              width: width,
              height: height,
              fit: fit,
              placeholderBuilder: _placeholder,
              errorBuilder: error,
            )
          : SvgPicture.asset(src, width: width, height: height, fit: fit, errorBuilder: error);
    }
    if (isNetwork) {
      return CachedNetworkImage(
        imageUrl: src,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, _) => _placeholder(context),
        errorWidget: (context, _, _) => _fallback(context),
      );
    }
    return Image.asset(src, width: width, height: height, fit: fit, errorBuilder: error);
  }

  Widget _placeholder(BuildContext context) => placeholder ?? _box(context, null);

  Widget _fallback(BuildContext context) => _box(context, fallback ?? const Icon(Icons.image_not_supported_outlined));

  /// A neutral box the size of the image, with an optional centered child.
  Widget _box(BuildContext context, Widget? child) {
    final scheme = context.colors;
    return Container(
      width: width,
      height: height,
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: child == null
          ? null
          : IconTheme.merge(
              data: IconThemeData(color: scheme.onPrimaryContainer),
              child: child,
            ),
    );
  }
}
