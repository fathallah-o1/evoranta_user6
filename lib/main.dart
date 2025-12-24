import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ لقفل الاتجاه
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';


import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/notification_service.dart';

import 'package:iforenta_app_2/core/shared_preferences.dart';
import 'package:iforenta_app_2/modules/account/account_banned_view.dart';

import 'package:iforenta_app_2/modules/cart/cart_controller.dart';
import 'package:iforenta_app_2/modules/categories/categories_view.dart';
import 'package:iforenta_app_2/modules/connection/network_controller.dart';
import 'package:iforenta_app_2/modules/connection/no_connection_view.dart';
import 'package:iforenta_app_2/modules/favorites/favorites_controller.dart';
import 'package:iforenta_app_2/modules/item_detail/item_detail_controller.dart';
import 'package:iforenta_app_2/modules/item_detail/item_detail_view.dart';
import 'package:iforenta_app_2/modules/orders/my_orders_page.dart';
import 'package:iforenta_app_2/modules/orders/order_tracking_view.dart';
import 'package:iforenta_app_2/modules/orders/order_details_view.dart';
import 'package:iforenta_app_2/modules/orders/order_details_controller.dart';
import 'package:iforenta_app_2/modules/splash/splash_controller.dart';

import 'modules/account/profile_view.dart';
import 'core/session.dart';
import 'theme/app_theme.dart';
import 'app_routes.dart';

import 'modules/addresses/addresses_view.dart';
import 'auth/login/login_view.dart';
import 'auth/register/register_view.dart';

import 'modules/root/root_view.dart';
import 'modules/cart/cart_view.dart';
import 'modules/favorites/favorites_view.dart';

import 'modules/items/items_controller.dart';
import 'modules/items/items_view.dart';

import 'modules/splash/splash_screen.dart';
import 'modules/account/account_view.dart';
import 'modules/account/account_controller.dart';

import 'modules/addresses/map_pick_view.dart';
import 'modules/account/developers_view.dart';
import 'core/theme_service.dart'; // ✅ خدمة الثيم (الوضع الليلي)

/// 🔥 تفعيل لوجيك طباعة الأخطاء
void setupErrorHandling() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('🔥 [Flutter Error] ${details.exception}');
    debugPrint(details.stack.toString());
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('🔥 [Dart Error] $error');
    debugPrint(stack.toString());
    return true;
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupErrorHandling();

  // ✅ قفل التطبيق على الوضع العمودي فقط
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 👇👇👇 تهيئة الكاش
  await GetStorage.init();

  // ✅ تهيئة الجلسة
  await Session.init();
  Get.put(ConnectionController(), permanent: true);
  await PrefsService.init();

  // ✅ تهيئة الإشعارات (Firebase + FCM + Local Notifications)
  await NotificationService.init();

  runApp(const EvorantaApp());
}

class EvorantaApp extends StatelessWidget {
  const EvorantaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 🎨 خلفية كريمية موحدة (تحل مشكلة الشاشة السوداء في الثيم الفاتح)
    const cream = Color(0xFFF6F5F3);

    final baseLight = AppTheme.light;
    final baseDark = AppTheme.dark;

    // 🎨 ثيم فاتح مع الخلفية الكريمية + انتقالات iOS
    final lightTheme = baseLight.copyWith(
      scaffoldBackgroundColor: cream,
      canvasColor: cream,
      dialogBackgroundColor: cream,
      colorScheme: baseLight.colorScheme.copyWith(
        background: cream,
        surface: Colors.white,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        },
      ),
    );

    // 🌙 ثيم ليلي مع نفس انتقالات iOS (الأيقونات لونها 0xFF6F3F17 داخل AppTheme.dark)
    final darkTheme = baseDark.copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        },
      ),
    );

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EVORANTA',

      // ✅ نحصر تكبير/تصغير الخط في مدى آمن لكل التطبيق
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final safeTextScale = mq.textScaleFactor.clamp(0.9, 1.1);

        return MediaQuery(
          data: mq.copyWith(
            textScaleFactor: safeTextScale,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },

      // 🎨 ربط الثيمات مع خدمة الوضع الليلي
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeService().theme,

      locale: const Locale('ar', 'LY'),
      fallbackLocale: const Locale('ar', 'LY'),

      initialRoute: AppRoutes.splash,

      /// 🎞️ جعل GetX يستخدم ترانزشن iOS افتراضيًا
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 260),
      opaqueRoute: false,
      popGesture: true, // سحب من الحافة للرجوع (لو مدعوم)

      // Inject Controllers
      initialBinding: BindingsBuilder(() {
        Get.lazyPut<CartController>(() => CartController(), fenix: true);
        Get.lazyPut<FavoritesController>(() => FavoritesController(), fenix: true);
        Get.lazyPut<AccountController>(() => AccountController(), fenix: true);
      }),

      getPages: [
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashView(),
          transition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 250),
        ),

        GetPage(
          name: AppRoutes.login,
          page: () => const LoginView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.register,
          page: () => const RegisterView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.home,
          page: () => const RootView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.cart,
          page: () => const CartView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.addresses,
          page: () => const AddressesView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.favorites,
          page: () => const FavoritesScreen(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.developersView,
          page: () => const DevelopersViewPage(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: '/orders',
          page: () => const MyOrdersPage(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.items,
          page: () => const ItemsView(),
          binding: BindingsBuilder(() {
            Get.lazyPut<ItemsController>(() => ItemsController(), fenix: true);
          }),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: '/order-details',
          page: () => const OrderDetailsView(),
          binding: BindingsBuilder(() => Get.put(OrderDetailsController())),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.profileView,
          page: () => const ProfileViewPage(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.mapPick,
          page: () => const MapPickView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.account,
          page: () => const AccountView(),
          binding: BindingsBuilder(() {
            Get.lazyPut<AccountController>(() => AccountController(), fenix: true);
          }),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.itemDetail,
          page: () => ItemDetailView(),
          binding: BindingsBuilder(() => Get.put(ItemDetailController())),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.ordertracking,
          page: () => OrderTrackingView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: '/my-orders',
          page: () => const MyOrdersPage(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.categories,
          page: () => const CategoriesView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.orderDetails,
          page: () => const OrderDetailsView(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<OrderDetailsController>()) {
              Get.put(OrderDetailsController());
            }
          }),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: AppRoutes.banned,
          page: () => const AccountBannedView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 260),
          opaque: false,
        ),

        GetPage(
          name: '/no_connection',
          page: () => const NoConnectionView(),
          transition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 220),
          opaque: false,
        ),
      ],
    );
  }
}
