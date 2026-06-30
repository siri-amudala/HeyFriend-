import 'package:flutter/material.dart';

class HeyFriendLogo extends StatelessWidget {
  final double size;
  final Color color;
  final Color heartColor;
  final bool isFilled;

  const HeyFriendLogo({
    super.key,
    this.size = 100.0,
    this.color = const Color(0xFFA7BC73),
    this.heartColor = const Color(0xFFF8F6F1),
    this.isFilled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HeyFriendLogoPainter(
          color: color,
          heartColor: heartColor,
          isFilled: isFilled,
        ),
      ),
    );
  }
}

class _HeyFriendLogoPainter extends CustomPainter {
  final Color color;
  final Color heartColor;
  final bool isFilled;

  _HeyFriendLogoPainter({
    required this.color,
    required this.heartColor,
    required this.isFilled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = isFilled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = isFilled ? 0 : 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final double w = size.width;
    final double h = size.height * 0.82;
    final double r = size.width * 0.24;

    // 1. Draw the speech bubble path
    final bubblePath = Path();
    bubblePath.moveTo(r, 0);
    bubblePath.lineTo(w - r, 0);
    bubblePath.quadraticBezierTo(w, 0, w, r);
    bubblePath.lineTo(w, h - r);
    bubblePath.quadraticBezierTo(w, h, w - r, h);
    bubblePath.lineTo(w * 0.38, h);
    
    // Smooth speech bubble tail
    bubblePath.quadraticBezierTo(w * 0.22, h * 1.18, w * 0.12, h * 1.22);
    bubblePath.quadraticBezierTo(w * 0.20, h * 1.02, w * 0.22, h);
    
    bubblePath.lineTo(r, h);
    bubblePath.quadraticBezierTo(0, h, 0, h - r);
    bubblePath.lineTo(0, r);
    bubblePath.quadraticBezierTo(0, 0, r, 0);
    bubblePath.close();

    canvas.drawPath(bubblePath, paint);

    // 2. Draw the subtle heart path inside
    final heartPaint = Paint()
      ..color = heartColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final double cx = w / 2;
    final double cy = h / 2;
    final double d = size.width * 0.28; // Heart scale factor

    final heartPath = Path();
    heartPath.moveTo(cx, cy + d * 0.35);
    heartPath.cubicTo(
      cx - d * 0.5, cy - d * 0.25,
      cx - d * 0.45, cy - d * 0.7,
      cx, cy - d * 0.4,
    );
    heartPath.cubicTo(
      cx + d * 0.45, cy - d * 0.7,
      cx + d * 0.5, cy - d * 0.25,
      cx, cy + d * 0.35,
    );
    heartPath.close();

    canvas.drawPath(heartPath, heartPaint);
  }

  @override
  bool shouldRepaint(covariant _HeyFriendLogoPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.heartColor != heartColor ||
        oldDelegate.isFilled != isFilled;
  }
}
