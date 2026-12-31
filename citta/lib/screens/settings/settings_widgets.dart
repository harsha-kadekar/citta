import 'package:flutter/material.dart';
import '../../theme/adaptive_colors.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.adaptiveColors.textHint,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SettingsTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing ??
          Icon(Icons.chevron_right,
              color: context.adaptiveColors.textHint, size: 20),
      onTap: onTap,
    );
  }
}

/// Rebuilds [builder] each time its screen is shown again: when its tab in
/// MainShell's `IndexedStack` becomes visible, and when the app comes back to
/// the foreground (issue #241).
///
/// Settings sections are const widgets kept alive by the `IndexedStack`, so
/// they rebuild only when `AppState` changes. Anything a section reads from
/// outside `AppState`, such as whether a custom audio file still exists,
/// would otherwise go stale until the app restarts.
class RebuildWhenShown extends StatefulWidget {
  const RebuildWhenShown({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<RebuildWhenShown> createState() => _RebuildWhenShownState();
}

class _RebuildWhenShownState extends State<RebuildWhenShown> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Registers a dependency on the enclosing IndexedStack's visibility, so
    // this rebuilds when the tab is shown again.
    Visibility.of(context);
    return widget.builder(context);
  }
}
