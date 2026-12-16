/// Import this one file to get every shorthand in the app:
///
///   context.l10n.xxx          strings (core/l10n)
///   context.styles.price      named text styles (core/theme/app_text_styles.dart)
///   context.colors / textTheme / isDark / screenWidth ...   (context_extensions.dart)
///   ref.track(...) / ref.haptics.tap()                       (ref_extensions.dart)
library;

export '../l10n/l10n.dart';
export '../theme/app_text_styles.dart' show AppTextStylesContext;
export 'context_extensions.dart';
export 'ref_extensions.dart';
