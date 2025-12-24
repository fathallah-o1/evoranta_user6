import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iforenta_app_2/modules/favorites/favorites_controller.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  // 🎨 نفس ألوان طلباتي
  static const Color brown = Color(0xFF6F3F17);
  static const Color pageBg = Color(0xFFF7F4EF);
  static const Color cardBg = Colors.white;

  @override
  Widget build(BuildContext context) {
    final f = Get.find<FavoritesController>()..load();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color bgColor =
        isDark ? theme.scaffoldBackgroundColor : pageBg;
    final Color appBarColor =
        isDark ? theme.cardColor : cardBg;
    final Color cardColor =
        isDark ? theme.cardColor : cardBg;
    final Color emptyIconColor =
        isDark ? Colors.white38 : Colors.black26;
    final Color emptyTextColor =
        isDark ? Colors.white70 : Colors.black45;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: appBarColor,
          elevation: 0.4,
          centerTitle: true,
          title: const Text(
            'المفضّلة',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: brown,
            ),
          ),
          iconTheme: const IconThemeData(color: brown),
        ),
        body: Obx(() {
          if (f.isBusy.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (f.favorites.isEmpty) {
            // ✅ حالة الفراغ: القلب + النص في المنتصف
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 60,
                    color: emptyIconColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'لا توجد عناصر مضافة إلى المفضّلة بعد',
                    style: TextStyle(color: emptyTextColor),
                    textAlign: TextAlign.center, // ✅ النص في المنتصف
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
            itemCount: f.favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final e = f.favorites[i];

              final name = e['name']?.toString() ?? '';
              final price = e['price']?.toString() ?? '-';
              final rating = e['rating']?.toString() ?? '-';

              return Card(
                color: cardColor,
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => f.openFavDetail(e),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: Row(
                      children: [
                        // الصورة
                        if (e['image_url'] != null &&
                            e['image_url'].toString().isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              e['image_url'].toString(),
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 64,
                                height: 64,
                                color: isDark
                                    ? theme.cardColor
                                    : const Color(0xFFF2EFEA),
                                child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: brown,
                                ),
                              ),
                            ),
                          )
                        else
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.cardColor
                                  : const Color(0xFFF2EFEA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: brown,
                            ),
                          ),

                        const SizedBox(width: 10),

                        // النصوص
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    'السعر: ',
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '$price د.ل',
                                    style: const TextStyle(
                                      color: brown,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    rating != 'null' ? rating : '-',
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 4),

                        // زر إزالة من المفضلة
                        IconButton(
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                          ),
                          onPressed: () =>
                              f.toggle(int.parse(e['item_id'].toString())),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
