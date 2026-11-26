import 'dart:typed_data';

import 'package:flutter/material.dart';

class RunImage extends StatelessWidget {
  const RunImage({
    required this.width,
    required this.height,
    this.imageUrl,
    this.imageBytes,
    this.fit = BoxFit.cover,
    super.key,
  });

  final double width;
  final double height;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return Image.memory(
        imageBytes!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _logoFallback(),
      );
    }

    final url = imageUrl?.trim() ?? '';
    if (url.isNotEmpty) {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _logoFallback(),
      );
    }

    return _logoFallback();
  }

  Widget _logoFallback() {
    return Image.asset(
      'assets/images/logo_v2.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
