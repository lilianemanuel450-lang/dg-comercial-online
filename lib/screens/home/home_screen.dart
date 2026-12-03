import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import '../../data/mock_data.dart';
import '../../providers/notifications_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_search_bar.dart';
import '../../widgets/product_card.dart';
import '../categories/category_products_screen.dart';
import '../product/product_details_screen.dart';
import '../search/search_screen.dart';
import '../account/notifications_screen.dart';
import '../orders/orders_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsProvider>().unreadCount;
    final promos = MockData.products.where((p) => p.hasPromotion).toList();
    final maxDiscount = promos.isEmpty
        ? 0
        : promos.map((p) => p.discountPercent).reduce((a, b) => a > b ? a : b);
    final featured = MockData.featured;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.orange,
          backgroundColor: AppColors.surface,
          onRefresh: () async =>
              Future.delayed(const Duration(milliseconds: 500)),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _topBar(context, unread)),
              SliverToBoxAdapter(child: _search(context)),
              SliverToBoxAdapter(child: _stories(context)),
              if (promos.isNotEmpty)
                SliverToBoxAdapter(child: _banner(context, maxDiscount)),
              SliverToBoxAdapter(child: _sectionHeader(context)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 226,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final product = featured[i];
                      return ProductCard(
                        product: product,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailsScreen(product: product),
                          ),
                        ),
                      );
                    },
                    childCount: featured.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, int unread) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (rect) =>
                AppColors.primaryGradient.createShader(rect),
            child: const Text(
              'Angoshopping',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 24,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrdersScreen()),
            ),
            icon: const Icon(PhosphorIconsRegular.receipt,
                color: AppColors.darkText, size: 28),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const NotificationsScreen()),
            ),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(PhosphorIconsRegular.bell,
                    color: AppColors.darkText, size: 28),
                if (unread > 0)
                  Positioned(
                    right: 1,
                    top: 1,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _search(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: AppSearchBar(
        readOnly: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ),
      ),
    );
  }

  void _openOffers(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(
          categoryId: null,
          title: 'Ofertas especiais',
          productsOverride:
              MockData.products.where((p) => p.hasPromotion).toList(),
        ),
      ),
    );
  }

  Widget _stories(BuildContext context) {
    final cats = MockData.categories;

    return SizedBox(
      height: 116,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: cats.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          if (i == 0) {
            return _StoryItem(
              label: 'Ofertas',
              onTap: () => _openOffers(context),
              child: const Icon(PhosphorIconsRegular.tag,
                  color: Colors.white, size: 30),
            );
          }
          final cat = cats[i - 1];
          return _StoryItem(
            label: cat.name,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryProductsScreen(
                  categoryId: cat.id,
                  title: cat.name,
                ),
              ),
            ),
            child: Icon(cat.icon, color: Colors.white, size: 30),
          );
        },
      ),
    );
  }

  Widget _banner(BuildContext context, int maxDiscount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: GestureDetector(
        onTap: () => _openOffers(context),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(60),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Oferta especial',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Até $maxDiscount%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const Text(
                      'de desconto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(PhosphorIconsRegular.arrowRight,
                          color: AppColors.background, size: 20),
                    ),
                  ],
                ),
              ),
              const Icon(PhosphorIconsRegular.tag,
                  color: Colors.white, size: 84),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          const Text(
            'Em alta',
            style: TextStyle(
              color: AppColors.darkText,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(PhosphorIconsFill.fire,
              color: AppColors.orange, size: 20),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryProductsScreen(
                  categoryId: null,
                  title: 'Em alta',
                  productsOverride: MockData.featured,
                ),
              ),
            ),
            child: const Text(
              'Ver tudo',
              style: TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback onTap;

  const _StoryItem({
    required this.label,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(2.5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.heroGradient,
              ),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                ),
                child: Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                  ),
                  child: child,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.darkText,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
