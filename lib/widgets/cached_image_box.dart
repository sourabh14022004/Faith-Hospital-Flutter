import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../core/app_colors.dart';

class CachedImageBox extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String fallbackAsset;
  final String? placeholderAsset;

  const CachedImageBox({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackAsset = 'assets/images/empty_transparent.png',
    this.placeholderAsset,
  });

  int? _scaledDimension(double? logical, double dpr) {
    if (logical == null || !logical.isFinite || logical <= 0) return null;
    return (logical * dpr).round().clamp(32, 1200);
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final effectiveW = (width != null && width!.isFinite) ? width : screenW;
    final memW = _scaledDimension(effectiveW, dpr);
    final memH = _scaledDimension(height, dpr);

    Widget content;
    if (imageUrl.isEmpty ||
        (!imageUrl.startsWith('http://') && !imageUrl.startsWith('https://'))) {
      content = Image.asset(
        fallbackAsset,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: memW,
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: AppColors.cardBg,
          child: const Icon(Icons.image_outlined, color: AppColors.hintGrey),
        ),
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: memW,
        memCacheHeight: memW != null ? null : memH,
        maxWidthDiskCache: 1800,
        fadeInDuration: const Duration(milliseconds: 250),
        placeholder: (_, _) => placeholderAsset != null
            ? Image.asset(
                placeholderAsset!,
                width: width,
                height: height,
                fit: fit,
                cacheWidth: memW,
                errorBuilder: (_, _, _) => Container(
                  width: width,
                  height: height,
                  color: AppColors.cardBg,
                ),
              )
            : Container(
                width: width,
                height: height,
                color: AppColors.cardBg,
              ),
        errorWidget: (_, _, _) => Image.asset(
          placeholderAsset ?? fallbackAsset,
          width: width,
          height: height,
          fit: placeholderAsset != null ? fit : BoxFit.contain,
          cacheWidth: memW,
          errorBuilder: (_, _, _) => Container(
            width: width,
            height: height,
            color: AppColors.cardBg,
            child: const Icon(
              Icons.broken_image_outlined,
              color: AppColors.hintGrey,
            ),
          ),
        ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}
