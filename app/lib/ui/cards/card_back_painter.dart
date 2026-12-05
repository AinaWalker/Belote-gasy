import 'package:flutter/rendering.dart';

/// Card back: light frame and diamond pattern in the chosen colour.
class CardBackPainter extends CustomPainter {
  const CardBackPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    final radius = Radius.circular(w * 0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()..color = const Color(0xFFFAFAFA),
    );

    final inner = rect.deflate(w * 0.08);
    final innerR = RRect.fromRectAndRadius(inner, Radius.circular(w * 0.07));
    canvas.drawRRect(innerR, Paint()..color = color);

    canvas.save();
    canvas.clipRRect(innerR);
    final lattice = Paint()
      ..color = const Color(0x40FFFFFF)
      ..strokeWidth = w * 0.035;
    final step = w * 0.22;
    for (var d = -h; d < w + h; d += step) {
      canvas.drawLine(Offset(d, 0), Offset(d + h, h), lattice);
      canvas.drawLine(Offset(d + h, 0), Offset(d, h), lattice);
    }
    canvas.restore();

    canvas.drawRRect(
      innerR.deflate(w * 0.05),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..color = const Color(0x99FFFFFF),
    );
  }

  @override
  bool shouldRepaint(CardBackPainter oldDelegate) => oldDelegate.color != color;
}
