import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';

class AdaptiveImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  const AdaptiveImage({
    Key? key,
    this.url,
    this.width,
    this.height,
    this.borderRadius = 8.0,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  bool get _hasUrl => url != null && url!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_hasUrl) {
      final u = url!.trim();
      if (u.startsWith('data:')) {
        // data URI: data:[<mediatype>][;base64],<data>
        final comma = u.indexOf(',');
        final payload = comma >= 0 ? u.substring(comma + 1) : u;
        try {
          final bytes = base64Decode(payload);
          child = Image.memory(bytes, width: width, height: height, fit: fit);
        } catch (e) {
          child = _fallbackIcon();
        }
      } else if (u.length > 1000 && !u.contains('://')) {
        // likely raw base64 (very long) without data: prefix
        try {
          final bytes = base64Decode(u);
          child = Image.memory(bytes, width: width, height: height, fit: fit);
        } catch (e) {
          child = _fallbackIcon();
        }
      } else {
        child = CachedNetworkImage(
          imageUrl: u,
          width: width,
          height: height,
          fit: fit,
          placeholder: (ctx, _) => SizedBox(
            width: width,
            height: height,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          errorWidget: (ctx, _, __) => _fallbackIcon(),
          fadeInDuration: const Duration(milliseconds: 300),
        );
      }
    } else {
      child = _fallbackIcon();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: Colors.grey.shade100,
        child: child,
      ),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      alignment: Alignment.center,
      color: Colors.grey.shade100,
      child: Icon(Icons.image_not_supported, color: Colors.grey.shade600),
    );
  }
}
