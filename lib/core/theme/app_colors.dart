import 'package:material_ui/material_ui.dart';

/// Brand colors. Change [seed] and the whole light + dark palette follows
/// (Material 3 builds every color role from it).
abstract final class AppColors {
  static const seed = Color(0xFF3D5AFE);

  // Fixed status colors, used by toasts etc.
  static const success = Color(0xFF2E7D32);
  static const error = Color(0xFFC62828);
  static const warning = Color(0xFFEF6C00);
}
