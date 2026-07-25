import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Rounded-rectangle avatar: the uploaded photo when the profile has one,
/// otherwise the vibe's emoji symbol. Decodes the base64 image once per
/// value (not per build) and shrugs off corrupt data by falling back to
/// the emoji.
class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({
    super.key,
    required this.imageBase64,
    required this.emoji,
    this.size = 44,
  });

  final String imageBase64;
  final String emoji;
  final double size;

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageBase64 != oldWidget.imageBase64) _decode();
  }

  void _decode() {
    if (widget.imageBase64.isEmpty) {
      _bytes = null;
      return;
    }
    try {
      _bytes = base64Decode(widget.imageBase64);
    } on FormatException {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = _bytes;
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.size * 0.27),
        color: scheme.primaryContainer,
        border: Border.all(color: scheme.outline),
        image: bytes != null
            ? DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover)
            : null,
      ),
      child: bytes == null
          ? Center(
              child: Text(
                widget.emoji,
                style: TextStyle(fontSize: widget.size * 0.5),
              ),
            )
          : null,
    );
  }
}
