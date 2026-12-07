import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../app/theme/theme_extensions.dart';

/// 项目统一脚手架：背景渐变 + `liquid_glass_widgets` 的 [lg.GlassScaffold]。
class AppGlassScaffold extends StatelessWidget {
  const AppGlassScaffold({
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    /// 页面级渐变；未指定时回退到 [AppGradients.appBackground]。
    this.backgroundGradient,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Gradient? backgroundGradient;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final gradient = backgroundGradient ?? context.gradients.appBackground;

    final background = DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
    );

    // 1.x 的 GlassScaffold 内部是 CupertinoPageScaffold，不再注册 Material Scaffold。
    // 外层透明 Scaffold 只给 ScaffoldMessenger 提供 SnackBar 宿主，键盘避让仍由玻璃层处理。
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: lg.GlassScaffold(
        background: background,
        settings: glass.pageSettings,
        body: body,
        appBar: appBar,
        bottomBar: bottomNavigationBar,
        // 页面画到状态栏后面，导航栏底色才能铺进状态栏。
        edgeToEdge: true,
      ),
    );
  }
}
