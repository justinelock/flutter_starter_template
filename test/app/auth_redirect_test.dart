import 'package:flutter_starter_template/app/router/app_router.dart';
import 'package:flutter_starter_template/app/router/app_routes.dart';
import 'package:flutter_starter_template/features/auth/presentation/controllers/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('auth redirect keeps splash until bootstrap and auth are ready', () {
    expect(
      authRedirect(
        bootstrapping: true,
        status: AuthStatus.unauthenticated,
        location: AppRoutes.home,
      ),
      AppRoutes.splash,
    );
    expect(
      authRedirect(
        bootstrapping: true,
        status: AuthStatus.unknown,
        location: AppRoutes.splash,
      ),
      isNull,
    );
    expect(
      authRedirect(
        bootstrapping: false,
        status: AuthStatus.unknown,
        location: AppRoutes.home,
      ),
      AppRoutes.splash,
    );
  });

  test('auth redirect sends guests to login and users home', () {
    expect(
      authRedirect(
        bootstrapping: false,
        status: AuthStatus.unauthenticated,
        location: AppRoutes.splash,
      ),
      AppRoutes.login,
    );
    expect(
      authRedirect(
        bootstrapping: false,
        status: AuthStatus.unauthenticated,
        location: AppRoutes.login,
      ),
      isNull,
    );
    expect(
      authRedirect(
        bootstrapping: false,
        status: AuthStatus.authenticated,
        location: AppRoutes.login,
      ),
      AppRoutes.home,
    );
    expect(
      authRedirect(
        bootstrapping: false,
        status: AuthStatus.authenticated,
        location: AppRoutes.home,
      ),
      isNull,
    );
  });
}
