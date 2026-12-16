import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'fiqh_screen.dart';
import 'hadith_screen.dart';

/// The reading tab: hadith and fiqh, with a switch at the top.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final c = DawamColors.of(context);
    const labels = ['أحاديث', 'فقه'];
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: DCard(
            radius: 18,
            padding: const EdgeInsets.all(4),
            child: Row(children: [
              for (final (i, label) in labels.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: _index == i,
                    child: Material(
                      color: _index == i ? c.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _index = i),
                        child: SizedBox(
                          height: 44,
                          child: Center(
                            child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: _index == i ? c.onAccent : c.ink)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        Expanded(child: IndexedStack(index: _index, children: const [HadithScreen(), FiqhScreen()])),
      ]),
    );
  }
}
