import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:citta/l10n/app_localizations.dart';
import '../../providers/app_state.dart';
import '../../services/custom_audio_store.dart';
import 'audio_picker.dart';
import 'settings_widgets.dart';

class BgMusicSection extends StatelessWidget {
  const BgMusicSection({super.key});

  // Re-checks whether a custom file still exists each time the section is
  // shown again (issue #241).
  @override
  Widget build(BuildContext context) =>
      RebuildWhenShown(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    final appState = context.watch<AppState>();
    final config = appState.config;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsTile(
          title: l10n.settingsMusicFile,
          subtitle: switch (config.backgroundMusic) {
            null => l10n.settingsMusicNone,
            final music when isCustomAudioMissing(music) =>
              l10n.settingsAudioFileMissing,
            _ => l10n.settingsMusicSelected,
          },
          onTap: () => _pickBackgroundMusic(context, appState),
        ),
        if (config.backgroundMusic != null)
          ListTile(
            leading:
                Icon(Icons.clear, color: Theme.of(context).colorScheme.error),
            title: Text(l10n.settingsRemoveMusic),
            onTap: () {
              appState.mutateAudioConfig(
                  (current) => current.copyWith(backgroundMusic: null));
            },
          ),
      ],
    );
  }

  Future<void> _pickBackgroundMusic(
      BuildContext context, AppState appState) async {
    final selection =
        await pickCustomAudioSelection(appState.customAudioStore);
    if (selection != null) {
      appState.mutateAudioConfig(
          (current) => current.copyWith(backgroundMusic: selection));
    }
  }
}
