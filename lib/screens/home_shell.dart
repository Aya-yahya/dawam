import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'adhkar_screen.dart';
import 'library_screen.dart';
import 'progress_screen.dart';
import 'quran_screen.dart';
import 'today_screen.dart';

/// Bottom navigation between the five main screens.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) AppScope.of(context).ensureToday();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      TodayScreen(),
      QuranScreen(),
      AdhkarScreen(),
      LibraryScreen(),
      ProgressScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.nightlight_outlined), selectedIcon: Icon(Icons.nightlight_round), label: 'اليوم'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'القرآن'),
          NavigationDestination(icon: Icon(Icons.all_inclusive_rounded), label: 'الأذكار'),
          NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories_rounded), label: 'أحاديث'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'التقدّم'),
        ],
      ),
    );
  }
}
