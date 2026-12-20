import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// A reduced-motion-aware staggered fade + slide-up entrance animation widget.
/// Follows the PhysioPrime Motion System (`docs/MOTION.md`):
/// - Uses `Curves.easeOutCubic` for calm, medical-grade entrances.
/// - Respects `MediaQuery.maybeDisableAnimationsOf(context)` for accessibility.
/// - Caps stagger delays so long lists never feel sluggish.
class StaggeredEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration stepDelay;
  final Duration duration;
  final Offset beginOffset;
  final int maxStaggerIndex;

  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.stepDelay = const Duration(milliseconds: 50),
    this.duration = const Duration(milliseconds: 300),
    this.beginOffset = const Offset(0, 0.06),
    this.maxStaggerIndex = 6,
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _fadeAnimation;
  Animation<Offset>? _slideAnimation;
  Timer? _delayTimer;

  bool get _shouldAnimate => widget.index <= widget.maxStaggerIndex;

  @override
  void initState() {
    super.initState();
    if (!_shouldAnimate) return;

    final controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _controller = controller;

    final curved = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slideAnimation = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(curved);

    final totalDelay = widget.stepDelay * widget.index.clamp(0, widget.maxStaggerIndex);

    if (totalDelay == Duration.zero) {
      controller.forward();
    } else {
      _delayTimer = Timer(totalDelay, () {
        if (mounted) {
          controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_shouldAnimate || disableAnimations || _controller == null) {
      return widget.child;
    }

    return FadeTransition(
      opacity: _fadeAnimation!,
      child: SlideTransition(
        position: _slideAnimation!,
        child: widget.child,
      ),
    );
  }
}
