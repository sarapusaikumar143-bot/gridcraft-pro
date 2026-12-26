import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/collage_state.dart';
import '../ai_studio/ai_studio_screen.dart';
import '../collage/collage_studio_screen.dart';
import '../drafts/drafts_screen.dart';
import '../profile/profile_settings_screen.dart';
import 'home_dashboard_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboardScreen(onSwitchTab: (i) => setState(() => _index = i)),
      const _TemplatesTabScreen(),
      const AiStudioScreen(),
      const DraftsScreen(),
      const ProfileSettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'Templates',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'AI Studio',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy_rounded),
            label: 'Drafts',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _TemplatesTabScreen extends StatelessWidget {
  const _TemplatesTabScreen();

  static const _templates = [
    ('Holiday Memories', '6 Photos • Festive Frame', 6, Color(0xFFEF4444)),
    ('Wedding Story', '4 Photos • Minimal White', 4, Color(0xFFEC4899)),
    ('Baby Milestones', '9 Photos • Pastel Grid', 9, Color(0xFF38BDF8)),
    ('Before & After', '2 Photos • Split Compare', 2, Color(0xFF10B981)),
    ('IG Carousel 5-Pack', '5 Photos • Seamless 4:5', 5, Color(0xFF8B5CF6)),
    ('Mega 50 Dump', '50 Photos • Mosaic Wall', 50, Color(0xFF2563EB)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.88,
        ),
        itemCount: _templates.length,
        itemBuilder: (context, i) {
          final (title, sub, count, color) = _templates[i];
          return GestureDetector(
            onTap: () {
              context.read<CollageState>().loadWithSamplePhotos(count);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CollageStudioScreen(initialTitle: title),
                ),
              );
            },
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.dashboard_rounded,
                            color: color, size: 42),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
