import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iforenta_app_2/modules/account/account_view.dart';
import 'package:iforenta_app_2/modules/orders/my_orders_page.dart';
import 'package:iforenta_app_2/modules/search/search_view.dart';

import '../../home/home_view.dart';
import 'root_controller.dart';

class RootView extends StatelessWidget {
  const RootView({super.key});

  // 🎨 نفس روح الألوان الموجودة في الهوم / طلباتي
  static const Color kPrimary = Color(0xFF6F3F17); // البني الثقيل الأساسي
  static const Color kAccent = kPrimary;           // نخلي الأكسنت نفس البني
  static const Color kBg = Color(0xFFF7F4EF);      // خلفية كريمية ناعمة مثل طلباتي
  static const Color kNavBg = Colors.white;        // خلفية تحت البار
  static const Color kPill = Color(0xFFEADFD3);    // كبسولة تبويب فاتحة دافئة

  @override
  Widget build(BuildContext context) {
    final rc = Get.put(RootController(), permanent: true);

    final tabs = [
      const HomeView(),      // الرئيسية
      const SearchView(),    // البحث
      const MyOrdersPage(),  // طلباتي
      const AccountView(),   // الحساب
    ];

    // 🌓 نحدد إذا الثيم داكن أو فاتح
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color scaffoldBg = isDark ? theme.scaffoldBackgroundColor : kBg;
    final Color navBg = isDark
        ? (theme.bottomNavigationBarTheme.backgroundColor ?? const Color(0xFF111111))
        : kNavBg;
    final Color barInnerBg = isDark ? theme.cardColor : Colors.white;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Obx(
        () => Scaffold(
          backgroundColor: scaffoldBg,
          body: IndexedStack(index: rc.index.value, children: tabs),

          // ✅ شريط سفلي مخصص 3D وخلفية بيضاء تحته
          bottomNavigationBar: Container(
            color: navBg, // خلفية كاملة تحت البار
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 4),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: barInnerBg,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      // ظل سفلي بسيط يعطي إحساس 3D
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                      // هاي لايت خفي فوقه
                      BoxShadow(
                        color: Colors.white.withOpacity(isDark ? 0.1 : 0.8),
                        blurRadius: 0,
                        offset: const Offset(0, -1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _NavItem(
                        icon: Icons.home_rounded,
                        label: 'الرئيسية',
                        index: 0,
                        controller: rc,
                      ),
                      _NavItem(
                        icon: Icons.search_rounded,
                        label: 'بحث',
                        index: 1,
                        controller: rc,
                      ),
                      _NavItem(
                        icon: Icons.receipt_long_rounded,
                        label: 'طلباتي',
                        index: 2,
                        controller: rc,
                      ),
                      _NavItem(
                        icon: Icons.person_outline_rounded,
                        label: 'الحساب',
                        index: 3,
                        controller: rc,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// عنصر واحد في الشريط – فيه أنيميشن ناعمة عند التغيير
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.controller,
  });

  final IconData icon;
  final String label;
  final int index;
  final RootController controller;

  static const Color kPrimary = RootView.kPrimary;
  static const Color kAccent = RootView.kAccent;
  static const Color kPill = RootView.kPill;

  @override
  Widget build(BuildContext context) {
    final selected = controller.index.value == index;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 🌓 في الوضع الليلي كل الأيقونات بني 0xFF6F3F17
    const Color darkIconColor = Color(0xFF6F3F17);
    final Color iconColor =
        isDark ? darkIconColor : (selected ? kAccent : Colors.grey[700]!);
    final Color textColor =
        isDark ? darkIconColor : (selected ? kPrimary : Colors.grey[700]!);
    final Color pillColor =
        isDark ? (selected ? Colors.white10 : Colors.transparent) : (selected ? kPill : Colors.transparent);

    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: pillColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Icon(
                  icon,
                  size: 22,
                  color: iconColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
