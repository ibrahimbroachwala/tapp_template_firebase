import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_card.dart';
import '../../../../core/extensions/extensions.dart';

/// A titled group of settings rows inside a rounded card.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title.toUpperCase(),
              style: context.textTheme.labelMedium?.copyWith(color: context.colors.primary, letterSpacing: 0.8),
            ),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
