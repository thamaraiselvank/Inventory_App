import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';

/// English / Tamil switch. Each language is named in its own script so
/// it can be found whichever language is showing.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, this.compact = false});

  /// Smaller version for the first-run screen.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: compact
          ? const ButtonStyle(visualDensity: VisualDensity.compact)
          : null,
      segments: [
        ButtonSegment(
          value: 'en',
          icon: compact ? null : const Icon(Icons.translate),
          label: const Text('English'),
        ),
        const ButtonSegment(value: 'ta', label: Text('தமிழ்')),
      ],
      selected: {store.language},
      onSelectionChanged: (s) => store.setLanguage(s.first),
    );
  }
}
