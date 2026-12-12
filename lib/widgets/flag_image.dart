import 'package:flutter/material.dart';

/// A flag loaded from the network, with a placeholder while loading
/// and an icon if the image fails (no crash, no red error box).
class FlagImage extends StatelessWidget {
  const FlagImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholderColor =
        Theme.of(context).colorScheme.surfaceContainerHighest;
    if (url.isEmpty) return _fallback(placeholderColor);

    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : ColoredBox(color: placeholderColor),
      errorBuilder: (context, error, stackTrace) => _fallback(placeholderColor),
    );
  }

  Widget _fallback(Color color) => ColoredBox(
        color: color,
        child: const Center(child: Icon(Icons.flag_outlined, size: 32)),
      );
}
