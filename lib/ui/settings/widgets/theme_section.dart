import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tekton_core/tekton_core.dart';

import '../../../domain/models/theme_preference.dart';
import '../view_model/theme_preference_view_model.dart';
import 'theme_preference_label.dart';

/// The "Aparência" section of Settings: automatic, light or dark.
class ThemeSection extends ConsumerWidget {
  const ThemeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themePreferenceViewModelProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Aparência', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ChoicePicker<ThemePreference>(
          key: const ValueKey('theme-picker'),
          options: ThemePreference.values,
          selected: selected,
          labelOf: (preference) => preference.label,
          onChanged: (preference) async {
            final messenger = ScaffoldMessenger.of(context);
            final error = await ref.read(themePreferenceViewModelProvider.notifier).choose(preference);
            if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
          },
        ),
      ],
    );
  }
}
