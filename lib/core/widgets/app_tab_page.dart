import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../app/theme/theme_extensions.dart';

/// Tab 分支页脚手架：透明背景，不重复铺底栏。
///
/// 与 [MainTabShell] 的外层 [AppGlassScaffold] 配合，共享同一玻璃层与底部导航，
/// 避免 Stack 叠加导致底栏不透明、底部留白过大。
class AppTabPage extends StatelessWidget {
  const AppTabPage({
    required this.body,
    this.appBar,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return lg.GlassScaffold(
      backgroundColor: context.colorScheme.surface.withValues(alpha: 0),
      // 脚手架已经把正文顶到导航栏下方，ListView 不要再加一次状态栏间距。
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: body,
      ),
      appBar: appBar,
      extendBody: false,
      edgeFade: false,
    );
  }
}
