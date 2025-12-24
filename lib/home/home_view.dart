import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'home_controller.dart';
import '../data/models/item.dart';
import '../data/models/offer.dart';
import '../data/models/category.dart';
import '../app_routes.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

// 🎨 ألوان تصميم واجهة EVORANTA (موحّدة مع السلة/التشيك آوت)
class _HomeViewState extends State<HomeView> {
  late final HomeController c;

  // نفس الروح: بني + خلفية كريمية

  static const Color kSoftBg = Color(0xFFF7F4EF);
  static const Color kPrimary = Color(0xFF6F3F17);

  static const Color kTextMain = Color(0xFF22252F);
  static const Color kTextSub = Color(0xFF9CA3AF);
  static const Color kBorder = Color(0xFFE5E7F0);

  @override
  void initState() {
    super.initState();
    c = Get.put(HomeController(), permanent: true);
  }

  bool _isSoldOut(ItemModel it) {
    final q = it.dailyQuota;
    final used = it.quotaUsed;
    if (q == null) return false;
    final rem = q - used;
    return rem <= 0;
  }

  int? _remaining(ItemModel it) {
    final q = it.dailyQuota;
    if (q == null) return null;
    final rem = q - it.quotaUsed;
    return rem < 0 ? 0 : rem;
  }

  void _openItemDetail(ItemModel item) {
    if (!item.isActive) {
      Get.snackbar(
        'غير متوفر',
        'هذا الصنف غير متوفر حالياً',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    if (_isSoldOut(item)) {
      Get.snackbar(
        'نفدت الكمية',
        'تم استهلاك الحدّ اليومي لهذا الصنف',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }
    Get.toNamed(
      AppRoutes.itemDetail,
      arguments: item.toJson(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // ✅ خلفية الـ Scaffold من الثيم (يدعم الوضع الليلي)
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: c.refreshAll,
            color: kPrimary,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _Header(c: c)),

                // ======= شريط حالة الاتصال/الأخطاء =======
                SliverToBoxAdapter(
                  child: Obx(() {
                    if (!c.netError.value) {
                      return const SizedBox(height: 0);
                    }
                    final cardColor = theme.cardColor;
                    return Container(
                      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor.withOpacity(.95),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFFE2B5),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFFB46B00),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              c.netMsg.value,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF8A5200),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => c.retry(),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                // ==========================================

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // ===== العروض =====
                _titleRow('عروض', onTap: c.fetchOffers),
                SliverToBoxAdapter(child: _Offers(c: c)),

                // ===== الأقسام =====
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: const [
                        Text(
                          'الأقسام',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Spacer(),
                        _ShowAllCategoriesButton(),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _Categories(c: c)),

                // ===== الأكثر طلباً =====
                _titleRow('الأكثر طلباً', onTap: c.fetchMostOrdered),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 240,
                    child: Obx(() {
                      if (c.loadingMost.value && c.mostOrdered.isEmpty) {
                        return const _MostOrderedSkeleton();
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: c.mostOrdered.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final item = c.mostOrdered[i];
                          final soldOut = _isSoldOut(item);
                          final remain = _remaining(item);

                          return PressableScale(
                            onTap: () => _openItemDetail(item),
                            child: _FoodCard(
                              item: item,
                              isSoldOut: soldOut,
                              remaining: remain,
                              // 🔹 إضافة للسلة مباشرة من كرت "الأكثر طلباً"
                              onAddToCart: (!soldOut && item.isActive)
                                  ? () => c.addItemToCart(item)
                                  : null,
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ),

                // ===== الأعلى تقييماً =====
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: const [
                        Text(
                          'الأعلى تقييماً',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Obx(
                  () => SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final item = c.topRated[i];
                        final soldOut = _isSoldOut(item);
                        final remain = _remaining(item);

                        return PressableScale(
                          onTap: () => _openItemDetail(item),
                          child: _TopRatedTile(
                            item: item,
                            isSoldOut: soldOut,
                            remaining: remain,
                            onAddToCart: (!soldOut && item.isActive)
                                ? () => c.addItemToCart(item)
                                : null,
                          ),
                        );
                      },
                      childCount: c.topRated.length,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ====================== زر "عرض الكل" للأقسام ====================== */

class _ShowAllCategoriesButton extends StatelessWidget {
  const _ShowAllCategoriesButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subColor = theme.brightness == Brightness.dark
        ? Colors.grey.shade400
        : Colors.grey;

    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.categories),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Text('عرض الكل', style: TextStyle(color: subColor)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_left_rounded, color: subColor),
        ],
      ),
    );
  }
}

/* ====================== الهيدر ====================== */

class _Header extends StatelessWidget {
  const _Header({required this.c});

  final HomeController c;

  /// 🔹 بوكس جميل يسأل المستخدم: هل أنت في نفس المكان؟ (عند الضغط على العنوان)
  void _handleLocationTap(BuildContext context) {
    final name = c.location.value.trim();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textMain =
        isDark ? Colors.white : _HomeViewState.kTextMain;
    final softBg = isDark
        ? theme.cardColor.withOpacity(.4)
        : _HomeViewState.kSoftBg;
    final borderColor = isDark ? Colors.white24 : _HomeViewState.kBorder;

    // لو ما فيش عنوان محفوظ → افتح شاشة العناوين مباشرة
    if (name.isEmpty) {
      c.openAddresses();
      return;
    }

    Get.bottomSheet(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: _HomeViewState.kPrimary,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'تأكيد موقع التوصيل',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textMain,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'هل أنت في نفس المكان الحالي الموجود في العنوان؟',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    color: textMain,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.place_rounded,
                      size: 20,
                      color: _HomeViewState.kPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: textMain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _HomeViewState.kPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        Get.back();
                        await c.confirmCurrentAddressForCart();
                      },
                      child: const Text(
                        'نعم، استمر هنا',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: _HomeViewState.kPrimary,
                          width: 1.1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Get.back();
                        c.openAddresses();
                      },
                      child: const Text(
                        'تغيير العنوان',
                        style: TextStyle(
                          color: _HomeViewState.kPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final softBg = isDark
        ? theme.cardColor.withOpacity(.4)
        : _HomeViewState.kSoftBg;
    final textMain =
        isDark ? Colors.white : _HomeViewState.kTextMain;
    final textSub =
        isDark ? Colors.grey.shade400 : _HomeViewState.kTextSub;
    final cardColor = theme.cardColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          // العنوان والموقع (يمين)
          Expanded(
            child: InkWell(
              onTap: () => _handleLocationTap(context),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Obx(() {
                  final isLoading = c.loadingAddress.value;
                  final name = c.location.value.trim();

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: _HomeViewState.kPrimary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'توصيل إلى',
                              style: TextStyle(
                                fontSize: 11,
                                color: textSub,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                if (isLoading)
                                  const SizedBox(
                                    height: 14,
                                    width: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                if (isLoading)
                                  const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    name.isNotEmpty
                                        ? name
                                        : 'اختر عنوانًا',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: name.isNotEmpty
                                          ? textMain
                                          : textSub,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: textSub,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _iconBtn(
            context,
            Icons.favorite_border_rounded,
            () => Get.toNamed('/favorites'),
          ),
          const SizedBox(width: 8),
          // 🔹 أيقونة السلة مع رقم الأصناف (badge)
          Obx(
            () {
              final count = c.cartCount;
              return _iconBtn(
                context,
                Icons.shopping_bag_outlined,
                () => Get.toNamed('/cart'),
                badge: count > 0 ? count : null,
              );
            },
          ),
        ],
      ),
    );
  }

  static Widget _iconBtn(
    BuildContext context,
    IconData icon,
    VoidCallback onTap, {
    int? badge,
  }) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final isDark = theme.brightness == Brightness.dark;
    final iconColor =
        isDark ? Colors.white : _HomeViewState.kTextMain;

    return PressableScale(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 22,
              color: iconColor,
            ),
          ),
          if (badge != null && badge > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: _HomeViewState.kPrimary,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  badge > 99 ? '99+' : '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/* ====================== عنوان قسم عام ====================== */

SliverToBoxAdapter _titleRow(String title, {VoidCallback? onTap}) =>
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );

/* ====================== العروض ====================== */

class _Offers extends StatelessWidget {
  const _Offers({required this.c});

  final HomeController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.loadingOffers.value && c.offers.isEmpty) {
        return const SizedBox(
          height: 160,
          child: _OffersSkeleton(),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: CarouselSlider.builder(
          itemCount: c.offers.length,
          itemBuilder: (context, i, _) => PressableScale(
            onTap: () {
              // مستقبلًا ممكن صفحة خاصة للعرض
            },
            child: _OfferCard(offer: c.offers[i]),
          ),
          options: CarouselOptions(
            height: 160,
            autoPlay: true,
            viewportFraction: 0.92,
            enlargeCenterPage: true,
          ),
        ),
      );
    });
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer});

  final OfferModel offer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholderColor =
        theme.cardColor.withOpacity(0.8);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              offer.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: placeholderColor),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0x00000000),
                    Colors.black.withOpacity(0.35),
                  ],
                ),
              ),
            ),
          ),
          if (offer.discountLabel.isNotEmpty)
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _HomeViewState.kPrimary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  offer.discountLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (offer.subtitle.isNotEmpty)
                  const SizedBox(height: 4),
                if (offer.subtitle.isNotEmpty)
                  const Text(
                    '',
                  ),
                if (offer.subtitle.isNotEmpty)
                  Text(
                    offer.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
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

/* ====================== الأقسام ====================== */

class _Categories extends StatelessWidget {
  const _Categories({required this.c});

  final HomeController c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;

    return SizedBox(
      height: 120,
      child: Obx(() {
        if (c.loadingCats.value && c.categories.isEmpty) {
          return const _CategoriesSkeleton();
        }
        return ListView.separated(
          primary: false,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          itemCount: c.categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final CategoryModel cat = c.categories[i];
            return PressableScale(
              onTap: () => Get.toNamed(
                AppRoutes.items,
                arguments: {
                  'categoryId': cat.id,
                  'categoryName': cat.name,
                },
              ),
              child: Column(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: cardColor,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x11000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3.0),
                      child: ClipOval(
                        child: Image.network(
                          cat.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 78,
                    child: Text(
                      cat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}

/* ====================== بطاقة صنف (الأكثر طلباً) ====================== */

class _FoodCard extends StatelessWidget {
  const _FoodCard({
    required this.item,
    required this.isSoldOut,
    required this.remaining,
    this.onAddToCart,
  });

  final ItemModel item;
  final bool isSoldOut;
  final int? remaining;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final isDark = theme.brightness == Brightness.dark;
    final textMain =
        isDark ? Colors.white : _HomeViewState.kTextMain;
    final textSub =
        isDark ? Colors.grey.shade400 : _HomeViewState.kTextSub;
    final borderColor =
        isDark ? Colors.white10 : _HomeViewState.kBorder;

    final unavailable = !item.isActive || isSoldOut;
    final statusText =
        !item.isActive ? 'غير متوفر' : (isSoldOut ? 'نفدت الكمية' : null);

    return Opacity(
      opacity: unavailable ? 0.55 : 1.0,
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 120,
                  width: 220,
                  child: Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: theme.canvasColor,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: textMain,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    item.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textSub,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: _HomeViewState.kPrimary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          unavailable ? (statusText ?? '') : 'الأكثر طلباً',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: unavailable ? Colors.red : textMain,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'د.ل ${item.price.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: textMain,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (statusText != null)
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(.9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'غير متاح',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

            // 🔹 زر الإضافة للسلة
            if (onAddToCart != null && !unavailable)
              Positioned(
                left: 14,
                top: 128,
                child: Material(
                  color: _HomeViewState.kPrimary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onAddToCart,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/* ====================== الأعلى تقييماً (تايل) ====================== */

class _TopRatedTile extends StatelessWidget {
  const _TopRatedTile({
    required this.item,
    required this.isSoldOut,
    required this.remaining,
    this.onAddToCart,
  });

  final ItemModel item;
  final bool isSoldOut;
  final int? remaining;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    const double imgSize = 120;
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final isDark = theme.brightness == Brightness.dark;
    final textMain =
        isDark ? Colors.white : _HomeViewState.kTextMain;
    final textSub =
        isDark ? Colors.grey.shade400 : _HomeViewState.kTextSub;
    final borderColor =
        isDark ? Colors.white10 : _HomeViewState.kBorder;

    final hasDiscount = (item.discount ?? '').trim().isNotEmpty;
    final unavailable = !item.isActive || isSoldOut;
    final statusText =
        !item.isActive ? 'غير متوفر' : (isSoldOut ? 'نفدت الكمية' : null);

    final double r = (item.rating).toDouble();
    final String ratingLabel =
        r > 0 ? '${r.toStringAsFixed(1)} / 5' : '0.0 / 5';

    return Opacity(
      opacity: unavailable ? 0.55 : 1.0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: imgSize),
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: imgSize,
                      height: imgSize,
                      child: Image.network(
                        item.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: theme.canvasColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: textMain,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textSub,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 18,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    statusText ?? ratingLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: statusText != null
                                          ? Colors.red
                                          : textMain,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'د.ل ${item.price.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: textMain,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Material(
                                  color: unavailable
                                      ? Colors.grey
                                      : _HomeViewState.kPrimary,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    onTap: unavailable
                                        ? null
                                        : (onAddToCart ??
                                            () => Get.toNamed(
                                                  AppRoutes.itemDetail,
                                                  arguments: item.toJson(),
                                                )),
                                    borderRadius: BorderRadius.circular(8),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 7,
                                      ),
                                      child: Text(
                                        'أضف للسلة',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasDiscount)
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _HomeViewState.kPrimary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        item.discount!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                if (statusText != null)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(.9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ====================== Skeletons ====================== */

class _OffersSkeleton extends StatelessWidget {
  const _OffersSkeleton();

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => Container(
          width: MediaQuery.of(context).size.width * 0.85,
          decoration: BoxDecoration(
            color: cardColor.withOpacity(.7),
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
    );
  }
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final accent = cardColor.withOpacity(.7);

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      scrollDirection: Axis.horizontal,
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, __) => Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 60,
            height: 10,
            decoration: BoxDecoration(
              color: accent.withOpacity(.6),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}

class _MostOrderedSkeleton extends StatelessWidget {
  const _MostOrderedSkeleton();

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final accent = cardColor.withOpacity(.7);

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, __) => Container(
        width: 220,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                height: 12,
                width: 120,
                decoration: BoxDecoration(
                  color: accent.withOpacity(.8),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                height: 10,
                width: 160,
                decoration: BoxDecoration(
                  color: accent.withOpacity(.6),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Container(
                    height: 10,
                    width: 60,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(.8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    height: 12,
                    width: 40,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(.8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ====================== ويدجت أنيميشن ضغط عام ====================== */

class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (!mounted) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) {
        _setPressed(false);
        widget.onTap();
      },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
