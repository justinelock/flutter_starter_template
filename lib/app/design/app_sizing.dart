class AppSizing {
  const AppSizing._();

  /// iOS 26 标准：胶囊与屏幕底边留白，与 Home Indicator 区域重叠约 20pt。
  static const double tabBarVerticalPaddingIos = 20;

  /// Android 手势/三键导航区略紧凑一些。
  static const double tabBarVerticalPaddingAndroid = 12;
}
