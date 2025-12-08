/// Sistema de espaçamentos ZapServ
class ZapSpacing {
  ZapSpacing._();

  static const double xs = 4.0;
  static const double s = 8.0;
  static const double m = 16.0;
  static const double l = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Espaçamentos específicos
  static const double cardPadding = m;
  static const double screenPadding = l;
  static const double sectionSpacing = l;
  static const double itemSpacing = m;
}

/// Sistema de raios de borda
class ZapRadius {
  ZapRadius._();

  static const double xs = 4.0;
  static const double s = 8.0;
  static const double m = 12.0;
  static const double l = 16.0;
  static const double xl = 24.0;
  static const double full = 9999.0;
}

/// Sistema de elevação/sombras
class ZapElevation {
  ZapElevation._();

  static const double none = 0.0;
  static const double low = 2.0;
  static const double medium = 4.0;
  static const double high = 8.0;
}
