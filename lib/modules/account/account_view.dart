import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'account_controller.dart';

class AccountView extends GetView<AccountController> {
  const AccountView({super.key});

  static const Color _brown = Color(0xFF6F3F17);
  static const Color _textMute = Color(0xFF7A7A85);
  static const Radius _r = Radius.circular(18);

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AccountController>()) {
      Get.put(AccountController(), permanent: true);
    }

    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        body: RefreshIndicator(
          onRefresh: controller.fetchProfile,
          color: _brown,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                elevation: 0,
                backgroundColor: bgColor,
                centerTitle: true,
                title: Text(
                  'حسابي',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: theme.brightness == Brightness.dark
                        ? Colors.white
                        :  AccountView._brown,
                  ),
                ),
                automaticallyImplyLeading: false,
                iconTheme: IconThemeData(
                  color: theme.brightness == Brightness.dark
                      ? Colors.white
                      :  AccountView._brown,
                ),
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        bgColor,
                        bgColor.withOpacity(0.95),
                      ],
                    ),
                  ),
                ),
              ),

              // Header
              SliverToBoxAdapter(
                child: Obx(() {
                  final u = controller.user.value;
                  final busy = controller.loading.value && u == null;
                  final cardColor = Theme.of(context).cardColor;

                  return GestureDetector(
                    onTap: controller.openProfileView,
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: const BorderRadius.all(_r),
                        boxShadow: [
                          BoxShadow(
                            color:  AccountView._brown.withOpacity(.08),
                            blurRadius: 16,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: _brown.withOpacity(.10),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const Icon(
                                Icons.person_outline,
                                size: 34,
                                color: _brown,
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: busy
                                ? const _ShimmerLines()
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u?.username ?? '— —',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        u?.phone ?? '',
                                        style: TextStyle(
                                          color: _textMute.withOpacity(0.9),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          IconButton(
                            onPressed: controller.openProfileView,
                            icon: Icon(
                              Icons.qr_code_2_rounded,
                              color:  AccountView._brown.withOpacity(.35),
                            ),
                            tooltip: 'عرض البيانات',
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

              // Quick cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickCard(
                          title: 'السلة',
                          icon: Icons.shopping_cart_outlined,
                          onTap: controller.goToCart,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickCard(
                          title: 'المفضلة',
                          icon: Icons.favorite_border_rounded,
                          onTap: controller.goToFavorites,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 18)),

              // الحساب
              const SliverToBoxAdapter(child: _SectionHeader('الحساب')),
              SliverToBoxAdapter(
                child: _ListGroup(
                  children: [
                    _ListTileItem(
                      title: 'عناويني',
                      leading: Icons.location_on_outlined,
                      onTap: controller.goToAddress,
                    ),
                    const Divider(height: 1, thickness: .4),
                    _ListTileItem(
                      title: 'عرض البيانات',
                      leading: Icons.badge_outlined,
                      onTap: controller.openProfileView,
                    ),
                    const Divider(height: 1, thickness: .4),
                    _ListTileItem(
                      title: 'تغيير كلمة المرور',
                      leading: Icons.lock_outline,
                      onTap: () =>
                          _showChangePasswordSheet(context, controller),
                    ),
                  ],
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // الطلبات
              SliverToBoxAdapter(
                child: _ListGroup(
                  children: [
                    _ListTileItem(
                      title: 'الطلبات',
                      leading: Icons.receipt_long_outlined,
                      onTap: controller.goToOrders,
                    ),
                  ],
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // الإعدادات + الوضع الليلي
              const SliverToBoxAdapter(child: _SectionHeader('BRAINWARE')),
              SliverToBoxAdapter(
                child: Obx(() {
                  final dark = controller.isDarkMode.value;
                  return _ListGroup(
                    children: [
                      _ListTileItem(
                        title: 'مطوّرو البرنامج',
                        leading: Icons.developer_mode_outlined,
                        onTap: controller.openDevelopers,
                      ),
                      const Divider(height: 1, thickness: .4),
                      _ListTileItem(
                        title: 'الوضع الليلي',
                        leading: Icons.dark_mode_outlined,
                        trailingText: dark ? 'مفعل' : 'متوقف',
                        onTap: controller.toggleDarkMode,
                      ),
                    ],
                  );
                }),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // زر حذف الحساب نهائياً
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextButton.icon(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => Directionality(
                              textDirection: TextDirection.rtl,
                              child: AlertDialog(
                                title: const Text('حذف الحساب'),
                                content: const Text(
                                  'سيتم حذف حسابك وكل بياناتك المرتبطة به نهائياً، ولا يمكن التراجع عن هذه العملية.\nهل أنت متأكد أنك تريد المتابعة؟',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(ctx).pop(false);
                                    },
                                    child: const Text('إلغاء'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(ctx).pop(true);
                                    },
                                    child: const Text(
                                      'نعم، حذف',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ) ??
                          false;

                      if (confirmed) {
                        await controller.deleteAccount();
                      }
                    },
                    icon: const Icon(
                      Icons.delete_forever_rounded,
                      color: Colors.red,
                    ),
                    label: const Text(
                      'حذف الحساب نهائياً',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 14,
                      ),
                      backgroundColor: Theme.of(context).cardColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 10)),

              // خروج
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextButton.icon(
                    onPressed: controller.logout,
                    icon:
                        const Icon(Icons.logout_rounded, color: Colors.red),
                    label: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 14,
                      ),
                      backgroundColor: Theme.of(context).cardColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 26)),
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------ BottomSheet تغيير كلمة المرور ------------------ */

void _showChangePasswordSheet(
    BuildContext context, AccountController controller) {
  final oldCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      final bottom = MediaQuery.of(ctx).viewInsets.bottom;
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: bottom + 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const Text(
                  'تغيير كلمة المرور',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: oldCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور الحالية',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'أدخل كلمة المرور الحالية';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور الجديدة',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'أدخل كلمة المرور الجديدة';
                    }
                    if (v.length < 6) {
                      return 'كلمة المرور الجديدة يجب أن تكون ٦ أحرف على الأقل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'تأكيد كلمة المرور الجديدة',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'أدخل تأكيد كلمة المرور';
                    }
                    if (v != newCtrl.text) {
                      return 'تأكيد كلمة المرور لا يطابق الكلمة الجديدة';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'بعد تغيير كلمة المرور سيتم تسجيل خروجك من التطبيق، '
                  'وستحتاج لتسجيل الدخول من جديد باستخدام الكلمة الجديدة.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AccountView._textMute,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('إلغاء'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AccountView._brown,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          Navigator.of(ctx).pop();
                          await controller.changePassword(
                            oldPassword: oldCtrl.text.trim(),
                            newPassword: newCtrl.text.trim(),
                            confirmPassword: confirmCtrl.text.trim(),
                          );
                        },
                        child: const Text(
                          'تأكيد التغيير',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/* ------------------ Widgets مساعدة ------------------ */

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(AccountView._r),
      child: Ink(
        height: 86,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.all(AccountView._r),
          boxShadow: [
            BoxShadow(
              color:  AccountView._brown.withOpacity(.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AccountView._brown.withOpacity(.10),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: AccountView._brown),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color:  AccountView._brown),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Text(
        text,
        style: const TextStyle(
          color: AccountView._textMute,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ListGroup extends StatelessWidget {
  const _ListGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.all(AccountView._r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _ListTileItem extends StatelessWidget {
  const _ListTileItem({
    required this.title,
    required this.leading,
    required this.onTap,
    this.trailingText,
  });

  final String title;
  final IconData leading;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: const BorderRadius.all(AccountView._r),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(leading, color:  AccountView._brown),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (trailingText != null) ...[
              const SizedBox(width: 8),
              Text(
                trailingText!,
                style: const TextStyle(color: AccountView._textMute),
              ),
            ],
            const SizedBox(width: 8),
            const Icon(Icons.chevron_left_rounded, color:  AccountView._brown),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLines extends StatelessWidget {
  const _ShimmerLines();

  @override
  Widget build(BuildContext context) {
    Widget box(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: const Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(8),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [box(140, 16), const SizedBox(height: 8), box(110, 12)],
    );
  }
}
