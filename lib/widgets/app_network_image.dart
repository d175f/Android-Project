import 'package:material_ui/material_ui.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.width,
    this.height,
    this.cacheWidth,
  });

  final String url;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final double? width;
  final double? height;

  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Widget placeholder = Container(
      width: width,
      height: height,
      color: colors.surfaceContainerHighest,
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? _fallback(colors)
          : Image.network(
              url,
              width: width,
              height: height,
              fit: fit,
              cacheWidth: cacheWidth,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stackTrace) => _fallback(colors),
            ),
    );
  }

  Widget _fallback(ColorScheme colors) {
    return Container(
      width: width,
      height: height,
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
