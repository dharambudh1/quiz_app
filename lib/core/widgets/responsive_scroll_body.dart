import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Common responsive scrollable layout shared across all screens.
///
/// Wraps content in [SafeArea], [SingleChildScrollView], and a centered
/// [ConstrainedBox] so both portrait phones and landscape tablets scroll cleanly.
class ResponsiveScrollBody extends StatelessWidget {
  const ResponsiveScrollBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
