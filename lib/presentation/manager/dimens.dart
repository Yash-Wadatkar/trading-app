abstract final class Space {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Radii {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;
  static const pill = 999.0;
}

abstract final class Sizes {
  static const touchTarget = 48.0;
  static const priceColumn = 128.0;
  static const liveDot = 8.0;
  static const checkBox = 22.0;
}

abstract final class Motion {
  static const fast = Duration(milliseconds: 160);
  static const flash = Duration(milliseconds: 900);
  static const pulse = Duration(milliseconds: 1400);
}
