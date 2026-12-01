import 'package:flutter/material.dart';

/// The fill of a field that is showing a value the user cannot type into.
///
/// `AppTextField` defaults its `disabledFillColor` to `Colors.grey.shade800`,
/// which would paint a near-black box in the middle of a light screen. The app
/// has a light and a dark theme (from `tekton_core`).
///
/// The color comes from the scheme, not from a literal, so it follows the mode
/// that is active.
Color appDisabledFillColor(BuildContext context) => Theme.of(context).colorScheme.surfaceContainerHighest;
