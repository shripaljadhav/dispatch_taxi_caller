import 'package:cached_network_image/cached_network_image.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/themes/responsive.dart';
import 'package:flutter/material.dart';

/// Optimized image widget with caching, compression, and error handling
class OptimizedImageWidget extends StatelessWidget {
  final String? imageUrl;
  final double? height;
  final double? width;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BoxFit? fit;
  final double? borderRadius;
  final Color? color;
  final bool useHero;
  final String? heroTag;
  final bool enableMemoryCache;
  final bool enableDiskCache;

  const OptimizedImageWidget({
    super.key,
    this.imageUrl,
    this.height,
    this.width,
    this.placeholder,
    this.errorWidget,
    this.fit,
    this.borderRadius,
    this.color,
    this.useHero = false,
    this.heroTag,
    this.enableMemoryCache = true,
    this.enableDiskCache = true,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildErrorWidget(context);
    }

    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: fit ?? BoxFit.cover,
      height: height,
      width: width,
      color: color,
      memCacheWidth: width != null ? width!.toInt() : null,
      memCacheHeight: height != null ? height!.toInt() : null,
      maxWidthDiskCache: 1000,
      maxHeightDiskCache: 1000,
      placeholder: (context, url) => placeholder ?? _buildPlaceholder(context),
      errorWidget: (context, url, error) => errorWidget ?? _buildErrorWidget(context),
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 100),
    );

    if (borderRadius != null) {
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius!),
        child: imageWidget,
      );
    }

    if (useHero && heroTag != null) {
      imageWidget = Hero(
        tag: heroTag!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      height: height ?? Responsive.height(8, context),
      width: width ?? Responsive.width(15, context),
      color: Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Container(
      height: height ?? Responsive.height(8, context),
      width: width ?? Responsive.width(15, context),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: borderRadius != null ? BorderRadius.circular(borderRadius!) : null,
      ),
      child: errorWidget ??
          Icon(
            Icons.image_not_supported,
            size: (height ?? Responsive.height(8, context)) * 0.4,
            color: Colors.grey[400],
          ),
    );
  }
}










