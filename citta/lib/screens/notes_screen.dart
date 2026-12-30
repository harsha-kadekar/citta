import 'dart:async';

import 'package:flutter/material.dart';
import 'package:citta/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/session_model.dart';
import '../providers/app_state.dart';
import '../theme/adaptive_colors.dart';
import '../utils/formatters.dart';
import '../widgets/tag_chip.dart';

class NotesScreen extends StatefulWidget {
  final SessionModel session;

  const NotesScreen({super.key, required this.session});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _notesController = TextEditingController();
  final Set<String> _selectedTags = {};
  int _wordCount = 0;
  // Set once the user chose Discard, so the pop it triggers isn't blocked
  // by the PopScope below (which asks again otherwise).
  bool _leaving = false;
  // Set while Save/Skip is writing. Back is ignored meanwhile: the write's
  // own pop closes this screen, and a discard dialog opened in between
  // would take that pop instead and leave the user stuck here.
  bool _saving = false;
  static const int _maxWords = 500;

  @override
  void initState() {
    super.initState();
    _notesController.addListener(_updateWordCount);
  }

  void _updateWordCount() {
    final text = _notesController.text.trim();
    final words = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
    setState(() => _wordCount = words);
  }

  void _onTextChanged(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    final words = text.split(RegExp(r'\s+'));
    if (words.length > _maxWords) {
      // Truncate to max words
      final truncated = words.take(_maxWords).join(' ');
      _notesController.text = truncated;
      _notesController.selection = TextSelection.fromPosition(
        TextPosition(offset: truncated.length),
      );
    }
  }

  Future<void> _saveSession({bool skip = false}) async {
    if (_saving) return;
    // setState, so PopScope's canPop is rebuilt to false before a Back can
    // arrive (it would otherwise keep the last build's value).
    setState(() => _saving = true);
    final appState = context.read<AppState>();
    final route = ModalRoute.of(context);
    final session = widget.session.copyWith(
      notes: skip ? null : _notesController.text.trim(),
      tags: skip ? [] : _selectedTags.toList(),
    );
    // The session was already stored when the sit ended (issue #218), so
    // this replaces that copy rather than adding a second one. Upserting
    // (not a pure update) still stores it if that first write failed.
    try {
      await appState.upsertSession(session);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
    _clearMarkerOnceStored(appState);
    // Close this screen's own route, whatever is above it. A bare pop()
    // would close the top route instead: the screen beneath once this one
    // has already gone, or a route pushed over it while the write ran
    // (leaving this screen behind, with _saving still set).
    if (!mounted || route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  /// Leaving by Back keeps the session without notes. It was normally
  /// stored when the sit ended; this stores it now if that write failed, and
  /// is a no-op otherwise. Fire-and-forget: AppState outlives this screen.
  void _keepSessionOnLeave() {
    final appState = context.read<AppState>();
    unawaited(appState
        .addSessionIfAbsent(widget.session)
        .then((_) => _clearMarkerOnceStored(appState))
        .catchError((Object _) {}));
  }

  /// If storing the session when the sit ended failed, its in-progress
  /// marker was kept as a backup. Once this screen has stored the session,
  /// that backup is stale: left behind, start-up recovery would bring the
  /// session back even after the user deleted it. Only clears a marker that
  /// belongs to this session; a no-op when HomeScreen already cleared it.
  void _clearMarkerOnceStored(AppState appState) {
    unawaited(appState
        .clearInProgressSessionFor(widget.session.id)
        .catchError((Object _) {}));
  }

  /// Whether leaving now would lose something the user entered here.
  bool get _hasUnsavedInput =>
      _notesController.text.trim().isNotEmpty || _selectedTags.isNotEmpty;

  /// System Back: the session itself is already stored, so with nothing
  /// entered this just leaves. With a typed note or selected tags it asks
  /// first; Discard leaves without them, Keep editing stays here.
  Future<void> _onBackPressed() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.notesDiscardMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.notesKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.notesDiscardConfirm),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      _leaving = true;
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final l10n = AppLocalizations.of(context)!;
    final availableTags = appState.config.tags;
    final colorScheme = Theme.of(context).colorScheme;
    final adaptiveColors = context.adaptiveColors;

    return PopScope(
      canPop: _leaving || (!_saving && !_hasUnsavedInput),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          // Save/Skip already stored the session with its notes.
          if (!_saving) _keepSessionOnLeave();
          return;
        }
        if (!_saving) _onBackPressed();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.notesTitle),
          leading: const SizedBox.shrink(),
          actions: [
            TextButton(
              onPressed: () => _saveSession(skip: true),
              child: Text(l10n.actionSkip),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: adaptiveColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.self_improvement,
                          color: colorScheme.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        formatDuration(widget.session.duration),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (widget.session.completedFully) ...[
                        const SizedBox(width: 12),
                        Icon(Icons.check_circle,
                            color: colorScheme.primary, size: 18),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Notes input
                Text(
                  l10n.notesPrompt,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 8,
                  onChanged: _onTextChanged,
                  decoration: InputDecoration(
                    hintText: l10n.notesHint,
                    counterText: l10n.notesWordCount(_wordCount),
                    counterStyle: TextStyle(
                      color: _wordCount >= _maxWords
                          ? colorScheme.error
                          : adaptiveColors.textHint,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Tags
                Text(
                  l10n.notesTags,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableTags.map((tag) {
                    final selected = _selectedTags.contains(tag);
                    return SelectableTagChip(
                      label: tag,
                      selected: selected,
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedTags.remove(tag);
                          } else {
                            _selectedTags.add(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 40),
                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _saveSession(),
                    child: Text(l10n.actionSave),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
