import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/arabic.dart';

/// White rounded card with a thin border.
class DCard extends StatelessWidget {
  const DCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.borderColor, this.radius = 22});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? c.line, width: borderColor == null ? 1 : 1.5),
      ),
      child: child,
    );
  }
}

/// Round tick button (44×44 touch area).
class CheckCircleButton extends StatelessWidget {
  const CheckCircleButton({super.key, required this.checked, required this.onTap, required this.label, this.enabled = true});
  final bool checked;
  final VoidCallback onTap;
  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    final on = checked && enabled;
    return Semantics(
      button: true,
      toggled: on,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: enabled ? onTap : null,
        radius: 24,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? c.accent : Colors.transparent,
                  border: Border.all(color: on ? c.accent : c.ring, width: 2),
                ),
                child: on ? Icon(Icons.check_rounded, size: 18, color: c.onAccent) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small "+١٠" points badge.
class PtsBadge extends StatelessWidget {
  const PtsBadge(this.pts, {super.key, this.dim = false});
  final int pts;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return Opacity(
      opacity: dim ? 0.4 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(10)),
        child: Text('+${ar(pts)}', textDirection: TextDirection.ltr,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.accentInk)),
      ),
    );
  }
}

/// Pill toggle used for sunan, adhan chips and evaluation options.
class TogglePill extends StatelessWidget {
  const TogglePill({super.key, required this.label, required this.selected, required this.onTap, this.trailing, this.enabled = true, this.fillWhenOff});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailing;
  final bool enabled;
  final Color? fillWhenOff;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    final on = selected && enabled;
    return Semantics(
      button: true,
      toggled: on,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Material(
          color: on ? c.accent : (fillWhenOff ?? Colors.transparent),
          shape: StadiumBorder(side: BorderSide(color: on ? c.accent : c.ring, width: 1.5)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: on ? c.onAccent : c.ink)),
                  if (trailing != null) ...[
                    const SizedBox(width: 6),
                    Text(trailing!, textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 12, color: on ? c.onAccent : c.ink)),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Progress ring with the percentage in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.pct, required this.size, required this.color, required this.track});
  final int pct;
  final double size;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'نسبة الإنجاز ${ar(pct)}٪',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(pct / 100, color, track),
          child: Center(
            child: Text('${ar(pct)}٪', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.frac, this.color, this.track);
  final double frac;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(r, 0, math.pi * 2, false,
        Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..color = track);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * frac.clamp(0, 1), false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.frac != frac || old.color != color || old.track != track;
}

/// − [number field] + , typing accepts Arabic or Western digits.
class CounterField extends StatefulWidget {
  const CounterField({super.key, required this.value, required this.step, required this.onChanged, required this.label, this.enabled = true});
  final int value;
  final int step;
  final ValueChanged<int> onChanged;
  final String label;
  final bool enabled;

  @override
  State<CounterField> createState() => _CounterFieldState();
}

class _CounterFieldState extends State<CounterField> {
  late final TextEditingController _ctrl = TextEditingController(text: ar(widget.value));

  @override
  void didUpdateWidget(CounterField old) {
    super.didUpdateWidget(old);
    if (parseNum(_ctrl.text) != widget.value) _ctrl.text = ar(widget.value);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    Widget btn(IconData icon, String tip, VoidCallback onTap, {bool filled = false}) => Material(
          color: filled ? c.accent : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: filled ? BorderSide.none : BorderSide(color: c.ring, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.enabled ? onTap : null,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: filled ? c.onAccent : c.ink, semanticLabel: tip),
            ),
          ),
        );
    return Opacity(
      opacity: widget.enabled ? 1 : 0.4,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        btn(Icons.remove_rounded, '${widget.label} أقل', () => widget.onChanged((widget.value - widget.step).clamp(0, 9999))),
        const SizedBox(width: 8),
        SizedBox(
          width: 68,
          height: 44,
          child: TextField(
            controller: _ctrl,
            enabled: widget.enabled,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.ink),
            decoration: InputDecoration(
              labelText: null,
              hintText: widget.label,
              hintStyle: const TextStyle(fontSize: 0),
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: c.bg,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.ring, width: 1.5)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.accentInk, width: 2)),
              disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.line)),
            ),
            onChanged: (s) => widget.onChanged(parseNum(s)),
          ),
        ),
        const SizedBox(width: 8),
        btn(Icons.add_rounded, '${widget.label} زيادة', () => widget.onChanged(widget.value + widget.step), filled: true),
      ]),
    );
  }
}

/// Thin progress bar.
class Bar extends StatelessWidget {
  const Bar({super.key, required this.frac});
  final double frac;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: frac.clamp(0, 1),
        minHeight: 8,
        backgroundColor: c.soft,
        valueColor: AlwaysStoppedAnimation(c.accent),
      ),
    );
  }
}

/// Small on/off switch styled like the design.
class SoftSwitch extends StatelessWidget {
  const SoftSwitch({super.key, required this.value, required this.onChanged, required this.label});
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    return Semantics(
      label: label,
      toggled: value,
      button: true,
      excludeSemantics: true,
      child: InkResponse(
        onTap: () => onChanged(!value),
        radius: 28,
        child: SizedBox(
          width: 56,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 50,
              height: 30,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: value ? c.accentInk : c.ring, borderRadius: BorderRadius.circular(15)),
              alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [
                  BoxShadow(color: Color(0x40000000), blurRadius: 3, offset: Offset(0, 1)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
