import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import '../../models/audio_source.dart';
import '../../services/custom_audio_store.dart';

/// Opens the OS file picker restricted to audio files and returns the
/// selected file as a custom [AudioSource], or `null` if the user cancelled
/// or the picker returned no usable path.
///
/// The picked file is copied into [store], since file_picker's own copy sits
/// in the app's cache and goes away when the cache is cleared (issue #220).
/// If the copy fails, this returns `null` and the setting stays as it was.
Future<AudioSource?> pickCustomAudioSelection(CustomAudioStore store) async {
  final result = await FilePicker.platform.pickFiles(type: FileType.audio);
  final path = result?.files.single.path;
  if (path == null) return null;
  // file_picker's cache is left alone: another setting may still use a
  // file there that could not be moved at startup.
  try {
    return await store.importPicked(path);
  } catch (e) {
    debugPrint('pickCustomAudioSelection: could not keep "$path": $e');
    return null;
  }
}
