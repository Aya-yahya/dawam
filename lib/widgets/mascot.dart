import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

const _duck = '<svg viewBox="0 0 64 64"><path d="M12 40 L4 32 L8 46 Z" fill="#F6CF55"/><ellipse cx="30" cy="44" rx="20" ry="13" fill="#F9D86B"/><circle cx="40" cy="24" r="12" fill="#F9D86B"/><path d="M50 24 Q60 24 61 28 Q55 31 49 28 Z" fill="#F29B4B"/><circle cx="44" cy="21" r="2" fill="#2B2B2B"/><circle cx="44.7" cy="20.3" r="0.6" fill="#FFFFFF"/><circle cx="46" cy="28" r="2.2" fill="#F5A3A3" fill-opacity="0.7"/><path d="M20 42 Q28 33 38 41 Q29 49 20 42 Z" fill="#F2C94C"/></svg>';

const _cat = '<svg viewBox="0 0 64 64"><ellipse cx="32" cy="51" rx="15" ry="9" fill="#D8C7B6"/><path d="M15 24 L18 7 L29 17 Z" fill="#CDB9A6"/><path d="M49 24 L46 7 L35 17 Z" fill="#CDB9A6"/><path d="M19 20 L20 12 L25 17 Z" fill="#F2B6C1"/><path d="M45 20 L44 12 L39 17 Z" fill="#F2B6C1"/><circle cx="32" cy="30" r="17" fill="#E3D4C5"/><circle cx="25" cy="29" r="2.2" fill="#2B2B2B"/><circle cx="39" cy="29" r="2.2" fill="#2B2B2B"/><path d="M30 35 H34 L32 37.5 Z" fill="#E58FA0"/><path d="M13 33 H21 M13 37 L21 35.5 M51 33 H43 M51 37 L43 35.5" stroke="#8C7B6B" stroke-width="1" stroke-linecap="round"/><circle cx="22" cy="35" r="2.2" fill="#F5A3A3" fill-opacity="0.6"/><circle cx="42" cy="35" r="2.2" fill="#F5A3A3" fill-opacity="0.6"/></svg>';

const _bunny = '<svg viewBox="0 0 64 64"><ellipse cx="24" cy="15" rx="5.5" ry="13" fill="#F6F0F2" stroke="#E4D8DC"/><ellipse cx="24" cy="16" rx="2.5" ry="9" fill="#F5B8C6"/><ellipse cx="40" cy="15" rx="5.5" ry="13" fill="#F6F0F2" stroke="#E4D8DC"/><ellipse cx="40" cy="16" rx="2.5" ry="9" fill="#F5B8C6"/><ellipse cx="32" cy="52" rx="14" ry="8" fill="#F6F0F2" stroke="#E4D8DC"/><circle cx="32" cy="36" r="15" fill="#F6F0F2" stroke="#E4D8DC"/><circle cx="26" cy="35" r="2" fill="#2B2B2B"/><circle cx="38" cy="35" r="2" fill="#2B2B2B"/><ellipse cx="32" cy="40" rx="2" ry="1.4" fill="#E58FA0"/><circle cx="23" cy="40" r="2.2" fill="#F5A3A3" fill-opacity="0.6"/><circle cx="41" cy="40" r="2.2" fill="#F5A3A3" fill-opacity="0.6"/></svg>';

const _lantern = '<svg viewBox="0 0 64 64"><circle cx="32" cy="6" r="3" fill="none" stroke="#C99A3B" stroke-width="2"/><path d="M22 17 L32 9 L42 17 Z" fill="#E0B44F"/><path d="M20 17 H44 L48 39 L40 51 H24 L16 39 Z" fill="#F6D57A"/><path d="M26 21 H38 L41 38 L36 46 H28 L23 38 Z" fill="#FFF4CC"/><path d="M32 27 Q37 33 32 40 Q27 33 32 27 Z" fill="#F29B4B"/><rect x="24" y="51" width="16" height="5" rx="2" fill="#E0B44F"/></svg>';

String mascotSvg(Mascot m) => switch (m) {
      Mascot.duck => _duck,
      Mascot.cat => _cat,
      Mascot.bunny => _bunny,
      Mascot.lantern => _lantern,
    };

/// The companion character, gently bobbing (still when the phone asks for less motion).
class MascotView extends StatefulWidget {
  const MascotView({super.key, required this.mascot, this.size = 54, this.animate = true});
  final Mascot mascot;
  final double size;
  final bool animate;

  @override
  State<MascotView> createState() => _MascotViewState();
}

class _MascotViewState extends State<MascotView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations || !widget.animate;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(MascotView old) {
    super.didUpdateWidget(old);
    if (!widget.animate) {
      _c.stop();
    } else if (!_c.isAnimating && !MediaQuery.of(context).disableAnimations) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pic = SvgPicture.string(mascotSvg(widget.mascot), width: widget.size, height: widget.size);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = Curves.easeInOut.transform(_c.value);
        return Transform.translate(
          offset: Offset(0, -5 * v),
          child: Transform.rotate(angle: -4 * math.pi / 180 * v, child: child),
        );
      },
      child: ExcludeSemantics(child: pic),
    );
  }
}

/// App icon: crescent with three beads (the "وردي" mark, used for دوّام).
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    String hex(Color col) =>
        '#${(col.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final a = hex(c.accent), o = hex(c.onAccent);
    final svg = '<svg viewBox="0 0 120 120"><rect width="120" height="120" rx="30" fill="$a"/>'
        '<circle cx="56" cy="60" r="34" fill="#FFFFFF"/><circle cx="72" cy="50" r="29" fill="$a"/>'
        '<circle cx="96" cy="79" r="5.5" fill="$o"/><circle cx="100" cy="64" r="4.5" fill="$o"/>'
        '<circle cx="98.5" cy="49" r="3.5" fill="$o"/></svg>';
    return ExcludeSemantics(child: SvgPicture.string(svg, width: size, height: size));
  }
}
