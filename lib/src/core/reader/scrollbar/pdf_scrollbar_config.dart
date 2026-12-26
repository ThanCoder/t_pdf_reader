class PdfScrollbarConfig {
  final bool enable;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;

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
