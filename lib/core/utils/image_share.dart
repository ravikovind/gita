import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Whether [shareWidgetAsImage] can hand the PNG to a native share sheet.
///
/// `share_plus`'s [ShareParams.files] throws `UnimplementedError` on Linux;
/// there we save the PNG to disk instead so the feature degrades gracefully
/// rather than crashing.
bool get canShareImageFiles =>
    kIsWeb || defaultTargetPlatform != TargetPlatform.linux;

/// Rasterizes the [RepaintBoundary] at [boundaryKey] to PNG bytes.
///
/// [boundaryKey] must be attached to a widget already laid out in the tree
/// (a `RepaintBoundary` ancestor of the content to capture).
Future<Uint8List> captureRepaintBoundaryAsPng(
  GlobalKey boundaryKey, {
  double pixelRatio = 2.0,
}) async {
  final renderObject = boundaryKey.currentContext?.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    throw StateError('boundaryKey is not attached to a RepaintBoundary.');
  }
  final image = await renderObject.toImage(pixelRatio: pixelRatio);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode captured image as PNG.');
    }
    return byteData.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Shares [pngBytes] as an image file, or saves it to disk on platforms
/// that don't support file sharing (see [canShareImageFiles]) and returns
/// the saved path instead.
Future<String?> shareImageBytes(
  Uint8List pngBytes, {
  required String fileName,
  String? text,
  String? subject,
}) async {
  if (!canShareImageFiles) {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(pngBytes);
    return file.path;
  }
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(pngBytes, mimeType: 'image/png', name: fileName)],
      text: text,
      subject: subject,
    ),
  );
  return null;
}
