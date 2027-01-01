import 'dart:io';

import 'package:flutter/material.dart';

/// One photo on a black screen, to zoom into.
class PhotoViewScreen extends StatelessWidget {
  const PhotoViewScreen({super.key, required this.path, this.title = ''});

  final String path;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text(title),
    ),
    body: InteractiveViewer(
      maxScale: 6,
      child: Center(
        child: Image.file(
          File(path),
          // A photo that did not come along to a new phone.
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            color: Colors.white54,
            size: 48,
          ),
        ),
      ),
    ),
  );
}
