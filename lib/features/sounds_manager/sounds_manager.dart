import 'package:flutter/material.dart';
import 'package:press_buttons_make_sounds/data/services/sound_button.serv.dart';
import 'package:press_buttons_make_sounds/domain/models/sound_button.model.dart';
import 'package:press_buttons_make_sounds/features/create_sound_dialog/create_sound_dialog.dart';
import 'package:provider/provider.dart';

class SoundManagerPage extends StatefulWidget {
  const SoundManagerPage({super.key});

  @override
  State<SoundManagerPage> createState() => _SoundManagerPageState();
}

class _SoundManagerPageState extends State<SoundManagerPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SoundButtonViewModel>().loadButtons();
      }
    });
  }

  Future<void> _deleteButton(SoundButtonModel button) async {
    final id = button.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete button?'),
        content: Text('Delete "${button.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<SoundButtonViewModel>().removeButton(id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete the sound button.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soundboard')),
      body: Consumer<SoundButtonViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(viewModel.errorMessage!),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: viewModel.loadButtons,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (viewModel.buttons.isEmpty) {
            return const Center(child: Text('No sound buttons yet.'));
          }

          return ListView.builder(
            itemCount: viewModel.buttons.length,
            itemBuilder: (context, index) {
              final button = viewModel.buttons[index];

              return ListTile(
                leading: Icon(
                  Icons.volume_up,
                  color: button.color == null ? null : Color(button.color!),
                ),
                title: Text(button.name),
                subtitle: Text(
                  button.audioPath,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: button.isEnabled
                    ? () {
                        // Aquí conectaremos el servicio de audio.
                      }
                    : null,
                trailing: Wrap(
                  spacing: 0,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Toggle favorite',
                      icon: Icon(
                        button.isFavorite ? Icons.star : Icons.star_border,
                      ),
                      onPressed: () {
                        viewModel.toggleFavorite(button);
                      },
                    ),
                    Switch(
                      value: button.isEnabled,
                      onChanged: (_) {
                        viewModel.toggleEnabled(button);
                      },
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        showCreateSoundDialog(context, button: button);
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteButton(button),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
