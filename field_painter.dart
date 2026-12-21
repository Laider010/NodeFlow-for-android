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
  final bool pro; // профессиональный стиль: плавные стрелки

  FieldPainter({
    required this.blocks,
    required this.links,
    required this.linkColor,
    required this.gridColor,
    required this.scale,
    required this.offset,
    this.pro = false,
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

  /// Куда «смотрит» сторона блока, через которую выходит стрелка.
  Offset _normal(Offset center, Offset toward, Size size) {
    final d = toward - center;
    if (d.dx.abs() / size.width >= d.dy.abs() / size.height) {
      return Offset(d.dx >= 0 ? 1 : -1, 0);
    }
    return Offset(0, d.dy >= 0 ? 1 : -1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Сетка
    var step = 40.0 * scale;
    while (step < 16) {
      step *= 2;
    }
    final dot = Paint()..color = gridColor;
    final dotRadius = pro ? 1.1 : 1.3;
    for (var x = offset.dx % step; x < size.width; x += step) {
      for (var y = offset.dy % step; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), dotRadius, dot);
      }
    }

    // Стрелки (в координатах поля)
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    final byId = {for (final b in blocks) b.id: b};
    final line = Paint()
      ..color = linkColor
      ..strokeWidth = pro ? 2.0 : 2.5
      ..strokeCap = pro ? StrokeCap.round : StrokeCap.butt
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

      if (pro && (end - start).distance > 24) {
        _paintCurve(canvas, line, fill, start, end, ca, cb, sa, sb);
        continue;
      }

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

  /// Плавная стрелка: кривая Безье, выходящая из блока под прямым углом.
  void _paintCurve(
    Canvas canvas,
    Paint line,
    Paint fill,
    Offset start,
    Offset end,
    Offset ca,
    Offset cb,
    Size sa,
    Size sb,
  ) {
    const head = 12.0;
    final na = _normal(ca, cb, sa); // наружу из первого блока
    final nb = _normal(cb, ca, sb); // наружу из второго блока
    final k = math.min(140.0, (end - start).distance * 0.5);
    final c1 = start + na * k;
    final c2 = end + nb * k;

    // Кривая заканчивается у основания наконечника
    final base = end + nb * head;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, base.dx, base.dy);
    canvas.drawPath(path, line);

    // Наконечник направлен внутрь второго блока
    final dir = Offset(-nb.dx, -nb.dy);
    final angle = math.atan2(dir.dy, dir.dx);
    final p1 =
        end - Offset(math.cos(angle - 0.45), math.sin(angle - 0.45)) * head;
    final p2 =
        end - Offset(math.cos(angle + 0.45), math.sin(angle + 0.45)) * head;
    final tip = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(tip, fill);
  }

  @override
  bool shouldRepaint(covariant FieldPainter oldDelegate) => true;
}
