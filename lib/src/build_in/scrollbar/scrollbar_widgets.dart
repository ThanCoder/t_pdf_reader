// ignore_for_file: public_member_api_docs

part of 'scrollbar_builder.dart';

/// Shared scrollbar thumb
class _ScrollbarThumb extends StatelessWidget {
  const _ScrollbarThumb({
    required this.width,
    required this.height,
    required this.decoration,
    this.duration = const Duration(milliseconds: 200),
    this.child,
  });

  final double width;
  final double height;
  final BoxDecoration decoration;
  final Duration duration;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        width: width,
        height: height,
        decoration: decoration,
        child: child,
      ),
    );
  }
}

/// Scrollbar1
class Scrollbar1 extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.teal.shade400, Colors.teal.shade700],
      ),
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.teal.withValues(alpha: .2),
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Center(
      child: Container(
        width: 3,
        height: 13,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .7),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    ),
  );
}

/// Minimal
class ScrollbarMinimal extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    duration: const Duration(milliseconds: 150),
    decoration: BoxDecoration(
      color: Colors.blueGrey.shade400.withValues(alpha: .8),
      borderRadius: BorderRadius.circular(99),
    ),
  );
}

/// Neon
class ScrollbarNeon extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.purpleAccent.shade400, Colors.pinkAccent.shade400],
      ),
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: Colors.purpleAccent.withValues(alpha: .3),
          blurRadius: 7,
        ),
      ],
    ),
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (_) => Container(
            width: 3,
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Cyber
class ScrollbarCyber extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF00E5FF), Color(0xFF536DFE), Color(0xFF7C4DFF)],
      ),
      borderRadius: BorderRadius.circular(99),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF00E5FF).withValues(alpha: .3),
          blurRadius: 7,
        ),
      ],
    ),
    child: Center(
      child: Container(
        width: 3,
        height: thumbHeight * .45,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    ),
  );
}

/// Aurora
class ScrollbarAurora extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF00C9A7), Color(0xFF00C853), Color(0xFFAEEA00)],
      ),
      borderRadius: BorderRadius.circular(99),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF00C853).withValues(alpha: .25),
          blurRadius: 8,
        ),
      ],
    ),
    child: Center(
      child: Container(
        width: 3,
        height: thumbHeight * .35,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    ),
  );
}

/// Glass
class ScrollbarGlass extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    decoration: BoxDecoration(
      color: Colors.blueGrey.withValues(alpha: .3),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(
        color: Colors.blueGrey.withValues(alpha: .65),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 6),
      ],
    ),
    child: Center(
      child: Container(
        width: 3,
        height: thumbHeight * .5,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    ),
  );
}

/// CyberDots
class ScrollbarCyberDots extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFF2D95), Color(0xFFB14EFF), Color(0xFF7048E8)],
      ),
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFFF2D95).withValues(alpha: .3),
          blurRadius: 7,
        ),
      ],
    ),
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (_) => Container(
            width: 2.5,
            height: 2.5,
            margin: const EdgeInsets.symmetric(horizontal: 1.2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Glow
class ScrollbarGlow extends ScrollbarBuilder {
  const new();

  @override
  double get thumbHeight => 40;

  @override
  double get thumbWidth => 20;

  @override
  Widget get builder => _ScrollbarThumb(
    width: thumbWidth,
    height: thumbHeight,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.blueGrey.shade200, Colors.blueGrey.shade400],
      ),
      borderRadius: BorderRadius.circular(99),
      boxShadow: [
        BoxShadow(
          color: Colors.lightBlueAccent.withValues(alpha: .35),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ],
    ),
  );
}
