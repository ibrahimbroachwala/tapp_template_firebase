import 'package:flutter/widgets.dart';

/// The root navigator. Lets code without a BuildContext reach the app's
/// navigator and overlay: UpgradeAlert (app.dart) and AppToast use it.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
