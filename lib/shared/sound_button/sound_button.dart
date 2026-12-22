import 'package:flutter/material.dart';
import 'package:press_buttons_make_sounds/domain/models/sound_button.model.dart';

//import 'package:audioplayers/audioplayers.dart';

class SoundButton extends StatelessWidget {
  // un botón que reprudce un sonido al ser presionado
  // el sonido se pasa como parámetro al constructor
  final SoundButtonModel button;

  const SoundButton({super.key, required this.button});

  @override
  Widget build(BuildContext context) {
    //final AudioPlayer audioPlayer = AudioPlayer();
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = button.color == null
        ? colorScheme.primary
        : Color(button.color!);
    final foregroundColor = button.color == null
        ? colorScheme.onPrimary
        : ThemeData.estimateBrightnessForColor(backgroundColor) ==
              Brightness.dark
        ? Colors.white
        : Colors.black;
    final favoriteLabel = button.isFavorite ? 'favorite' : 'not favorite';

    return Semantics(
      label: '${button.name}, $favoriteLabel',
      button: true,
      child: ElevatedButton(
        onPressed: () async {
          try {
            // await audioPlayer.play(AssetSource(soundPath));
          } catch (e) {
            debugPrint('Error al reproducir el sonido: $e');
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.all(14),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: foregroundColor.withValues(alpha: 0.18)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (button.isFavorite)
              Align(
                alignment: Alignment.topRight,
                child: Tooltip(
                  message: 'Favorite',
                  child: Icon(Icons.star_rounded, size: 22),
                ),
              ),
            const Spacer(),
            Text(
              button.name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w700,
                height: 1.05,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
