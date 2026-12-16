import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../extensions/extensions.dart';

/// A rounded card. Color, elevation and radius come from `cardTheme` in app_theme.dart.
///
///   AppCard(child: Text('Hello'))
///   AppCard(onTap: _open, child: ...)                     // tappable, with ripple
///   AppCard(selected: isChosen, onTap: _choose, child: ...)  // selectable (e.g. plans)
///   AppCard(padding: EdgeInsets.zero, child: Column(children: tiles))  // list of ListTiles
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Null: a plain card. True / false: a selectable card with a primary / subtle border.
  final bool? selected;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final selected = this.selected;

    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      shape: selected == null
          ? null // theme default
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
            ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
