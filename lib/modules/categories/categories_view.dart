// lib/modules/categories/categories_view.dart
import 'dart:convert'; // ✅ للكاش

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ✅ للكاش

import '../../app_routes.dart';
import '../../home/home_controller.dart';
import '../../data/models/category.dart';

const brown = Color(0xFF6F3F17);

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  static const pageBg = Color(0xFFF7F4EF);
  static const brown = Color(0xFF6F3F17);

  /// 🔐 نضمن تهيئة الكاش مرة واحدة فقط
  static bool _cacheInitDone = false;
  static const _catsCacheKey = 'evoranta_cats_cache_v1';

  @override
  Widget build(BuildContext context) {
    // نستخدم نفس HomeController اللي محطوط في الهوم
    final HomeController c = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(), permanent: true);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // ✅ تهيئة نظام الكاش مرة واحدة (قراءة قديمة + حفظ أي تحديث جديد)
    if (!_cacheInitDone) {
      _cacheInitDone = true;
      _initCache(c);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor:
              theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
          elevation: 0.5,
          centerTitle: true,
          title: Text(
            'جميع الأقسام',
            style: theme.textTheme.titleMedium?.copyWith(
              color: brown,
              fontWeight: FontWeight.w700,
            ),
          ),
          foregroundColor: brown,
          iconTheme: const IconThemeData(color: brown),
        ),
        body: Obx(() {
          return Column(
            children: [
              // ===== شريط تنبيه علوي جميل عند انقطاع الشبكة / خطأ عام =====
              if (c.netError.value)
                _NetBanner(
                  message: c.netMsg.value,
                  onRetry: c.retry, // يعيد تحميل كل شيء
                ),

              // ===== المحتوى الرئيسي مع سحب للتحديث =====
              Expanded(
                child: RefreshIndicator(
                  color: brown,
                  onRefresh: () async => c.fetchCategories(),
                  child: _buildBody(context, c),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  /// 🧠 تهيئة الكاش: نحاول نقرأ آخر أقسام محفوظة، ونراقب أي تغيير ونحفظه
  static Future<void> _initCache(HomeController c) async {
    // 1) نحاول نقرأ أقسام قديمة من الكاش لو الكنترولر فاضي
    try {
      final sp = await SharedPreferences.getInstance();
      final s = sp.getString(_catsCacheKey);
      if (s != null && s.isNotEmpty && c.categories.isEmpty) {
        final data = jsonDecode(s);
        if (data is List) {
          final list = data
              .map((e) => CategoryModel.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ))
              .toList();
          c.categories.assignAll(list);
        }
      }
    } catch (_) {
      // نتجاهل أي خطأ في الكاش بصمت حتى ما نكسر الشاشة
    }

    // 2) أي تحديث على قائمة الأقسام → نخزّنه في الكاش
    ever<List<CategoryModel>>(c.categories, (list) async {
      try {
        final sp = await SharedPreferences.getInstance();
        final data = list
            .map((cat) => {
                  'id': cat.id,
                  'name': cat.name,
                  'image_url': cat.imageUrl,
                })
            .toList();
        await sp.setString(_catsCacheKey, jsonEncode(data));
      } catch (_) {
        // تجاهل بصمت
      }
    });
  }

  Widget _buildBody(BuildContext context, HomeController c) {
    final theme = Theme.of(context);

    if (c.loadingCats.value && c.categories.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: brown));
    }

    if (c.categories.isEmpty) {
      // حالة عدم وجود أقسام: رسالة ودّية وزر إعادة المحاولة
      return _EmptyState(
        title: c.netError.value ? 'تعذّر جلب الأقسام' : 'لا توجد أقسام حالياً',
        message: c.netError.value
            ? '⚠️ قد يكون الإنترنت مقطوعاً مؤقتاً. تحقّق من الشبكة وحاول مرة أخرى.'
            : 'سيتم عرض الأقسام عند توفرها من المطعم.',
        actionLabel: 'إعادة المحاولة',
        onAction: c.fetchCategories,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // شبكتين
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemCount: c.categories.length,
      itemBuilder: (_, i) {
        final CategoryModel cat = c.categories[i];
        return _CategoryCard(
          name: cat.name,
          imageUrl: cat.imageUrl,
          onTap: () => Get.toNamed(
            AppRoutes.items,
            arguments: {'categoryId': cat.id, 'categoryName': cat.name},
          ),
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.name,
    required this.imageUrl,
    required this.onTap,
  });

  final String name;
  final String imageUrl;
  final VoidCallback onTap;

  static const brown = Color(0xFF6F3F17);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.cardColor;
    final errorBg = theme.colorScheme.surfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(.35)
                  : Colors.black.withOpacity(.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                // صورة بديلة هادئة عند الخطأ
                errorBuilder: (_, __, ___) =>
                    Container(color: errorBg),
              ),
            ),
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: const BoxDecoration(
                color: brown,
                borderRadius: BorderRadius.vertical(top: Radius.zero),
              ),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شريط علوي أنيق لعرض رسالة الشبكة/الخطأ + زر إعادة المحاولة
class _NetBanner extends StatelessWidget {
  const _NetBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark
        ? theme.colorScheme.errorContainer.withOpacity(0.4)
        : const Color(0xFFFBEFE1);
    final borderColor = isDark
        ? theme.colorScheme.errorContainer.withOpacity(0.7)
        : const Color(0xFFE5C9AA);
    final iconColor = isDark
        ? theme.colorScheme.onErrorContainer
        : const Color(0xFF8B5A2B);
    final textColor = isDark
        ? theme.colorScheme.onErrorContainer
        : const Color(0xFF704422);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: textColor,
                fontSize: 13.5,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'إعادة المحاولة',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: brown,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// واجهة فراغ أنيقة برسالة ودّية وزر إجراء
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleColor =
        theme.textTheme.titleMedium?.color ?? const Color(0xFF111827);
    final bodyColor =
        (theme.textTheme.bodyMedium?.color ?? const Color(0xFF6B7280))
            .withOpacity(0.85);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.category_outlined,
              size: 56,
              color: brown,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.35,
                color: bodyColor,
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: onAction,
              child: const Text(
                'إعادة المحاولة',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: brown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
