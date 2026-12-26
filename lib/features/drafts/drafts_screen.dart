import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../state/collage_state.dart';
import '../collage/collage_studio_screen.dart';
import '../picker/multi_photo_picker_screen.dart';

class DraftsScreen extends StatelessWidget {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final drafts = appState.drafts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Drafts'),
      ),
      body: drafts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.folder_copy_outlined,
                        size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      'No Saved Drafts Yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Collages you save while editing will appear here so you can resume anytime.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MultiPhotoPickerScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_photo_alternate_rounded),
                      label: const Text('Start New Collage'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: drafts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final d = drafts[idx];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(d.backgroundColorValue),
                      child: Text(
                        '${d.photoCount}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: Text(d.title),
                    subtitle: Text(
                      '${d.photoCount} photos • ${d.aspectRatioId.toUpperCase()}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => appState.deleteDraft(d.id),
                    ),
                    onTap: () {
                      context.read<CollageState>().loadFromDraft(d);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CollageStudioScreen(initialTitle: d.title),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
