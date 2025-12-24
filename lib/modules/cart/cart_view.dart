import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iforenta_app_2/modules/cart/cart_controller.dart';
import 'package:iforenta_app_2/modules/checkout/checkout_view.dart';

// فتح شاشة العناوين بنمط الاختيار
import 'package:iforenta_app_2/app_routes.dart';
import 'package:iforenta_app_2/data/models/address.dart';

const _brown = Color(0xFF6F3F17);
const _light = Color(0xFFF7F4EF); // نستعمله كـ fallback في الوضع الفاتح
const _border = Color(0xFFE8E5E0);

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    // التحميل يتم داخل CartController.onInit
    final c = Get.find<CartController>();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor:
              theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_rounded,
              color: _brown,
            ),
            onPressed: Get.back,
          ),
          title: const Text(
            'السلة',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _brown,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: const [
            SizedBox(width: 8),
            Icon(
              Icons.shopping_bag_outlined,
              color: _brown,
              size: 22,
            ),
            SizedBox(width: 8),
          ],
        ),
        body: Obx(() {
          if (c.isBusy.value) {
            return const Center(
              child: CircularProgressIndicator(color: _brown),
            );
          }

          if (c.cart.isEmpty) {
            return const _EmptyCartView();
          }

          return Column(
            children: [
              // === كرت اختيار العنوان من عناويني (pickMode) ===
              Obx(() {
                final theme = Theme.of(context);
                final isDark = theme.brightness == Brightness.dark;
                final cardColor = theme.cardColor;
                final borderColor =
                    theme.dividerColor.withOpacity(isDark ? 0.4 : 0.7);
                final subtitleColor =
                    (theme.textTheme.bodySmall?.color ?? Colors.black54)
                        .withOpacity(isDark ? 0.7 : 0.6);

                // 🔥 نعرض العنوان الافتراضي من الكنترولر
                final String defaultLabel =
                    c.selectedAddressName.value.trim();
                final bool hasSelected =
                    defaultLabel.isNotEmpty || c.selectedAddress.value != null;

                final String label = defaultLabel.isNotEmpty
                    ? defaultLabel
                    : (c.selectedAddress.value?.label ?? 'اختر العنوان');

                final String subtitle = hasSelected
                    ? 'هذا هو عنوان التوصيل الحالي، يمكنك تغييره بالضغط هنا'
                    : 'يمكنك اختيار عنوان محفوظ مسبقًا لسهولة التوصيل';

                return Container(
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withOpacity(.35)
                            : Colors.black.withOpacity(.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: _brown,
                    ),
                    title: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: subtitleColor,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_left, color: _brown),
                    onTap: () async {
                      final result = await Get.toNamed(
                        AppRoutes.addresses,
                        arguments: {'pickMode': true},
                      );
                      if (result != null && result is Address) {
                        c.setSelectedAddress(result);
                      }
                    },
                  ),
                );
              }),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  itemCount: c.cart.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final e = c.cart[i];

                    final String name = (e['name'] ?? '').toString();

                    // المعرّف الفعلي لسطر السلة
                    final int cartItemId = (e['cart_item_id'] ??
                                e['cart_id'] ??
                                e['id'] ??
                                0) is num
                        ? ((e['cart_item_id'] ??
                                    e['cart_id'] ??
                                    e['id'] ??
                                    0) as num)
                            .toInt()
                        : int.tryParse(
                                '${e['cart_item_id'] ?? e['cart_id'] ?? e['id'] ?? 0}') ??
                            0;

                    // سعر القطعة الأساسي
                    final double basePrice = (e['price'] is num)
                        ? (e['price'] as num).toDouble()
                        : double.tryParse('${e['price'] ?? 0}') ?? 0.0;

                    // unit_total لو متوفّر من الـ API
                    final double unitTotal = (e['unit_total'] is num)
                        ? (e['unit_total'] as num).toDouble()
                        : double.tryParse('${e['unit_total'] ?? ''}') ??
                            basePrice;

                    final int qty = (e['quantity'] as num).toInt();
                    final String img = (e['image_url'] ?? '').toString();

                    // السطر المختصر الجاهز من الـ API
                    final String shortDesc =
                        (e['short_desc'] ?? '').toString().trim();

                    // الإضافات
                    final List<Map<String, dynamic>> addons =
                        (e['addons'] is List)
                            ? (e['addons'] as List)
                                .cast<Map<String, dynamic>>()
                            : const [];

                    // المحذوفات (من أكثر من مفتاح)
                    final List<Map<String, dynamic>> removals =
                        (e['removals'] is List)
                            ? (e['removals'] as List)
                                .cast<Map<String, dynamic>>()
                            : (e['components_rem'] is List)
                                ? (e['components_rem'] as List)
                                    .cast<Map<String, dynamic>>()
                                : const [];

                    return _CartItemCard(
                      itemId: (e['item_id'] as num?)?.toInt() ?? 0,
                      imageUrl: img,
                      title: name,
                      price: unitTotal,
                      qty: qty,
                      addons: addons,
                      removals: removals,
                      shortDesc: shortDesc,
                      onInc: () => c.incByCartId(cartItemId),
                      onDec: () => c.decByCartId(cartItemId),
                      onRemove: () => c.removeByCartId(cartItemId),
                      onAddonInc: (addonId, current) =>
                          c.incAddonByCartId(cartItemId, addonId),
                      onAddonDec: (addonId, current) =>
                          c.decAddonByCartId(cartItemId, addonId),
                    );
                  },
                ),
              ),

              _SummaryBlock(
                subtotal: c.subtotal.value,
                delivery: c.delivery.value,
                services: c.services.value,
                total: c.total,
                onCheckout: () {
                  // الانتقال لصفحة إتمام الطلب
                  Get.to(() => const CheckoutView());
                  // أو: Get.toNamed('/checkout');
                },
              ),
            ],
          );
        }),
      ),
    );
  }
}

