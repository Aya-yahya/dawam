import 'package:material_ui/material_ui.dart';

/// The four colour themes from the design. Each girl picks one in "حسابي".
enum AppPalette { sky, pink, lavender, mint }

extension AppPaletteLabel on AppPalette {
  String get label => switch (this) {
        AppPalette.sky => 'سماوي',
        AppPalette.pink => 'وردي',
        AppPalette.lavender => 'لافندر',
        AppPalette.mint => 'نعناعي',
      };
}

/// Design tokens, read with `DawamColors.of(context)`.
@immutable
class DawamColors extends ThemeExtension<DawamColors> {
  const DawamColors({
    required this.bg,
    required this.card,
    required this.line,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.accentInk,
    required this.soft,
    required this.ring,
    required this.onAccent,
  });

  final Color bg, card, line, ink, muted, accent, accentInk, soft, ring, onAccent;

  static DawamColors of(BuildContext context) =>
      Theme.of(context).extension<DawamColors>()!;

  static const sky = DawamColors(
    bg: Color(0xFFF4F9FE), card: Color(0xFFFFFFFF), line: Color(0xFFDDE9F6),
    ink: Color(0xFF1E2B44), muted: Color(0xFF5A6A85), accent: Color(0xFF8EC5F0),
    accentInk: Color(0xFF2668B8), soft: Color(0xFFE4F1FD), ring: Color(0xFF7A8AA6),
    onAccent: Color(0xFF14233D),
  );
  static const pink = DawamColors(
    bg: Color(0xFFFEF6F9), card: Color(0xFFFFFFFF), line: Color(0xFFF5DCE6),
    ink: Color(0xFF3A2030), muted: Color(0xFF7A5A6A), accent: Color(0xFFF5A9C6),
    accentInk: Color(0xFFA8366A), soft: Color(0xFFFDE8F0), ring: Color(0xFFA07D8D),
    onAccent: Color(0xFF3A1426),
  );
  static const lavender = DawamColors(
    bg: Color(0xFFF8F5FE), card: Color(0xFFFFFFFF), line: Color(0xFFE6DEF8),
    ink: Color(0xFF2A2240), muted: Color(0xFF665C80), accent: Color(0xFFC4B2F0),
    accentInk: Color(0xFF6A4BC4), soft: Color(0xFFF0EAFD), ring: Color(0xFF8D84A6),
    onAccent: Color(0xFF221A3A),
  );
  static const mint = DawamColors(
    bg: Color(0xFFF4FBF8), card: Color(0xFFFFFFFF), line: Color(0xFFD8EFE6),
    ink: Color(0xFF1C3029), muted: Color(0xFF557066), accent: Color(0xFF9ED9C6),
    accentInk: Color(0xFF23705B), soft: Color(0xFFE3F6EF), ring: Color(0xFF7C9A8F),
    onAccent: Color(0xFF12291F),
  );

  static DawamColors forPalette(AppPalette p) => switch (p) {
        AppPalette.sky => sky,
        AppPalette.pink => pink,
        AppPalette.lavender => lavender,
        AppPalette.mint => mint,
      };

  @override
  DawamColors copyWith() => this;

  @override
  DawamColors lerp(ThemeExtension<DawamColors>? other, double t) =>
      other is DawamColors && t >= 0.5 ? other : this;
}

ThemeData buildTheme(AppPalette palette) {
  final c = DawamColors.forPalette(palette);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.accentInk,
      primary: c.accentInk,
      surface: c.card,
    ),
    scaffoldBackgroundColor: c.bg,
    fontFamily: 'Tajawal',
  );
  final text = base.textTheme.apply(fontFamily: 'Tajawal', bodyColor: c.ink, displayColor: c.ink);
  return base.copyWith(
    textTheme: text,
    extensions: [c],
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      indicatorColor: c.soft,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? c.accentInk : c.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.accentInk : c.muted),
      ),
    ),
  );
}

/// Headings use El Messiri, like the design.
TextStyle displayStyle(double size, {Color? color, FontWeight weight = FontWeight.w700}) => TextStyle(
      fontFamily: 'ElMessiri',
      fontSize: size,
      fontWeight: weight,
      // El Messiri ships as one variable font; set its weight axis directly.
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: color,
      height: 1.3,
    );
