// search_skincare_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'cart_logic.dart';
import 'layout_config_logic.dart';
import 'product_detail_screen.dart';
import 'product_model.dart';
import 'skincare_service.dart';
import 'tt_ui.dart';


class SearchSkincareScreen extends StatefulWidget {
  const SearchSkincareScreen({super.key});

  @override
  State<SearchSkincareScreen> createState() =>
      _SearchSkincareScreenState();
}

class _SearchSkincareScreenState
    extends State<SearchSkincareScreen> {
  final _scroller = ScrollController();
  final _searchCtrl = TextEditingController();

  bool _showFab = false;

  final _service = SkincareService();

  late Future<List<SkincareProduct>> _futureData =
      _service.search('');

  @override
  void initState() {
    super.initState();

    _scroller.addListener(() {
      final show = _scroller.position.pixels > 500;

      if (show != _showFab) {
        setState(() => _showFab = show);
      }
    });
  }

  @override
  void dispose() {
    _scroller.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<LayoutConfigLogic>();

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? TTColors.darkBg : TTColors.background,

      // PREMIUM APPBAR
      appBar: AppBar(
        toolbarHeight: 92,
        elevation: 0,
        backgroundColor:
            isDark ? TTColors.darkBg : TTColors.background,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,

        title: Container(
          height: 56,
          decoration: BoxDecoration(
            color: isDark
                ? TTColors.darkSurface
                : Colors.white,
            borderRadius: BorderRadius.circular(20),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: TextField(
            controller: _searchCtrl,
            style: TTText.body(
              size: 14,
              color: isDark
                  ? TTColors.darkText
                  : TTColors.textDark,
            ),

            onSubmitted: (text) {
              setState(() {
                _futureData =
                    _service.search(text.trim());
              });
            },

            decoration: InputDecoration(
              border: InputBorder.none,

              hintText: 'Search skincare...',

              hintStyle: TTText.body(
                size: 14,
                color: isDark
                    ? TTColors.darkMuted
                    : TTColors.textLight,
              ),

              prefixIcon: Icon(
                Icons.search_rounded,
                color: isDark
                    ? TTColors.darkMuted
                    : TTColors.textMuted,
              ),

              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark
                            ? TTColors.darkMuted
                            : TTColors.textMuted,
                      ),
                      onPressed: () {
                        _searchCtrl.clear();

                        setState(() {
                          _futureData =
                              _service.search('');
                        });
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),

      body: RefreshIndicator(
        color: TTColors.primary,
        backgroundColor: isDark
            ? TTColors.darkSurface
            : Colors.white,

        onRefresh: () async {
          setState(() {
            _futureData =
                _service.search(_searchCtrl.text.trim());
          });
        },

        child: FutureBuilder<List<SkincareProduct>>(
          future: _futureData,

          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildError(
                snapshot.error.toString(),
                isDark,
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.done) {
              return _buildResults(
                snapshot.data!,
                config,
                isDark,
              );
            }

            return _buildSkeleton(isDark);
          },
        ),
      ),

      floatingActionButton: _showFab
          ? FloatingActionButton(
              backgroundColor: TTColors.primary,
              foregroundColor: Colors.white,
              elevation: 3,

              shape: const CircleBorder(),

              onPressed: () {
                _scroller.animateTo(
                  0,
                  duration:
                      const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              },

              child: const Icon(
                Icons.arrow_upward_rounded,
              ),
            )
          : null,
    );
  }

  // RESULTS

  Widget _buildResults(
    List<SkincareProduct> items,
    LayoutConfigLogic config,
    bool isDark,
  ) {
    if (_searchCtrl.text.trim().isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,

                decoration: BoxDecoration(
                  color: isDark
                      ? TTColors.darkSurface
                      : Colors.white,

                  borderRadius:
                      BorderRadius.circular(28),

                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(0.04),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),

                child: Icon(
                  Icons.search_rounded,
                  size: 42,
                  color: isDark
                      ? TTColors.darkMuted
                      : TTColors.textLight,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Search Products',
                style: TTText.display(
                  size: 22,
                  color: isDark
                      ? TTColors.darkText
                      : TTColors.textDark,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Find skincare products, brands,\nand ingredients instantly.',
                textAlign: TextAlign.center,
                style: TTText.body(
                  size: 14,
                  color: isDark
                      ? TTColors.darkMuted
                      : TTColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Container(
                width: 90,
                height: 90,

                decoration: BoxDecoration(
                  color: isDark
                      ? TTColors.darkSurface
                      : Colors.white,

                  borderRadius:
                      BorderRadius.circular(28),

                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(0.04),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),

                child: Icon(
                  Icons.search_off_rounded,
                  size: 42,
                  color: isDark
                      ? TTColors.darkMuted
                      : TTColors.textLight,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'No Results Found',
                style: TTText.display(
                  size: 22,
                  color: isDark
                      ? TTColors.darkText
                      : TTColors.textDark,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Try searching for another product.',
                style: TTText.body(
                  size: 14,
                  color: isDark
                      ? TTColors.darkMuted
                      : TTColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isLandscape =
        MediaQuery.of(context).orientation ==
            Orientation.landscape;

    final w = MediaQuery.of(context).size.width;

    return GridView.builder(
      controller: _scroller,

      padding: EdgeInsets.symmetric(
        horizontal: w > 1200
            ? (w - 1200) / 2
            : 16,
        vertical: 20,
      ),

      physics: const BouncingScrollPhysics(),

      gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:
            config.isGridStyle
                ? (isLandscape ? 4 : 2)
                : 1,

        childAspectRatio:
            config.isGridStyle ? 0.68 : 5 / 2,

        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
      ),

      itemCount: items.length,

      itemBuilder: (_, i) =>
          _buildCard(items[i], isDark),
    );
  }

  // PRODUCT CARD

  Widget _buildCard(
    SkincareProduct item,
    bool isDark,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),

      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                ProductDetailScreen(item),
          ),
        );
      },

      child: Container(
        clipBehavior: Clip.antiAlias,

        decoration: BoxDecoration(
          color: isDark
              ? TTColors.darkCard
              : Colors.white,

          borderRadius: BorderRadius.circular(24),

          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.white.withOpacity(0.03)
                  : Colors.black.withOpacity(0.04),

              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Expanded(
              child: Stack(
                children: [
                  Hero(
                    tag: item.id,

                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),

                      child: CachedNetworkImage(
                        imageUrl: item.images[0],

                        fit: BoxFit.cover,
                        width: double.infinity,

                        placeholder: (_, __) =>
                            Container(
                          color: isDark
                              ? TTColors.darkSurface
                              : TTColors.navPill,
                        ),

                        errorWidget: (_, __, ___) =>
                            Container(
                          color: isDark
                              ? TTColors.darkSurface
                              : TTColors.navPill,
                        ),
                      ),
                    ),
                  ),

                  if (item.hasDiscount)
                    Positioned(
                      top: 14,
                      left: 14,

                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(50),
                        ),

                        child: Text(
                          '-${item.discountPercent}%',

                          style: TTText.body(
                            size: 10,
                            weight: FontWeight.w800,
                            color: TTColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                  14, 14, 14, 6),

              child: Text(
                item.brand.toUpperCase(),

                style: TTText.label(
                  size: 9,
                  color: TTColors.primary,
                ),
              ),
            ),

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
              ),

              child: Text(
                item.title,

                maxLines: 2,
                overflow: TextOverflow.ellipsis,

                style: TTText.body(
                  size: 14,
                  weight: FontWeight.w700,

                  color: isDark
                      ? TTColors.darkText
                      : TTColors.textDark,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                  14, 12, 14, 16),

              child: Row(
                children: [
                  Text(
                    '\$${item.discountPrice}',

                    style: TTText.body(
                      size: 15,
                      weight: FontWeight.w800,
                      color: TTColors.primary,
                    ),
                  ),

                  const Spacer(),

                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: Colors.amber,
                  ),

                  Text(
                    ' ${item.rating}',

                    style: TTText.body(
                      size: 11,
                      weight: FontWeight.w700,

                      color: isDark
                          ? TTColors.darkMuted
                          : TTColors.textMuted,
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

  // SKELETON

  Widget _buildSkeleton(bool isDark) {
    return Skeletonizer(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: 6,

        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: 16,
          mainAxisSpacing: 20,
        ),

        itemBuilder: (_, __) {
          return Container(
            decoration: BoxDecoration(
              color: isDark
                  ? TTColors.darkCard
                  : Colors.white,

              borderRadius:
                  BorderRadius.circular(24),
            ),

            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? TTColors.darkSurface
                          : TTColors.navPill,

                      borderRadius:
                          const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  height: 12,
                  width: 100,

                  decoration: BoxDecoration(
                    color: isDark
                        ? TTColors.darkBorder
                        : TTColors.border,

                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  height: 12,
                  width: 70,

                  decoration: BoxDecoration(
                    color: isDark
                        ? TTColors.darkBorder
                        : TTColors.border,

                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  // ERROR

  Widget _buildError(
    String error,
    bool isDark,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: isDark
                    ? TTColors.darkSurface
                    : Colors.white,

                shape: BoxShape.circle,

                boxShadow: [
                  BoxShadow(
                    color:
                        Colors.black.withOpacity(0.04),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),

              child: Icon(
                Icons.wifi_off_rounded,
                size: 42,
                color: TTColors.primary,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Something went wrong',

              style: TTText.display(
                size: 20,

                color: isDark
                    ? TTColors.darkText
                    : TTColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              error,

              textAlign: TextAlign.center,

              style: TTText.body(
                size: 13,

                color: isDark
                    ? TTColors.darkMuted
                    : TTColors.textMuted,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 52,

              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: TTColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,

                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                ),

                onPressed: () {
                  setState(() {
                    _futureData = _service.search(
                      _searchCtrl.text.trim(),
                    );
                  });
                },

                icon: const Icon(
                  Icons.refresh_rounded,
                ),

                label: Text(
                  'Try Again',

                  style: TTText.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: Colors.white,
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