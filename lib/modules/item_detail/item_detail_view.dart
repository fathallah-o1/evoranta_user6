import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:iforenta_app_2/modules/favorites/favorites_controller.dart';
import '../../data/models/item.dart';
import 'item_detail_controller.dart';
import '../../core/session.dart'; // لاستعمال Session للتحقق من الديمو/تسجيل الدخول

/// 🧩 دالة مساعدة لتحديد هل يجب إخفاء زر المفضلة أم لا
Future<bool> _shouldHideFavorite() async {
  // لو حساب تجريبي صريح
  if (await Session.isDemo()) return true;

  // لو الـ userId = 0 أو مافيش مستخدم → نعاملها كحالة تجريبية/ضيف
  final uid = await Session.userId();
  if (uid == null || uid == 0) return true;

  return false;
}

class ItemDetailView extends StatelessWidget {
  ItemDetailView({super.key});

  // 🎨 نفس ألوان طلباتي / Root
  static const brown = Color(0xFF6F3F17); // البني الثقيل
  static const pageBg = Color(0xFFF7F4EF); // خلفية كريمية ناعمة

  // حالة محلية بسيطة لتعطيل الزر أثناء الإرسال
  final RxBool _adding = false.obs;

  // نص التقييم (تعليق اختياري)
  final TextEditingController _ratingNote = TextEditingController();

