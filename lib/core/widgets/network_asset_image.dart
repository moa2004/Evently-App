import 'package:flutter/material.dart';

class NetworkAssetImage extends StatelessWidget {
  const NetworkAssetImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  bool get _isNetworkImage {
    final normalized = path.trim().toLowerCase();
    return normalized.startsWith('http://') ||
        normalized.startsWith('https://');
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = _placeholder(context);
    final clippedPlaceholder = borderRadius == null
        ? placeholder
        : ClipRRect(borderRadius: borderRadius!, child: placeholder);

    if (path.trim().isEmpty) {
      return clippedPlaceholder;
    }

    final imageWidget = _isNetworkImage
        ? Image.network(
            path,
            fit: fit,
            width: width,
            height: height,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return clippedPlaceholder;
            },
            errorBuilder: (context, error, stackTrace) => clippedPlaceholder,
          )
        : Image.asset(
            path,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (context, error, stackTrace) => clippedPlaceholder,
          );

    if (borderRadius == null) return imageWidget;
    return ClipRRect(borderRadius: borderRadius!, child: imageWidget);
  }
}
