/// scrollbar config
class PdfScrollbarConfig {
  /// show or hide
  final bool enable;

  /// position top
  final double? top;

  /// position right
  final double? right;

  /// position bottom
  final double? bottom;

  /// position left
  final double? left;
  /// new
  const new({
    required this.enable,
    required this.right,
    this.top = 0,
    this.bottom = 0,
    required this.left,
  });

  /// disable
  factory PdfScrollbarConfig.disable() =>
      PdfScrollbarConfig(enable: false, right: null, left: null);

  /// left side
  factory PdfScrollbarConfig.left(double leftPosition) =>
      PdfScrollbarConfig(enable: true, right: null, left: leftPosition);

  /// righ side
  factory PdfScrollbarConfig.right(double rightPosition) =>
      PdfScrollbarConfig(enable: true, right: rightPosition, left: null);
  /// copy
  PdfScrollbarConfig copyWith({
    bool? enable,
    double? top,
    double? right,
    double? bottom,
    double? left,
  }) {
    return PdfScrollbarConfig(
      enable: enable ?? this.enable,
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
      left: left ?? this.left,
    );
  }
}