/* ==================== حالة السلة الفارغة ==================== */

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleColor =
        theme.textTheme.titleMedium?.color ?? Colors.black87;
    final bodyColor =
        (theme.textTheme.bodyMedium?.color ?? Colors.black54)
            .withOpacity(0.8);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: _brown,
            ),
            const SizedBox(height: 12),
            Text(
              'السلة فارغة حالياً',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'ابدأ بإضافة أصنافك المفضّلة من القائمة الرئيسية، وستظهر هنا لسهولة إتمام الطلب 🧡',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: bodyColor,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Get.back(),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _brown),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
              label: const Text(
                'رجوع للتسوّق',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _brown,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ==================== بطاقة عنصر ==================== */

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.itemId,
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.qty,
    required this.onInc,
    required this.onDec,
    required this.onRemove,
    required this.addons,
    required this.removals,
    required this.onAddonInc,
    required this.onAddonDec,
    this.shortDesc = '',
  });

  final int itemId;
  final String imageUrl;
  final String title;
  final double price;
  final int qty;
  final VoidCallback onInc;
  final VoidCallback onDec;
  final VoidCallback onRemove;

  /// [{id,name,price(double),qty(int),image_url}]
  final List<Map<String, dynamic>> addons;

  /// [{id,name}] — مكوّنات مطلوبة للحذف
  final List<Map<String, dynamic>> removals;

  final void Function(int addonId, int currentQty) onAddonInc;
  final void Function(int addonId, int currentQty) onAddonDec;

  final String shortDesc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.cardColor;
    final borderColor =
        theme.dividerColor.withOpacity(isDark ? 0.4 : 0.7);
    final subTextColor =
        (theme.textTheme.bodySmall?.color ?? Colors.black54)
            .withOpacity(isDark ? 0.7 : 0.6);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // الصورة
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 58,
                        height: 58,
                        color: theme.colorScheme.surfaceVariant,
                      ),
              ),
              const SizedBox(width: 10),

              // الاسم + السعر + الوصف المختصر
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (shortDesc.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        shortDesc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: subTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    const SizedBox(height: 2),
                    Text(
                      'د.ل ${price.toStringAsFixed(0)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),

              // عداد + حذف
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 88, maxWidth: 140),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _QtyStepperCompact(
                        value: qty,
                        onMinus: onDec,
                        onPlus: onInc,
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete_outline, color: _brown),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ====== الإضافات ======
          if (addons.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(
              height: 1,
              thickness: 1,
              color: theme.dividerColor.withOpacity(0.8),
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'إضافات',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: addons.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final a = addons[i];
                  final int id = (a['id'] as num?)?.toInt() ?? 0;
                  final String name = (a['name'] ?? '').toString();
                  final double p = (a['price'] is num)
                      ? (a['price'] as num).toDouble()
                      : double.tryParse('${a['price']}') ?? 0.0;
                  final int q = (a['qty'] is num)
                      ? (a['qty'] as num).toInt()
                      : int.tryParse('${a['qty'] ?? 0}') ?? 0;
                  final String img = (a['image_url'] ?? '').toString();

                  return _AddonCard(
                    name: name,
                    price: p,
                    qty: q,
                    imageUrl: img,
                    onPlus: () => onAddonInc(id, q),
                    onMinus: () => onAddonDec(id, q),
                  );
                },
              ),
            ),
          ],

          // ====== المحذوفات ======
          if (removals.isNotEmpty) ...[
            const SizedBox(height: 10),
            Divider(
              height: 1,
              thickness: 1,
              color: theme.dividerColor.withOpacity(0.8),
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'محذوفات',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: removals.map((m) {
                  final name = (m['name'] ?? '').toString();
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      border: Border.all(
                        color: theme.dividerColor.withOpacity(0.8),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.block, size: 14, color: Colors.red),
                        const SizedBox(width: 6),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/* ==================== عدّاد صغير ==================== */

class _QtyStepperCompact extends StatelessWidget {
  const _QtyStepperCompact({
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final int value;
  final VoidCallback onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    Widget circle(IconData i, VoidCallback onTap) => InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(i, size: 18, color: _brown),
          ),
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        circle(Icons.remove, onMinus),
        const SizedBox(width: 8),
        Text(
          '$value',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        circle(Icons.add, onPlus),
      ],
    );
  }
}

/* ==================== كرت الإضافة ==================== */

class _AddonCard extends StatelessWidget {
  const _AddonCard({
    required this.name,
    required this.price,
    required this.qty,
    required this.imageUrl,
    required this.onPlus,
    required this.onMinus,
  });

  final String name;
  final double price;
  final int qty;
  final String imageUrl;
  final VoidCallback onPlus, onMinus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final borderColor = theme.dividerColor.withOpacity(0.8);
    final priceColor =
        (theme.textTheme.bodySmall?.color ?? Colors.black54)
            .withOpacity(0.8);

    return Container(
      width: 96,
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            top: 6,
            left: 6,
            right: 6,
            bottom: 28,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl.isNotEmpty
                  ? Image.network(imageUrl, fit: BoxFit.cover)
                  : Container(color: theme.colorScheme.surfaceVariant),
            ),
          ),
          Positioned(
            left: 6,
            right: 6,
            bottom: 4,
            child: Column(
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                if (price > 0)
                  Text(
                    'د.ل ${price.toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: priceColor,
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            top: 6,
            right: 8,
            child: _tinyIconBtn(Icons.add, onPlus),
          ),
          Positioned(
            top: 6,
            left: 8,
            child: _tinyIconBtn(Icons.remove, onMinus),
          ),
          if (qty > 0)
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2FBF71),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$qty',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tinyIconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 14, color: _brown),
      ),
    );
  }
}

/* ==================== ملخص الأسعار ==================== */

class _SummaryBlock extends StatelessWidget {
  const _SummaryBlock({
    required this.subtotal,
    required this.delivery,
    required this.services,
    required this.total,
    required this.onCheckout,
  });

  final double subtotal, delivery, services, total;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgPanel =
        isDark ? theme.colorScheme.surfaceVariant : _light;

    return Container(
      decoration: BoxDecoration(
        color: bgPanel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // القيم
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _priceRow('د.ل ${subtotal.toStringAsFixed(0)}', theme),
                    _priceRow('د.ل ${delivery.toStringAsFixed(0)}', theme),
                    _priceRow('د.ل ${services.toStringAsFixed(0)}', theme),
                    const SizedBox(height: 12),
                    Text(
                      'د.ل ${total.toStringAsFixed(0)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // التسميات
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    _labelRow('سعر الأصناف'),
                    _labelRow('التوصيل'),
                    _labelRow('الخدمات'),
                    SizedBox(height: 12),
                    Text(
                      'الإجمالي',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: _brown,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'إتمام الطلب',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _priceRow(String v, ThemeData theme) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          v,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _labelRow extends StatelessWidget {
  const _labelRow(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}