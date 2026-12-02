import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'models.dart';

/// Рисует точечную сетку (двигается вместе с полем) и стрелки между блоками.
class FieldPainter extends CustomPainter {
  final List<Block> blocks;
  final List<Link> links;
  final Color linkColor;
  final Color gridColor;
  final double scale;
  final Offset offset;

  FieldPainter({
    required this.blocks,
    required this.links,
    required this.linkColor,
    required this.gridColor,
    required this.scale,
    required this.offset,
  });

  Offset _border(Offset center, Offset toward, Size size) {
    final d = toward - center;
    if (d == Offset.zero) return center;
    final tx =
        d.dx.abs() < 1e-6 ? double.infinity : (size.width / 2) / d.dx.abs();
    final ty =
        d.dy.abs() < 1e-6 ? double.infinity : (size.height / 2) / d.dy.abs();
    return center + d * math.min(tx, ty);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Сетка
    var step = 40.0 * scale;
    while (step < 16) {
      step *= 2;
    }
    final dot = Paint()..color = gridColor;
    for (var x = offset.dx % step; x < size.width; x += step) {
      for (var y = offset.dy % step; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.3, dot);
      }
    }

    // Стрелки (в координатах поля)
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    final byId = {for (final b in blocks) b.id: b};
    final line = Paint()
      ..color = linkColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final fill = Paint()
      ..color = linkColor
      ..style = PaintingStyle.fill;

    for (final l in links) {
      final a = byId[l.from];
      final b = byId[l.to];
      if (a == null || b == null) continue;

      final sa = a.size;
      final sb = b.size;
      final ca = a.pos + Offset(sa.width / 2, sa.height / 2);
      final cb = b.pos + Offset(sb.width / 2, sb.height / 2);
      final start = _border(ca, cb, sa);
      final end = _border(cb, ca, sb);

      canvas.drawLine(start, end, line);

      final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
      const head = 14.0;
      final p1 =
          end - Offset(math.cos(angle - 0.45), math.sin(angle - 0.45)) * head;
      final p2 =
          end - Offset(math.cos(angle + 0.45), math.sin(angle + 0.45)) * head;
      final path = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();
      canvas.drawPath(path, fill);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FieldPainter oldDelegate) => true;
}
