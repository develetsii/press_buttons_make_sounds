import 'package:flutter/material.dart';
import 'package:press_buttons_make_sounds/data/services/sound_button.serv.dart';
import 'package:press_buttons_make_sounds/shared/sound_button/sound_button.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          final enabledButtons = viewModel.buttons.where(
            (button) => button.isEnabled,
          );
          final visibleButtons = [
            ...enabledButtons.where((button) => button.isFavorite),
            ...enabledButtons.where((button) => !button.isFavorite),
          ];
          if (visibleButtons.isEmpty) {
            return Center(
              child: Text(
                viewModel.buttons.isEmpty
                    ? 'No sound buttons yet.'
                    : 'No visible sound buttons.',
              ),
            );
          }
          return SafeArea(
            child: GridView.builder(
              itemCount: visibleButtons.length,
              padding: const EdgeInsets.all(18.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10.0, // Espacio horizontal entre columnas
                mainAxisSpacing: 10.0, // Espacio vertical entre filas
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                final button = visibleButtons[index];
                return SoundButton(button: button);
              },
            ),
          );
        },
      ),
    );
  }
}
