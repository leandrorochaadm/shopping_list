import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart';

/// Fade + slight rise for list items, only on the first load and only for the first visible items.
///
/// Same look as the kit's `StaggeredEntrance`, but the delay is folded into one controller
/// (an `Interval` curve) instead of a per-item timer: a list that lands on the last frame of a
/// test, or a route replaced in the same frame, leaves no pending timer behind.
/// The decision is taken once per item, like in the kit.
class EntranceStagger extends StatefulWidget {
  const EntranceStagger({super.key, required this.index, required this.enabled, required this.child});

  final int index;

  /// The screen's `firstLoad` flag (true until the first list is shown).
  final bool enabled;
  final Widget child;

  @override
  State<EntranceStagger> createState() => _EntranceStaggerState();
}

class _EntranceStaggerState extends State<EntranceStagger> {
  bool? _animate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate ??= widget.enabled && !context.reduceMotion && widget.index < context.motion.staggerLimit;
  }

  @override
  Widget build(BuildContext context) {
    if (_animate != true) return widget.child;
    final motion = context.motion;
    final delay = motion.staggerInterval * widget.index;
    final total = delay + motion.slow;
    final curve = Interval(delay.inMicroseconds / total.inMicroseconds, 1, curve: motion.enter);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: curve,
      child: widget.child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: FractionalTranslation(translation: Offset(0, 0.08 * (1 - value)), child: child),
      ),
    );
  }
}
