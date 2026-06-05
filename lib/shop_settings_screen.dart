// shop_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_logic.dart';
import 'layout_config_logic.dart';
import 'tt_ui.dart';

class ShopSettingsScreen extends StatelessWidget {
  const ShopSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final config = context.watch<LayoutConfigLogic>();
    final cart = context.watch<CartLogic>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const avatarUrl =
        'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=300';

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8F8FC),

      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        title: Text(
          'Settings',
          style: TTText.display(
            size: 24,
            color: isDark
                ? TTColors.darkText
                : TTColors.textDark,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // ===================================================
          // PROFILE HEADER
          // ===================================================

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [
                  TTColors.primary,
                  TTColors.primaryLight,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: TTColors.primary.withOpacity(0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),

            child: Column(
              children: [

                const CircleAvatar(
                  radius: 42,
                  backgroundImage: NetworkImage(avatarUrl),
                ),

                const SizedBox(height: 16),

                Text(
                  'Skincare Enthusiast',
                  style: TTText.display(
                    size: 22,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Glow naturally every day ✨',
                  style: TTText.body(
                    size: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ===================================================
          // THEME SECTION
          // ===================================================

          _sectionTitle(
            'Appearance',
            isDark,
          ),

          const SizedBox(height: 14),

          _premiumTile(
            context: context,
            isDark: isDark,
            icon: config.dark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            title:
                'Switch to ${config.dark ? "Light" : "Dark"} Mode',
            subtitle:
                'Customize your skincare experience',
            onTap: () {
              context.read<LayoutConfigLogic>().toggleDark();
            },
          ),

          const SizedBox(height: 16),

          _premiumTile(
            context: context,
            isDark: isDark,
            icon: config.isGridStyle
                ? Icons.view_list_rounded
                : Icons.grid_view_rounded,
            title:
                'Switch to ${config.isGridStyle ? "List" : "Grid"} Style',
            subtitle:
                'Change how products are displayed',
            onTap: () {
              context.read<LayoutConfigLogic>().toggleStyle();
            },
          ),

          const SizedBox(height: 32),

          // ===================================================
          // SHOPPING SECTION
          // ===================================================

          _sectionTitle(
            'Shopping',
            isDark,
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: isDark
                  ? TTColors.darkCard
                  : Colors.white,

              borderRadius: BorderRadius.circular(24),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),

            child: Column(
              children: [

                Row(
                  children: [

                    Container(
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: TTColors.primary.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(18),
                      ),

                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: TTColors.primary,
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Text(
                            'Cart Summary',
                            style: TTText.body(
                              size: 15,
                              weight: FontWeight.w700,
                              color: isDark
                                  ? TTColors.darkText
                                  : TTColors.textDark,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            '${cart.totalCount} item(s)',
                            style: TTText.body(
                              size: 12,
                              color: isDark
                                  ? TTColors.darkMuted
                                  : TTColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      '\$${cart.totalPrice.toStringAsFixed(2)}',
                      style: TTText.body(
                        size: 18,
                        weight: FontWeight.w800,
                        color: TTColors.primary,
                      ),
                    ),
                  ],
                ),

                if (cart.items.isNotEmpty) ...[

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 52,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: TTColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                      ),

                      onPressed: () {
                        context.read<CartLogic>().clear();

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            backgroundColor:
                                TTColors.primary,

                            behavior:
                                SnackBarBehavior.floating,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),

                            content: Text(
                              'Cart cleared successfully',
                              style: TTText.body(
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },

                      child: Text(
                        'Clear Cart',
                        style: TTText.body(
                          size: 14,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ===================================================
          // ABOUT SECTION
          // ===================================================

          _sectionTitle(
            'About',
            isDark,
          ),

          const SizedBox(height: 14),

          _premiumTile(
            context: context,
            isDark: isDark,
            icon: Icons.info_outline_rounded,
            title: 'Application Version',
            subtitle: 'TT SkinCare 2026 Edition',
            trailing: Text(
              'v1.0.0',
              style: TTText.body(
                size: 13,
                weight: FontWeight.w700,
                color: TTColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // =========================================================
  // PREMIUM TILE
  // =========================================================

  Widget _premiumTile({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: isDark
              ? TTColors.darkCard
              : Colors.white,

          borderRadius: BorderRadius.circular(24),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: Row(
          children: [

            Container(
              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: TTColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),

              child: Icon(
                icon,
                color: TTColors.primary,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: TTText.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: isDark
                          ? TTColors.darkText
                          : TTColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: TTText.body(
                      size: 12,
                      color: isDark
                          ? TTColors.darkMuted
                          : TTColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            trailing ??
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: isDark
                      ? TTColors.darkMuted
                      : TTColors.textMuted,
                ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // SECTION TITLE
  // =========================================================

  Widget _sectionTitle(
    String text,
    bool isDark,
  ) {
    return Text(
      text.toUpperCase(),
      style: TTText.label(
        size: 11,
        color: isDark
            ? TTColors.darkMuted
            : TTColors.textMuted,
      ),
    );
  }
}