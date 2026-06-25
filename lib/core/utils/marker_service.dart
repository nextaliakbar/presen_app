import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/utils/log_message.dart';

Future<BitmapDescriptor?> createProfileMarker(String? imagePath) async {
  try {
    /**
      final imageData = await rootBundle.load('assets/images/profile.png');

      final imageBytes = imageData.buffer.asUint8List();
      
      final response = await http.get(Uri.parse(_profileImageUrl));

      final imageBytes = response.bodyBytes;
      */

    if(imagePath == null) return null;

    final imageBytes = await File(imagePath).readAsBytes();

    final imageSize = 120;

    final codec = await ui.instantiateImageCodec(
      imageBytes,
      targetWidth: imageSize,
      targetHeight: imageSize,
    );
    final frameInfo = await codec.getNextFrame();

    final pictureRecorder = ui.PictureRecorder();

    final canvas = Canvas(pictureRecorder);

    final paint = Paint()..isAntiAlias = true;

    final strokeWidth = 8.0;

    final radius = (imageSize / 2) - (strokeWidth / 2);

    final center = Offset(imageSize / 2, imageSize / 2);

    final clipPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.clipPath(clipPath);

    canvas.drawImage(frameInfo.image, Offset.zero, paint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColor.actionTeal
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, borderPaint);

    final image = await pictureRecorder.endRecording().toImage(
      imageSize,
      imageSize,
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  } catch (e, st) {
    LogMessage.log.e(
      'Gagal membuat custom marker: ${e.toString()}',
      error: e,
      stackTrace: st,
    );
    return null;
  }
}
