import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class PathPainter extends CustomPainter {
  final List<Position> path;
  final Color color;

  PathPainter({required this.path, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (path.length < 2) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Find bounds to scale the path to the box
    double minLat = path.first.latitude;
    double maxLat = path.first.latitude;
    double minLng = path.first.longitude;
    double maxLng = path.first.longitude;

    for (var pos in path) {
      if (pos.latitude < minLat) minLat = pos.latitude;
      if (pos.latitude > maxLat) maxLat = pos.latitude;
      if (pos.longitude < minLng) minLng = pos.longitude;
      if (pos.longitude > maxLng) maxLng = pos.longitude;
    }

    double latRange = maxLat - minLat;
    double lngRange = maxLng - minLng;
    if (latRange == 0) latRange = 1;
    if (lngRange == 0) lngRange = 1;

    final List<Offset> points = [];
    for (var pos in path) {
      double x = (pos.longitude - minLng) / lngRange * size.width;
      double y = size.height - ((pos.latitude - minLat) / latRange * size.height);
      points.add(Offset(x, y));
    }

    final pathObject = Path();
    pathObject.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      pathObject.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(pathObject, paint);
  }

  @override
  bool shouldRepaint(covariant PathPainter oldDelegate) => true;
}
