import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class CryptoIcon extends StatelessWidget {
  final String symbol;
  final String? imageUrl;
  final double size;

  const CryptoIcon({
    super.key,
    required this.symbol,
    this.imageUrl,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        gradient: AppTheme.brandGradient,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        symbol.length > 3 ? symbol.substring(0, 3) : symbol,
        style: TextStyle(
          color: const Color(0xFF041418),
          fontWeight: FontWeight.w800,
          fontSize: size * 0.3,
        ),
      ),
    );

    if (imageUrl == null || imageUrl!.isEmpty) {
      return fallback;
    }

    return ClipOval(
      child: Image.network(
        imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
