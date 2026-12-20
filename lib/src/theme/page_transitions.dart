import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Маршрут экрана приложения: мягкая анимация открытия и свайп назад
/// от левого края (как в iOS).
class AppPageRoute<T> extends MaterialPageRoute<T> {
  AppPageRoute({required super.builder, super.settings});

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final transition = SoftPageTransitionsBuilder().buildTransitions<T>(
      this,
      context,
      animation,
      secondaryAnimation,
      child,
    );
    final navigator = this.navigator;
    final controller = this.controller;
    if (navigator == null || controller == null) return transition;
    return _EdgeSwipeBack(
      enabled: () => !isFirst && popGestureEnabled && isCurrent,
      navigator: navigator,
      controller: controller,
      child: transition,
    );
  }
}

/// Мягкий переход между экранами: новый экран плавно проявляется,
/// чуть поднимаясь и увеличиваясь; предыдущий слегка отдаляется.
/// Во время свайпа назад экраны просто сдвигаются по горизонтали за пальцем.
class SoftPageTransitionsBuilder extends PageTransitionsBuilder {
  const SoftPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, 0.7, curve: Curves.easeOut),
      reverseCurve: const Interval(0.3, 1, curve: Curves.easeIn),
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        final swiping = route.navigator?.userGestureInProgress ?? false;
        if (swiping) {
          // Свайп: текущий экран идёт за пальцем, предыдущий — с параллаксом.
          final width = MediaQuery.sizeOf(context).width;
          final dx =
              (1 - animation.value) * width -
              secondaryAnimation.value * width * 0.25;
          return Transform.translate(
            offset: Offset(dx, 0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: animation.value < 1
                    ? const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 18,
                          offset: Offset(-4, 0),
                        ),
                      ]
                    : const [],
              ),
              child: child,
            ),
          );
        }
        final t = enter.value;
        final back = exit.value;
        return Opacity(
          opacity: fade.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 24),
            child: Transform.scale(
              scale: (0.97 + 0.03 * t) * (1 - 0.03 * back),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

const softPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: SoftPageTransitionsBuilder(),
    TargetPlatform.iOS: SoftPageTransitionsBuilder(),
    TargetPlatform.macOS: SoftPageTransitionsBuilder(),
  },
);

/// Свайп от левого края экрана для возврата назад.
class _EdgeSwipeBack extends StatefulWidget {
  const _EdgeSwipeBack({
    required this.enabled,
    required this.navigator,
    required this.controller,
    required this.child,
  });

  final bool Function() enabled;
  final NavigatorState navigator;
  final AnimationController controller;
  final Widget child;

  @override
  State<_EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<_EdgeSwipeBack> {
  static const _edgeWidth = 24.0;
  static const _minFlingVelocity = 1.0; // ширин экрана в секунду

  late final HorizontalDragGestureRecognizer _recognizer;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _recognizer = HorizontalDragGestureRecognizer(debugOwner: this)
      ..onStart = _onStart
      ..onUpdate = _onUpdate
      ..onEnd = _onEnd
      ..onCancel = _onCancel;
  }

  @override
  void dispose() {
    _recognizer.dispose();
    if (_active) widget.navigator.didStopUserGesture();
    super.dispose();
  }

  double get _width => context.size?.width ?? MediaQuery.sizeOf(context).width;

  void _onStart(DragStartDetails details) {
    _active = true;
    widget.navigator.didStartUserGesture();
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!_active) return;
    final delta = (details.primaryDelta ?? 0) / _width;
    widget.controller.value = (widget.controller.value - delta).clamp(0.0, 1.0);
  }

  void _onEnd(DragEndDetails details) {
    if (!_active) return;
    final velocity = details.velocity.pixelsPerSecond.dx / _width;
    final bool goBack = velocity.abs() >= _minFlingVelocity
        ? velocity > 0
        : widget.controller.value < 0.5;
    _finish(goBack);
  }

  void _onCancel() {
    if (_active) _finish(false);
  }

  void _finish(bool goBack) {
    _active = false;
    final controller = widget.controller;
    if (goBack) {
      widget.navigator.pop();
    } else {
      controller.animateTo(
        1,
        duration: Duration(
          milliseconds: (300 * (1 - controller.value)).round().clamp(80, 300),
        ),
        curve: Curves.easeOutCubic,
      );
    }
    if (controller.isAnimating) {
      late final AnimationStatusListener listener;
      listener = (status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          widget.navigator.didStopUserGesture();
          controller.removeStatusListener(listener);
        }
      };
      controller.addStatusListener(listener);
    } else {
      widget.navigator.didStopUserGesture();
    }
  }

  @override
  Widget build(BuildContext context) {
    final edge = _edgeWidth + MediaQuery.paddingOf(context).left;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: edge,
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) {
              if (widget.enabled()) _recognizer.addPointer(event);
            },
          ),
        ),
      ],
    );
  }
}
