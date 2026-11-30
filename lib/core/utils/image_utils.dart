import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

/// Mengubah [XFile] hasil upload menjadi Data URL base64 agar tersimpan
/// permanen di localStorage / SharedPreferences (tidak hilang saat refresh).
Future<String> xFileToDataUrl(XFile file) async {
  final bytes = await file.readAsBytes();
  String mime = file.mimeType ?? '';
  if (mime.isEmpty) {
    final lower = file.name.toLowerCase();
    if (lower.endsWith('.png')) {
      mime = 'image/png';
    } else if (lower.endsWith('.webp')) {
      mime = 'image/webp';
    } else if (lower.endsWith('.gif')) {
      mime = 'image/gif';
    } else if (lower.endsWith('.svg')) {
      mime = 'image/svg+xml';
    } else {
      mime = 'image/jpeg';
    }
  }
  return 'data:$mime;base64,${base64Encode(bytes)}';
}

/// Merender gambar dari berbagai sumber: Data URL base64, asset SVG, asset gambar,
/// URL jaringan, maupun path file lokal.
Widget buildAnyImageWidget(
  String src, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Widget? fallback,
}) {
  final err = fallback ?? const SizedBox.shrink();

  if (src.startsWith('data:image/svg+xml;base64,')) {
    try {
      final base64Str = src.split(',').last;
      return SvgPicture.memory(
        base64Decode(base64Str),
        width: width,
        height: height,
        fit: fit,
        placeholderBuilder: (_) => err,
      );
    } catch (_) {
      return err;
    }
  }

  if (src.startsWith('data:image/')) {
    try {
      final base64Str = src.split(',').last;
      return Image.memory(
        base64Decode(base64Str),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => err,
      );
    } catch (_) {
      return err;
    }
  }

  if (src.startsWith('assets/') && src.endsWith('.svg')) {
    return SvgPicture.asset(
      src,
      width: width,
      height: height,
      fit: fit,
      placeholderBuilder: (_) => err,
    );
  }

  if (src.startsWith('assets/')) {
    return Image.asset(
      src,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => err,
    );
  }

  if (kIsWeb ||
      src.startsWith('http') ||
      src.startsWith('blob:') ||
      src.startsWith('/')) {
    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => err,
    );
  }

  return Image.file(
    File(src),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) => err,
  );
}
