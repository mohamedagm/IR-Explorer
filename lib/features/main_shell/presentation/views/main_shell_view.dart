import 'package:flutter/material.dart';
import 'package:ir_explorer/features/about/presentation/views/about_view.dart';
import 'package:ir_explorer/features/education/presentation/views/educational_view.dart';
import 'package:ir_explorer/features/search/presentation/views/home_view.dart';
import 'package:ir_explorer/features/index_explorer/presentation/views/index_explorer_view.dart';
import 'package:ir_explorer/features/main_shell/presentation/widgets/nav_bar_item.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  static MainShellViewState? of(BuildContext context) =>
      context.findAncestorStateOfType<MainShellViewState>();

  @override
  State<MainShellView> createState() => MainShellViewState();
}

class MainShellViewState extends State<MainShellView> {
  int _currentIndex = 0;

  void setTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  final List<Widget> _pages = [
    const EducationalView(),
    const IndexExplorerView(),
    const HomeView(),
    const AboutView(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor.withValues(alpha: 0.95),
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                NavBarItem(
                  icon: Icons.science_rounded,
                  label: 'Lab',
                  isActive: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                  activeColor: const Color(0xFF00FF9D),
                ),
                NavBarItem(
                  icon: Icons.account_tree_rounded,
                  label: 'Indices',
                  isActive: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                  activeColor: Colors.amberAccent,
                ),
                NavBarItem(
                  icon: Icons.search_rounded,
                  label: 'Search',
                  isActive: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                  activeColor: Colors.cyanAccent,
                ),
                NavBarItem(
                  icon: Icons.info_outline_rounded,
                  label: 'About',
                  isActive: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                  activeColor: const Color(0xFF7000FF),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
