import 'package:flutter/material.dart';

class FullscreenImageViewer extends StatelessWidget {
  const FullscreenImageViewer({required this.imageProvider, super.key});

  final ImageProvider imageProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4,
          child: Image(image: imageProvider, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
