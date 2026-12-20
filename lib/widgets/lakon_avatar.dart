import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Menampilkan foto profil dari URL HTTPS, Data URI base64 raster (`png/jpeg/webp`),
/// aset lokal (`assets/...`), atau fallback inisial penjelajah.
class LakonAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String initials;
  final double size;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;
  final BoxShape shape;
  final BorderRadius? borderRadius;

  const LakonAvatar({
    super.key,
    required this.avatarUrl,
    required this.initials,
    required this.size,
    required this.backgroundColor,
    required this.textColor,
    this.fontSize = 14,
    this.shape = BoxShape.circle,
    this.borderRadius,
  });

  static final RegExp _safeRasterDataUriPattern = RegExp(
    r'^data:image/(png|jpeg|jpg|webp);base64,[A-Za-z0-9+/=]+$',
  );

  static Uint8List? _tryDecodeDataUri(String raw) {
    if (raw.length > 65000 || !_safeRasterDataUriPattern.hasMatch(raw)) {
      return null;
    }
    final commaIdx = raw.indexOf(',');
    if (commaIdx <= 0 || commaIdx + 1 >= raw.length) return null;
    try {
      final bytes = base64Decode(raw.substring(commaIdx + 1));
      if (bytes.isEmpty || bytes.length > 48000) return null;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static bool _isSafeHttpUrl(String raw) {
    if (raw.length > 2048) return false;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final cleanUrl = avatarUrl?.trim() ?? '';
    final decodeTarget = (size * 2).round().clamp(64, 320);

    Widget fallbackWidget() => Center(
          child: Text(
            initials,
            style: TextStyle(
              fontFamily: 'Lora',
              fontFamilyFallback: const ['Georgia', 'serif'],
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        );

    Widget? imageChild;
    if (cleanUrl.startsWith('data:image/')) {
      final bytes = _tryDecodeDataUri(cleanUrl);
      if (bytes != null) {
        imageChild = Image.memory(
          bytes,
          width: size,
          height: size,
          cacheWidth: decodeTarget,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallbackWidget(),
        );
      }
    } else if (cleanUrl.startsWith('assets/')) {
      imageChild = Image.asset(
        cleanUrl,
        width: size,
        height: size,
        cacheWidth: decodeTarget,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackWidget(),
      );
    } else if (_isSafeHttpUrl(cleanUrl)) {
      imageChild = Image.network(
        cleanUrl,
        width: size,
        height: size,
        cacheWidth: decodeTarget,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackWidget(),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: shape,
        borderRadius: shape == BoxShape.circle ? null : borderRadius,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: imageChild ?? fallbackWidget(),
    );
  }
}
