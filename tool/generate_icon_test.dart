// Draws the دوّام app icon (crescent + three beads, sky theme) in every size
// iOS, Android and the website need, straight into the platform folders.
// Run: flutter test tool/generate_icon_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _accent = ui.Color(0xFF8EC5F0);
const _onAccent = ui.Color(0xFF14233D);
const _white = ui.Color(0xFFFFFFFF);

/// [rounded]: Android legacy and web icons get rounded corners; iOS adds its own mask.
Future<void> _draw(String path, int px, {bool rounded = false}) async {
  final size = px.toDouble();
  final k = size / 120; // the logo is designed on a 120×120 grid
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec, ui.Rect.fromLTWH(0, 0, size, size));
  final bg = ui.Paint()..color = _accent;
  if (rounded) {
    canvas.drawRRect(ui.RRect.fromRectAndRadius(ui.Rect.fromLTWH(0, 0, size, size), ui.Radius.circular(size * 0.22)), bg);
  } else {
    canvas.drawRect(ui.Rect.fromLTWH(0, 0, size, size), bg);
  }
  // Crescent: white disc with an offset disc painted back in the background colour.
  canvas.drawCircle(ui.Offset(56 * k, 60 * k), 34 * k, ui.Paint()..color = _white);
  canvas.drawCircle(ui.Offset(72 * k, 50 * k), 29 * k, ui.Paint()..color = _accent);
  final bead = ui.Paint()..color = _onAccent;
  canvas.drawCircle(ui.Offset(96 * k, 79 * k), 5.5 * k, bead);
  canvas.drawCircle(ui.Offset(100 * k, 64 * k), 4.5 * k, bead);
  canvas.drawCircle(ui.Offset(98.5 * k, 49 * k), 3.5 * k, bead);

  final image = await rec.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('generate app icons', () async {
    await _draw('assets/icon/icon.png', 1024);

    // iOS: every file listed in the asset catalog.
    const iosDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents = jsonDecode(File('$iosDir/Contents.json').readAsStringSync()) as Map<String, dynamic>;
    for (final img in (contents['images'] as List).cast<Map<String, dynamic>>()) {
      final file = img['filename'] as String?;
      if (file == null) continue;
      final pt = double.parse((img['size'] as String).split('x').first);
      final scale = int.parse((img['scale'] as String).replaceAll('x', ''));
      await _draw('$iosDir/$file', (pt * scale).round());
    }

    // Android launcher icons per density.
    const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final e in android.entries) {
      await _draw('android/app/src/main/res/mipmap-${e.key}/ic_launcher.png', e.value, rounded: true);
    }

    // Website: tab icon, install icons, and maskable ones the system crops itself.
    await _draw('web/favicon.png', 64, rounded: true);
    for (final px in [192, 512]) {
      await _draw('web/icons/Icon-$px.png', px, rounded: true);
      await _draw('web/icons/Icon-maskable-$px.png', px);
    }
    expect(File('$iosDir/Icon-App-1024x1024@1x.png').existsSync(), isTrue);
  });
}