  // 🆕 نص التعليق الخاص بقسم التعليقات
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ItemDetailController());

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color bgColor =
        isDark ? theme.scaffoldBackgroundColor : pageBg;
    final Color bottomBarColor =
        isDark ? theme.cardColor : Colors.white;
    final Color bottomShadowColor =
        Colors.black.withOpacity(isDark ? 0.5 : 0.12);
    final Color totalTextColor =
        isDark ? Colors.white : Colors.black87;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        body: CustomScrollView(
          slivers: [
            _HeaderImage(item: c.item, onBack: Get.back),

            // العنوان/السعر + شارة المتبقي/غير متاح
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _TitlePrice(it: c.item),
              ),
            ),

            // ===== قسم التقييم =====
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: _RatingSection(
                  c: c,
                  noteCtrl: _ratingNote,
                ),
              ),
            ),

            // --- إضافة مكوّنات ---
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: Text(
                  'إضافة مكوّنات',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Obx(() {
                final list = c.additions;
                if (list.isEmpty) {
                  return const _EmptyLine('لا توجد إضافات لهذا الصنف');
                }
                return Column(
                  children: List.generate(list.length, (i) {
                    final a = list[i];
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? theme.cardColor.withOpacity(0.25)
                            : const Color(0xFFF7F2EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isDark
                                  ? Colors.white70
                                  : Colors.brown)
                              .withOpacity(0.06),
                        ),
                      ),
                      child: CheckboxListTile(
                        value: a.selected,
                        onChanged: (_) => c.toggleAddition(i),
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        title: Text(
                          a.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                        secondary: a.price > 0
                            ? Text(
                                '${a.price.toStringAsFixed(0)} د.ل',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black54,
                                  fontSize: 13,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    );
                  }),
                );
              }),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Divider(height: 24),
              ),
            ),

            // --- حذف مكوّنات ---
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Text(
                  'حذف مكوّنات',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Obx(() {
                final list = c.removals;
                if (list.isEmpty) {
                  return const _EmptyLine('لا توجد مكوّنات للحذف');
                }
                return Column(
                  children: List.generate(list.length, (i) {
                    final r = list[i];
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? theme.cardColor.withOpacity(0.25)
                            : const Color(0xFFF1E9E0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isDark
                                  ? Colors.white70
                                  : Colors.brown)
                              .withOpacity(0.05),
                        ),
                      ),
                      child: CheckboxListTile(
                        value: r.selected,
                        onChanged: (_) => c.toggleRemoval(i),
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        title: Text(
                          r.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              }),
            ),

            // 🆕 ===== قسم التعليقات (اسم + تعليق لكل زبون) في آخر الصفحة =====
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: _CommentsSection(
                  c: c,
                  commentCtrl: _commentCtrl,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),

        // --- الشريط السفلي: عداد + الإجمالي + زر السلة ---
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: BoxDecoration(
              color: bottomBarColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              boxShadow: [
                BoxShadow(
                  color: bottomShadowColor,
                  blurRadius: 14,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Obx(() {
              // منطق التعطيل بناءً على التفعيل/الكمية المتبقية
              final item = c.item;
              final remaining = item.remaining; // قد تكون null
              final qty = c.qty.value;
              final outOfStock = item.outOfStock; // غير مفعّل أو نفدت الكمية
              final exceed = (remaining != null && qty > remaining);
              final disabled = _adding.value || outOfStock || exceed;

              return Row(
                children: [
                  _QtyStepper(
                    onMinus: c.decQty,
                    onPlus: () {
                      if (remaining == null || c.qty.value < remaining) {
                        c.incQty();
                      }
                    },
                    value: c.qty,
                    max: remaining,
                  ),
                  const Spacer(),
                  Text(
                    '${c.total.toStringAsFixed(0)} د.ل',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: totalTextColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: disabled ? Colors.grey : brown,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    onPressed:
                        disabled ? null : () => _onAddToCart(context, c),
                    icon: _adding.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      _adding.value
                          ? 'جاري الإضافة...'
                          : outOfStock
                              ? 'غير متاح'
                              : exceed
                                  ? 'الكميّة غير متاحة'
                                  : 'إضافة إلى السلة',
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Future<void> _onAddToCart(
    BuildContext context,
    ItemDetailController c,
  ) async {
    final item = c.item;
    final remaining = item.remaining;
    final qty = c.qty.value;

    if (item.outOfStock) {
      Get.snackbar(
        'تنبيه',
        'هذا الصنف غير متاح حاليًا (نفدت الكمية أو غير مفعّل).',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (remaining != null && qty > remaining) {
      Get.snackbar(
        'تنبيه',
        'المتبقي اليوم $remaining فقط.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _adding.value = true;
    try {
      // أولاً نخلي الكنترولر ينفّذ المنطق (مع التحقق من الحساب التجريبي/تسجيل الدخول)
      await c.addToCart();

      // 🧱 لو الحساب تجريبي أو مش مسجل → منخلوش شيت النجاح يطلع
      final isDemo = await Session.isDemo();
      final userId = await Session.userId();

      if (!context.mounted) return;
      if (isDemo || userId == null || userId == 0) {
        // الكونترولر أصلاً عرض رسالة مناسبة، فنكتفي بهذا
        return;
      }

      // ✅ مستخدم حقيقي → نظهر شيت النجاح كالمعتاد
      await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) =>
            _AddedSheet(onGoCart: () => Get.toNamed('/cart')),
      );
    } finally {
      _adding.value = false;
    }
  }
}

/* ============ Widgets مساعدة ============ */

class _HeaderImage extends StatelessWidget {
  const _HeaderImage({required this.item, required this.onBack});

  final ItemModel item;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final outOfStock = item.outOfStock;

    return SliverToBoxAdapter(
      child: FutureBuilder<bool>(
        future: _shouldHideFavorite(), // 👈 نحدد هل نخفي زر المفضلة
        builder: (context, snapshot) {
          // لو لسه يحمل → نعتبره مخفي (true) عشان ما يطلعش الزر فجأة
          final bool hideFav =
              snapshot.connectionState != ConnectionState.done
                  ? true
                  : (snapshot.data ?? true);

          return Stack(
            children: [
              // صورة المنتج
              SizedBox(
                height: 250,
                width: double.infinity,
                child: item.imageUrl.isNotEmpty
                    ? Image.network(item.imageUrl, fit: BoxFit.cover)
                    : Container(
                        color: isDark
                            ? theme.cardColor
                            : const Color(0xFFF0ECE7),
                      ),
              ),

              // تدرّج خفيف أسفل الصورة يعطي عمق
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // زر الرجوع
              Positioned(
                top: 40,
                right: 12,
                child: CircleAvatar(
                  backgroundColor:
                      isDark ? theme.cardColor : Colors.white,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: ItemDetailView.brown,
                    ),
                    onPressed: onBack,
                  ),
                ),
              ),

              // زر المفضلة (مخفي بالكامل في الحساب التجريبي / userId = 0 / ضيف)
              if (!hideFav)
                Positioned(
                  top: 40,
                  left: 12,
                  child: Obx(() {
                    final fav = Get.find<FavoritesController>();
                    final isFav = fav.favIds.contains(item.id);
                    return CircleAvatar(
                      backgroundColor:
                          isDark ? theme.cardColor : Colors.white,
                      child: IconButton(
                        icon: Icon(
                          isFav
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: isFav ? Colors.red : ItemDetailView.brown,
                        ),
                        onPressed: () => fav.toggle(item.id),
                      ),
                    );
                  }),
                ),

              // شارة نفاد الكمية/غير متاح
              if (outOfStock)
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'نفدت الكمية',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TitlePrice extends StatelessWidget {
  const _TitlePrice({required this.it});
  final ItemModel it;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final r = (it.rating).toDouble();
    final q = it.dailyQuota;
    // ignore: unused_local_variable
    final rem = it.remaining;
    final out = it.outOfStock;

    final Color nameColor =
        isDark ? Colors.white : Colors.black87;
    final Color subtitleColor =
        isDark ? Colors.white70 : Colors.black54;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${it.price.toStringAsFixed(0)} د.ل',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: ItemDetailView.brown,
              ),
            ),
            const Spacer(),
            Expanded(
              child: Text(
                it.name,
                textAlign: TextAlign.left,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: nameColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
            const SizedBox(width: 4),
            Text(
              r > 0 ? r.toStringAsFixed(1) : 'الأعلى تقييماً',
              style: TextStyle(color: subtitleColor),
            ),
            const Spacer(),
            if (q != null && !out) const SizedBox.shrink(),
            if (out)
              const Text(
                ' • غير متاح',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        if (it.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            it.description,
            style: TextStyle(color: subtitleColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.onMinus,
    required this.onPlus,
    required this.value,
    this.max,
  });

  final VoidCallback onMinus, onPlus;
  final RxInt value;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final canPlus = max == null || value.value < max!;
    final canMinus = value.value > 1;

    final Color bgColor = isDark
        ? theme.cardColor.withOpacity(0.4)
        : const Color(0xFFF0ECE7);
    final Color numberColor =
        isDark ? Colors.white : Colors.black87;

    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          _circleBtn(Icons.remove, canMinus ? onMinus : null, context),
          const SizedBox(width: 10),
          Obx(
            () => Text(
              '${value.value}',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: numberColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _circleBtn(Icons.add, canPlus ? onPlus : null, context),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback? onTap, BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final disabled = onTap == null;
    final Color bgColor = disabled
        ? (isDark ? Colors.white10 : const Color(0xFFE6E2DD))
        : (isDark ? theme.cardColor : Colors.white);
    final Color iconColor = disabled
        ? (isDark ? Colors.white38 : Colors.black38)
        : ItemDetailView.brown;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bgColor,
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 18,
          color: iconColor,
        ),
      ),
    );
  }
}

/* ===== أسفل-شاشة تأكيد الإضافة مع زر الذهاب للسلة ===== */

class _AddedSheet extends StatelessWidget {
  const _AddedSheet({required this.onGoCart});
  final VoidCallback onGoCart;

  static const brown = Color(0xFF6F3F17);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color cardColor =
        isDark ? theme.cardColor : Colors.white;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 36),
          const SizedBox(height: 8),
          Text(
            'تمت إضافة الصنف إلى السلة',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: (isDark
                              ? Colors.white70
                              : const Color(0xFFB08A6B)),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'متابعة التسوّق',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    onGoCart();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'اذهب للسلة',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/* ===== قسم التقييم (نجوم + تعليق + إرسال) ===== */

class _RatingSection extends StatelessWidget {
  const _RatingSection({required this.c, required this.noteCtrl});
  final ItemDetailController c;
  final TextEditingController noteCtrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color textColor =
        isDark ? Colors.white : Colors.black87;

    return Obx(() {
      final avg = c.avgRating.value;
      final busy = c.ratingBusy.value;
      final selected = c.selectedStars.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // المتوسط الحالي + نجوم المتوسّط
          Row(
            children: [
              if (avg > 0) ...[
                _AvgStars(avg: avg),
                const SizedBox(width: 8),
                Text(
                  'متوسط التقييم: ${avg.toStringAsFixed(1)} / 5',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ] else ...[
                const Icon(Icons.star_rounded,
                    color: Colors.amber, size: 20),
                const SizedBox(width: 6),
                Text(
                  'لم يتم تقييمه بعد',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // اختيار النجوم (تقييمك أنت)
          Row(
            children: List.generate(5, (i) {
              final idx = i + 1;
              final filled = idx <= selected;
              return InkWell(
                onTap: busy ? null : () => c.selectedStars.value = idx,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Icon(
                    filled
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 28,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),

          const SizedBox(height: 8),

          // زر إرسال
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: busy
                  ? null
                  : () => c.submitRating(noteCtrl.text.trim()),
              icon: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                    ),
              label: Text(
                busy ? 'إرسال...' : 'إرسال التقييم',
                style: const TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    busy ? Colors.grey : const Color(0xFF6F3F17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
            ),
          ),

          // رسالة حالة (نجاح/فشل) إن وجدت
          if (c.ratingMsg.value.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              c.ratingMsg.value,
              style: TextStyle(
                color: c.ratingMsg.value.contains('خطأ') ||
                        c.ratingMsg.value.contains('تعذّر')
                    ? Colors.red
                    : Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 6),
          const Divider(height: 28),
        ],
      );
    });
  }
}

/// ⭐ عرض نجوم "متوسط التقييم" بناءً على القيمة الحقيقية avg
class _AvgStars extends StatelessWidget {
  const _AvgStars({required this.avg});
  final double avg;

  @override
  Widget build(BuildContext context) {
    final full = avg.floor();
    final hasHalf = (avg - full) >= 0.5;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final idx = i + 1;
        IconData icon;
        if (idx <= full) {
          icon = Icons.star_rounded;
        } else if (idx == full + 1 && hasHalf) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_border_rounded;
        }
        return Icon(
          icon,
          size: 20,
          color: Colors.amber,
        );
      }),
    );
  }
}

/* ===== 🆕 قسم التعليقات (اسم + تعليق يبقى للجميع) ===== */

class _CommentsSection extends StatelessWidget {
  const _CommentsSection({
    required this.c,
    required this.commentCtrl,
  });

  final ItemDetailController c;
  final TextEditingController commentCtrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color titleColor =
        isDark ? Colors.white : Colors.black87;
    final Color countColor =
        isDark ? Colors.white70 : Colors.black54;
    final Color boxBg =
        isDark ? theme.cardColor.withOpacity(0.5) : const Color(0xFFF0ECE7);
    final Color borderColor =
        isDark ? Colors.white30 : const Color(0xFFE0D6CC);
    final Color hintColor =
        isDark ? Colors.white54 : Colors.black54;

    return Obx(() {
      final loading = c.loadingComments.value;
      final busy = c.commentBusy.value;
      final list = c.comments;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'التعليقات',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: titleColor,
                ),
              ),
              const SizedBox(width: 6),
              if (list.isNotEmpty)
                Text(
                  '(${list.length})',
                  style: TextStyle(
                    color: countColor,
                    fontSize: 13,
                  ),
                ),
              const Spacer(),
              IconButton(
                onPressed: loading ? null : c.fetchComments,
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.refresh_rounded,
                        size: 20,
                        color: ItemDetailView.brown,
                      ),
                tooltip: 'تحديث التعليقات',
              ),
            ],
          ),
          const SizedBox(height: 6),

          // صندوق كتابة تعليق
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: boxBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentCtrl,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.newline,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: 'اكتب تعليقك عن هذا الصنف...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: hintColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final text = commentCtrl.text;
                          if (text.trim().isEmpty) {
                            return;
                          }
                          await c.submitComment(text);
                          // لو نجح (ما فيش خطأ) فهيتم التحديث من الكنترولر
                          commentCtrl.clear();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        busy ? Colors.grey : ItemDetailView.brown,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          if (loading && list.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator(),
              ),
            )
          else if (list.isEmpty)
            const _EmptyLine(
                'لا توجد تعليقات بعد، كن أول من يشارك رأيه 👍')
          else
            Column(
              children: list.map((cm) => _CommentCard(cm)).toList(),
            ),

          const SizedBox(height: 12),
          const Divider(height: 28),
        ],
      );
    });
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard(this.c);
  final ItemComment c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    String subtitle = '';
    if (c.createdAt != null) {
      final d = c.createdAt!;
      subtitle =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    // نجيب الكنترولر لنعرف الـ userId الحالي
    final ctrl = Get.find<ItemDetailController>();
    final currentUserId = ctrl.currentUserId;
    final bool canModify =
        currentUserId != null && currentUserId == c.userId;

    final Color cardColor =
        isDark ? theme.cardColor : Colors.white;
    final Color nameColor =
        isDark ? Colors.white : Colors.black87;
    final Color dateColor =
        isDark ? Colors.white60 : Colors.black45;
    final Color commentColor =
        isDark ? Colors.white70 : Colors.black87;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF6F3F17),
            child: Text(
              c.userName.isNotEmpty
                  ? c.userName.characters.first.toUpperCase()
                  : 'ز',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: nameColor,
                        ),
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Padding(
                        padding:
                            const EdgeInsets.only(left: 4.0),
                        child: Text(
                          subtitle,
                          style: TextStyle(
                            color: dateColor,
                            fontSize: 11,
                          ),
                        ),
                      ),

                    // أزرار تعديل/حذف تظهر فقط لصاحب التعليق
                    if (canModify) ...[
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          size: 18,
                          color: Color(0xFF6F3F17),
                        ),
                        onPressed: () {
                          final txtController =
                              TextEditingController(
                                  text: c.comment);
                          Get.dialog(
                            AlertDialog(
                              title:
                                  const Text('تعديل التعليق'),
                              content: TextField(
                                controller: txtController,
                                maxLines: 3,
                                decoration:
                                    const InputDecoration(
                                  hintText:
                                      'اكتب النص المعدّل هنا...',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(),
                                  child: const Text('إلغاء'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    final newText =
                                        txtController.text
                                            .trim();
                                    if (newText.isEmpty) {
                                      return;
                                    }
                                    Get.back();
                                    final ctrl2 = Get.find<
                                        ItemDetailController>();
                                    ctrl2.editComment(
                                        c.id, newText);
                                  },
                                  child: const Text('حفظ'),
                                ),
                              ],
                            ),
                          );
                        },
                        tooltip: 'تعديل التعليق',
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 18,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          Get.defaultDialog(
                            title: 'حذف التعليق',
                            middleText:
                                'هل تريد حذف هذا التعليق؟',
                            textCancel: 'لا',
                            textConfirm: 'نعم',
                            confirmTextColor: Colors.white,
                            onConfirm: () {
                              Get.back();
                              final ctrl2 = Get.find<
                                  ItemDetailController>();
                              ctrl2.deleteComment(c.id);
                            },
                          );
                        },
                        tooltip: 'حذف التعليق',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  c.comment,
                  style: TextStyle(
                    color: commentColor,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}