import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/splash/presentation/controllers/splash_controller.dart';
import '../../features/splash/presentation/pages/not_found_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';
import 'main_tab_shell.dart';

/// 全局根导航 Key Provider
/// 
/// 逻辑说明：
/// 使用 GlobalKey<NavigatorState> 可以让我们在不依赖 BuildContext 的情况下（例如在 Provider 或 Service 中）
/// 直接进行全局弹窗或路由跳转。
final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(),
  name: 'rootNavigatorKeyProvider',
);

/// 核心路由配置 Provider
/// 
/// 该 Provider 负责初始化 GoRouter，并定义了应用内最关键的“重定向守卫”逻辑。
/// 通过监听 [authControllerProvider] 和 [appBootstrapProvider]，实现认证状态与 UI 的自动同步。
final routerProvider = Provider<GoRouter>((ref) {
  // 监听认证状态（登录、未登录、初始状态）
  final auth = ref.watch(authControllerProvider);
  // 监听应用启动引导状态（是否正在加载初始化数据）
  final bootstrap = ref.watch(appBootstrapProvider);
  // 获取根导航 Key
  final navigatorKey = ref.watch(rootNavigatorKeyProvider);

  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.splash,
    
    /// 路由重定向守卫 (Redirect Guard)
    /// 
    /// 这是应用的安全屏障，决定了用户在特定状态下能访问哪些页面。
    redirect: (context, state) => authRedirect(
      bootstrapping: bootstrap.isLoading || bootstrap.hasError,
      status: auth.status,
      location: state.matchedLocation,
    ),
    
    /// 路由表定义
    routes: [
      // 启动页：负责品牌展示和初始化进度监控
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      // 身份认证相关页面
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      
      /// 主体功能区（采用 StatefulShellRoute 以支持底部 Tab 的状态保持）
      /// 
      /// 逻辑说明：
      /// 使用 IndexedStack 模式，切换 Tab 时不会销毁页面，用户回退或重新点击 Tab 时
      /// 仍能看到之前的页面滚动位置和输入状态。
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainTabShell(navigationShell: navigationShell),
        branches: [
          // 分支 1：首页
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // 分支 2：设置中心
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
    
    // 全局 404 错误页
    errorBuilder: (context, state) => const NotFoundPage(),
  );
}, name: 'routerProvider');

const _publicRoutes = {AppRoutes.login, AppRoutes.register};

/// 启动与登录守卫。引导未完成或登录态未知时留在启动页。
String? authRedirect({
  required bool bootstrapping,
  required AuthStatus status,
  required String location,
}) {
  if (bootstrapping) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }
  if (status == AuthStatus.unknown) {
    return AppRoutes.splash;
  }
  final authenticated = status == AuthStatus.authenticated;
  if (!authenticated && !_publicRoutes.contains(location)) {
    return AppRoutes.login;
  }
  if (authenticated &&
      (_publicRoutes.contains(location) || location == AppRoutes.splash)) {
    return AppRoutes.home;
  }
  return null;
}
