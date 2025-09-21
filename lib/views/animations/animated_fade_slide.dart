import 'package:flutter/material.dart';

class AnimatedFadeSlide extends StatefulWidget {
  final Widget child;
  final int index;
  final Axis direction;
  final double offset;
  final Duration duration;
  final Duration? delay;
  const AnimatedFadeSlide({
    required this.child,
    required this.index,
    this.direction = Axis.vertical,
    this.offset = 0.2,
    this.duration = const Duration(milliseconds: 400),
    this.delay,
    super.key,
  });

  @override
  State<AnimatedFadeSlide> createState() => _AnimatedFadeSlideState();
}

class _AnimatedFadeSlideState extends State<AnimatedFadeSlide> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay ?? Duration(milliseconds: 60 * widget.index), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    Offset slideOffset = widget.direction == Axis.horizontal
        ? Offset(widget.offset * (_visible ? 0 : 1), 0)
        : Offset(0, widget.offset * (_visible ? 0 : 1));
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: widget.duration,
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: slideOffset,
        duration: widget.duration,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
} 