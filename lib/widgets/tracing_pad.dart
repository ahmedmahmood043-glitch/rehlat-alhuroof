import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme.dart';

class TraceResult {
  final double coverage; // كم غطّى الطفل من الحرف
  final double precision; // كم من خطه كان على الحرف
  const TraceResult(this.coverage, this.precision);

  bool get passed => coverage >= 0.55 && precision >= 0.7;
  int get stars {
    if (!passed) return 0;
    if (coverage >= 0.8 && precision >= 0.85) return 3;
    if (coverage >= 0.68) return 2;
    return 1;
  }
}

/// لوحة يكتب عليها الطفل الحرف بإصبعه فوق شكل الحرف الباهت.
///
/// يقيّم الرسم بمقارنته بشكل الحرف نفسه، فيعمل مع كل الحروف دون مسارات مرسومة مسبقاً.
class TracingPad extends StatefulWidget {
  final String glyph;
  final double fontScale;
  const TracingPad({super.key, required this.glyph, this.fontScale = 0.62});

  @override
  State<TracingPad> createState() => TracingPadState();
}

class TracingPadState extends State<TracingPad> {
  final List<List<Offset>> _strokes = [];
  double _side = 300;

  bool get isEmpty => _strokes.isEmpty;

  void clear() => setState(_strokes.clear);

  double get _fontSize => _side * widget.fontScale;
  double get _inkWidth => _side * 0.075;

  static TextPainter _glyphPainter(String glyph, double fontSize, {Color? color, Paint? foreground}) {
    final tp = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: kFont,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: foreground == null ? color : null,
          foreground: foreground,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    )..layout();
    return tp;
  }

  static Offset _glyphOffset(TextPainter tp, double side) =>
      Offset((side - tp.width) / 2, (side - tp.height) / 2 - side * 0.04);

  Future<TraceResult> evaluate() async {
    if (_strokes.isEmpty) return const TraceResult(0, 0);
    const res = 96;
    final k = res / _side;

    Future<Uint8List> render(void Function(Canvas c) draw) async {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      c.scale(k);
      draw(c);
      final img = await rec.endRecording().toImage(res, res);
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      img.dispose();
      return data!.buffer.asUint8List();
    }

    final fill = _glyphPainter(widget.glyph, _fontSize, color: Colors.black);
    final off = _glyphOffset(fill, _side);
    final glyph = await render((c) => fill.paint(c, off));

    final grow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _side * 0.07
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.black;
    final outline = _glyphPainter(widget.glyph, _fontSize, foreground: grow);
    final dilated = await render((c) {
      fill.paint(c, off);
      outline.paint(c, off);
    });

    final user = await render((c) => _paintStrokes(c, _strokes, _inkWidth * 1.15, Colors.black));

    int g = 0, u = 0, gu = 0, ud = 0;
    for (int i = 3; i < glyph.length; i += 4) {
      final inG = glyph[i] > 80;
      final inD = dilated[i] > 80;
      final inU = user[i] > 80;
      if (inG) g++;
      if (inU) u++;
      if (inG && inU) gu++;
      if (inU && inD) ud++;
    }
    if (g == 0 || u == 0) return const TraceResult(0, 0);
    return TraceResult(gu / g, ud / u);
  }

  static void _paintStrokes(Canvas c, List<List<Offset>> strokes, double width, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in strokes) {
      if (s.length == 1) {
        c.drawCircle(s.first, width / 2, Paint()..color = color);
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final pt in s.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      c.drawPath(path, p);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      _side = box.maxWidth < box.maxHeight ? box.maxWidth : box.maxHeight;
      return Center(
        child: Semantics(
          label: 'لوحة الكتابة، اكتب الحرف ${widget.glyph} بإصبعك',
          child: GestureDetector(
            onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
            onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
            child: Container(
              width: _side,
              height: _side,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [BoxShadow(color: AppColors.sandLine, offset: Offset(0, 4))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: CustomPaint(
                  painter: _PadPainter(
                    glyph: widget.glyph,
                    fontSize: _fontSize,
                    side: _side,
                    strokes: _strokes,
                    inkWidth: _inkWidth,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _PadPainter extends CustomPainter {
  final String glyph;
  final double fontSize, side, inkWidth;
  final List<List<Offset>> strokes;
  _PadPainter({
    required this.glyph,
    required this.fontSize,
    required this.side,
    required this.strokes,
    required this.inkWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // خط السطر
    final dash = Paint()
      ..color = const Color(0xFFE7DCC6)
      ..strokeWidth = 3;
    final y = side * 0.74;
    for (double x = side * 0.06; x < side * 0.94; x += 20) {
      canvas.drawLine(Offset(x, y), Offset(x + 10, y), dash);
    }
    // الحرف الباهت
    final fill = TracingPadState._glyphPainter(glyph, fontSize, color: const Color(0xFFF3E9D7));
    final off = TracingPadState._glyphOffset(fill, side);
    fill.paint(canvas, off);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFD5C7AD);
    TracingPadState._glyphPainter(glyph, fontSize, foreground: edge).paint(canvas, off);
    // خط الطفل
    TracingPadState._paintStrokes(canvas, strokes, inkWidth, AppColors.tealLight);
  }

  @override
  bool shouldRepaint(covariant _PadPainter old) => true;
}
