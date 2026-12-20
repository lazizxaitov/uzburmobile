class BannerItem {
  const BannerItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.bannerType = 'image',
    this.useTargetImage = false,
    this.targetProductId,
    this.targetCategoryId,
    this.targetProductIds = const <String>[],
    this.linkUrl,
  });

  final String id;
  final String title;
  final String imageUrl;
  final String bannerType;
  final bool useTargetImage;
  final String? targetProductId;
  final String? targetCategoryId;

  /// Товары акции (тип баннера `products`) в порядке показа.
  final List<String> targetProductIds;
  final String? linkUrl;
}

/// Подборка товаров (например, акция из баннера) — открывается как категория.
class ProductCollection {
  const ProductCollection({required this.title, required this.productIds});

  final String title;
  final List<String> productIds;
}
