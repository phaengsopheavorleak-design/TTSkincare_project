// product_catalog_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'cart_logic.dart';
import 'layout_config_logic.dart';
import 'product_detail_screen.dart';
import 'product_model.dart';
import 'skincare_service.dart';
import 'shop_parent_screen.dart';

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({super.key});

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  final _scroller = ScrollController();
  bool _showFab = false;
  String _selectedCategory = 'All';
  List<String> _categories = ['All'];

  final _service = SkincareService();
  late Future<List<SkincareProduct>> _futureData = _service.readAll();

  @override
  void initState() {
    super.initState();
    _scroller.addListener(() {
      final show = _scroller.position.pixels > 500;
      if (show != _showFab) setState(() => _showFab = show);
    });
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final all = await _service.readAll();
    final cats = all.map((p) => p.category.name).toSet().toList()..sort();
    setState(() => _categories = ['All', ...cats]);
  }

  @override
  void dispose() {
    _scroller.dispose();
    super.dispose();
  }

  void _onCategorySelected(String cat) {
    setState(() {
      _selectedCategory = cat;
      _futureData = cat == 'All' ? _service.readAll() : _service.readByCategory(cat);
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<LayoutConfigLogic>();
    final cart = context.watch<CartLogic>();
    final isDark = config.dark;

    final dynamicTextColor = isDark ? TTColors.textWhite : TTColors.textDark;
    final dynamicMutedColor = isDark ? TTColors.textMutedDark : TTColors.textMuted;

    return TTGradientScaffold(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Navigation Utility Strip Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: dynamicTextColor),
                    onPressed: () => context.read<LayoutConfigLogic>().toggleDark(),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(config.isGridStyle ? Icons.list : Icons.grid_view, color: dynamicTextColor),
                        onPressed: () => context.read<LayoutConfigLogic>().toggleStyle(),
                      ),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: Icon(Icons.shopping_bag_outlined, color: dynamicTextColor, size: 26),
                            onPressed: () => _showCart(context),
                          ),
                          if (cart.totalCount > 0)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: CircleAvatar(
                                radius: 8.5,
                                backgroundColor: isDark ? TTColors.borderDark : TTColors.primary,
                                child: Text(
                                  '${cart.totalCount}',
                                  style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
            
            Expanded(
              child: RefreshIndicator(
                color: TTColors.primary,
                onRefresh: () async {
                  setState(() {
                    _futureData = _selectedCategory == 'All' ? _service.readAll() : _service.readByCategory(_selectedCategory);
                  });
                },
                child: SingleChildScrollView(
                  controller: _scroller,
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Correct Brand Identity Header Display Component
                      Image.asset(
                        'assets/logo.png', // Ensure this matches your pubspec.yaml declaration path!
                        height: 110,
                        fit: BoxFit.contain,
                        errorBuilder: (c, o, s) {
                          // Clean fallback design if the asset hasn't compiled yet during hot reload
                          return Column(
                            children: [
                              Icon(Icons.spa_rounded, color: isDark ? TTColors.borderDark : TTColors.primary, size: 54),
                              const SizedBox(height: 6),
                              Text(
                                'TTSkinCare',
                                style: TTText.display(size: 28, weight: FontWeight.w700, color: dynamicTextColor),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NATURAL RADIANCE · AUTHENTIC BEAUTY',
                        style: TextStyle(
                          fontSize: 8, 
                          fontWeight: FontWeight.bold, 
                          color: dynamicMutedColor, 
                          letterSpacing: 1.8
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Text-Only Horizontal Category Filters
                      SizedBox(
                        height: 75,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _categories.length,
                          itemBuilder: (context, i) {
                            final cat = _categories[i];
                            final isSelected = cat == _selectedCategory;
                            return _buildCleanTextFilter(cat, isSelected, isDark);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.spa_outlined, color: dynamicTextColor, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            _selectedCategory.toUpperCase(), 
                            style: TTText.display(size: 22, weight: FontWeight.w700, spacing: 0.5, color: dynamicTextColor)
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.water_drop_outlined, color: Color(0xFF9881D1), size: 18),
                        ],
                      ),
                      const SizedBox(height: 20),

                      FutureBuilder<List<SkincareProduct>>(
                        future: _futureData,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(child: Text('Sync Error: ${snapshot.error}', style: TextStyle(color: dynamicTextColor)));
                          }
                          if (snapshot.connectionState == ConnectionState.done) {
                            final products = snapshot.data ?? [];
                            if (products.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.all(40.0),
                                child: Center(child: Text('No products found.', style: TextStyle(color: dynamicMutedColor))),
                              );
                            }
                            return _buildDynamicCatalogLayout(products, config, isDark);
                          }
                          return _buildLuxurySkeleton(config);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED: No icons, pure text bubbles as shown in image_a4ab5e.png
  Widget _buildCleanTextFilter(String title, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () => _onCategorySelected(title),
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: isSelected 
                    ? const Color(0xFFDCA4CE).withOpacity(0.4) 
                    : (isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.4)),
                border: Border.all(
                  color: isSelected 
                      ? (isDark ? TTColors.borderDark : TTColors.primary) 
                      : (isDark ? Colors.white12 : const Color(0xFFE5D7EB)), 
                  width: 1.4
                ),
              ),
              child: Center(
                child: Text(
                  title, 
                  style: TTText.body(
                    size: 13, 
                    weight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected 
                        ? (isDark ? TTColors.textWhite : TTColors.textDark) 
                        : (isDark ? TTColors.textMutedDark : TTColors.textMuted)
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicCatalogLayout(List<SkincareProduct> items, LayoutConfigLogic config, bool isDark) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final cart = context.read<CartLogic>();

    if (config.isGridStyle) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isLandscape ? 4 : 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          mainAxisExtent: 320,
        ),
        itemBuilder: (context, i) {
          final item = items[i];
          return TTProductCard(
            name: item.title,
            brand: item.brand,
            price: item.discountPrice.toString(),
            imageUrl: item.images[0],
            onAddTap: () {
              cart.addItem(item);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.title} added!'), duration: const Duration(seconds: 1)),
              );
            },
          );
        },
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) {
        final item = items[i];
        final cardBg = isDark ? const Color(0xFF1A151D) : Colors.white;
        final textColor = isDark ? TTColors.textWhite : TTColors.textDark;
        final borderColor = isDark ? TTColors.borderDark.withOpacity(0.4) : TTColors.borderLight;

        return Container(
          height: 130,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          child: Row(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(imageUrl: item.images[0], fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(item.brand.toUpperCase(), style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isDark ? TTColors.borderDark : TTColors.primaryLight, letterSpacing: 0.8)),
                    Text(item.title, style: TTText.display(size: 16, weight: FontWeight.w700, color: textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('\$${item.discountPrice}', style: TTText.display(size: 14.5, weight: FontWeight.w800, color: textColor)),
                    const Spacer(),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(colors: isDark ? [const Color(0xFF8C5294), const Color(0xFF63326E)] : [const Color(0xFFCE9FD7), const Color(0xFFAD8BC9)]),
                        ),
                        child: TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: () => cart.addItem(item),
                          child: Text('ADD TO BAG', style: TTText.body(size: 9.5, weight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildLuxurySkeleton(LayoutConfigLogic config) {
    return Skeletonizer(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          mainAxisExtent: 320,
        ),
        itemCount: 4,
        itemBuilder: (context, _) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: TTColors.borderLight, width: 1.4),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  void _showCart(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.read<LayoutConfigLogic>().dark ? const Color(0xFF1A151D) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _CartSheet(),
    );
  }
}

class _CartSheet extends StatelessWidget {
  const _CartSheet();

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartLogic>();
    final isDark = context.watch<LayoutConfigLogic>().dark;
    final textColor = isDark ? TTColors.textWhite : TTColors.textDark;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 44,
            height: 4.5,
            decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Shopping Bag (${cart.totalCount})', style: TTText.display(size: 19, weight: FontWeight.w700, color: textColor)),
                TextButton(
                  onPressed: cart.clear, 
                  child: Text('Clear All', style: TextStyle(color: isDark ? TTColors.borderDark : TTColors.primaryLight, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: cart.items.isEmpty
                ? const Center(child: Text('Your bag is currently empty.', style: TextStyle(color: TTColors.textMuted)))
                : ListView.builder(
                    controller: ctrl,
                    itemCount: cart.items.length,
                    itemBuilder: (_, i) {
                      final ci = cart.items[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(imageUrl: ci.product.images[0], width: 54, height: 54, fit: BoxFit.cover),
                        ),
                        title: Text(ci.product.title, style: TTText.display(size: 15, weight: FontWeight.w700, color: textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('\$${ci.product.discountPrice}', style: TTText.body(size: 13, color: isDark ? TTColors.textMutedDark : TTColors.textMuted)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline, size: 22, color: isDark ? TTColors.borderDark : TTColors.primaryLight),
                              onPressed: () => context.read<CartLogic>().decrementItem(ci.product.id),
                            ),
                            Text('${ci.quantity}', style: TTText.body(size: 14, weight: FontWeight.w700, color: textColor)),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline, size: 22, color: isDark ? TTColors.borderDark : TTColors.primaryLight),
                              onPressed: () => context.read<CartLogic>().addItem(ci.product),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(colors: isDark ? [const Color(0xFF8C5294), const Color(0xFF63326E)] : [const Color(0xFFCE9FD7), const Color(0xFFAD8BC9)]),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: cart.items.isEmpty
                      ? null
                      : () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order complete!')));
                          cart.clear();
                        },
                  child: Text(
                    'PROCEED TO CHECKOUT  •  \$${cart.totalPrice.toStringAsFixed(2)}',
                    style: TTText.body(size: 12, weight: FontWeight.w800, color: Colors.white, spacing: 0.8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}