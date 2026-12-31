import 'package:material_ui/material_ui.dart';

part 'scrollbar_widgets.dart';

/// ui scrollbar
sealed class ScrollbarBuilder {
  /// ui scrollbar
  const new();

  /// scrollbar thumb height
  double get thumbHeight;

  /// scrollbar thumb width
  double get thumbWidth;

  /// ### default Widgets
  ///
  /// `defaultScrollbar1`,`defaultScrollbarMinimal`,`defaultScrollbarNeon`,`defaultScrollbarCyber`,
  /// `defaultScrollbarAurora`,`defaultScrollbarGlass`,
  /// `defaultScrollbarCyberDots`,`defaultScrollbarGlow`,
  ///
  Widget get builder;

  factory ScrollbarBuilder.scrollbar1() => const Scrollbar1();
  factory ScrollbarBuilder.minimal() => const ScrollbarMinimal();
  factory ScrollbarBuilder.neon() => const ScrollbarNeon();
  factory ScrollbarBuilder.cyber() => const ScrollbarCyber();
  factory ScrollbarBuilder.aurora() => const ScrollbarAurora();
  factory ScrollbarBuilder.gass() => const ScrollbarGlass();
  factory ScrollbarBuilder.cyberDots() => const ScrollbarCyberDots();
  factory ScrollbarBuilder.glow() => const ScrollbarGlow();
}
