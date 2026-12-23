import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class ProductImage extends StatefulWidget {
  final String base64;
  final BoxFit fit;

  const ProductImage({super.key, required this.base64, this.fit = BoxFit.cover});

  @override
  State<ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<ProductImage> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant ProductImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.base64 != widget.base64) _decode();
  }

  void _decode() {
    if (widget.base64.isEmpty) {
      _bytes = null;
      return;
    }
    try {
      _bytes = base64Decode(widget.base64);
    } catch (_) {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes == null) {
      return Container(
        color: const Color(0xFFE2E8F0),
        alignment: Alignment.center,
        child: const Icon(Icons.menu_book_outlined,
            size: 40, color: Color(0xFF94A3B8)),
      );
    }
    return Image.memory(
      _bytes!,
      fit: widget.fit,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
    );
  }
}
