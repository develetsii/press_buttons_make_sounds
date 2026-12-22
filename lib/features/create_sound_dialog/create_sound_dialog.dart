import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:press_buttons_make_sounds/data/services/sound_button.serv.dart';
import 'package:press_buttons_make_sounds/domain/models/sound_button.model.dart';
import 'package:provider/provider.dart';

Future<void> showCreateSoundDialog(
  BuildContext context, {
  SoundButtonModel? button,
}) async {
  final result = await showDialog<SoundButtonModel>(
    context: context,
    builder: (_) => CreateSoundDialog(button: button),
  );

  if (!context.mounted || result == null) return;

  final viewModel = context.read<SoundButtonViewModel>();

  try {
    if (button == null) {
      await viewModel.addButton(result);
    } else {
      await viewModel.editButton(result);
    }
  } catch (_) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not save the sound button.')),
    );
  }
}

class CreateSoundDialog extends StatefulWidget {
  const CreateSoundDialog({super.key, required this.button});

  final SoundButtonModel? button;

  @override
  State<CreateSoundDialog> createState() => _CreateSoundDialogState();
}

class _CreateSoundDialogState extends State<CreateSoundDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  String? _audioPath;
  PlatformFile? _selectedFile;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.button?.name ?? '');

    _audioPath = widget.button?.audioPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAudio() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['mp3'],
      );

      if (!mounted || file == null) return;

      if (file.path == null) {
        _showError('Could not access the selected audio file.');
        return;
      }

      setState(() {
        _selectedFile = file;
      });
    } catch (_) {
      if (!mounted) return;
      _showError('Could not select the audio file.');
    }
  }

  Future<String> _saveAudioFile() async {
    final sourcePath = _selectedFile?.path;

    if (sourcePath == null) {
      return _audioPath!;
    }

    final appDirectory = await getApplicationDocumentsDirectory();

    final audioDirectory = Directory('${appDirectory.path}/audio');

    await audioDirectory.create(recursive: true);

    final originalName = _selectedFile!.name.replaceAll(RegExp(r'[/\\]'), '_');

    final fileName = '${DateTime.now().microsecondsSinceEpoch}_$originalName';

    final destinationPath = '${audioDirectory.path}/$fileName';

    final copiedFile = await File(sourcePath).copy(destinationPath);

    return copiedFile.path;
  }

  Future<void> _saveButton() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final audioPath = await _saveAudioFile();

      final name = _nameController.text.trim();

      final updatedButton = widget.button == null
          ? SoundButtonModel(name: name, audioPath: audioPath)
          : widget.button!.copyWith(name: name, audioPath: audioPath);

      if (!mounted) return;

      Navigator.pop(context, updatedButton);
    } catch (_) {
      if (!mounted) return;

      _showError('Could not save the audio file.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String? get _displayAudioName {
    if (_selectedFile != null) {
      return _selectedFile!.name;
    }

    if (_audioPath == null || _audioPath!.isEmpty) {
      return null;
    }

    return Uri.file(_audioPath!).pathSegments.last;
  }

  @override
  Widget build(BuildContext context) {
    final button = widget.button;
    final audioName = _displayAudioName;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      scrollable: true,
      constraints: const BoxConstraints(maxWidth: 480),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      title: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.library_music_outlined,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  button == null ? 'New sound button' : 'Edit sound button',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  button == null
                      ? 'Add a name and choose an MP3.'
                      : 'Update the name or audio.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: const Icon(Icons.label_outline),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text('Audio file', style: textTheme.titleSmall),
            const SizedBox(height: 10),
            if (audioName == null)
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _pickAudio,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.audio_file_outlined),
                label: const Text('Choose an MP3 file'),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  border: Border.all(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            audioName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedFile == null
                                ? 'Current audio file'
                                : 'MP3 selected',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove audio',
                      icon: const Icon(Icons.close),
                      onPressed: _isSaving
                          ? null
                          : () {
                              setState(() {
                                _audioPath = null;
                                _selectedFile = null;
                              });
                            },
                    ),
                  ],
                ),
              ),
            FormField<String>(
              initialValue: _audioPath,
              validator: (_) {
                if (_audioPath == null && _selectedFile == null) {
                  return 'Select an audio file.';
                }
                return null;
              },
              builder: (field) {
                return field.hasError
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8, left: 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 16,
                              color: colorScheme.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                field.errorText!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _isSaving ? null : _saveButton,
          icon: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_rounded),
          label: const Text('Save'),
        ),
      ],
    );
  }
}
