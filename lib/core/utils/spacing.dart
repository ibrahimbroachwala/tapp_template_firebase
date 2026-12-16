import 'package:flutter/widgets.dart';

// Spacing helpers: use these instead of bare SizedBoxes between widgets.
//
//   Column(children: [title, verticalSpace(8), subtitle])
//   Row(children: [icon, horizontalSpace(12), label])

/// Empty vertical gap of [height] logical pixels (for Columns / ListViews).
Widget verticalSpace(double height) => SizedBox(height: height);

/// Empty horizontal gap of [width] logical pixels (for Rows).
Widget horizontalSpace(double width) => SizedBox(width: width);
