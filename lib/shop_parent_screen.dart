// shop_parent_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart'; // REQUIRED TO READ THE THEME STATE
import 'layout_config_logic.dart';
import 'product_catalog_screen.dart';
import 'search_skincare_screen.dart';
import 'shop_settings_screen.dart';

class TTColors {
  TTColors._();

  // Premium Light Mode Tokens
  static const primary      = Color(0xFF63326E);
  static const primaryLight = Color(0xFF8C5294);
  static const bgGradient1  = Color(0xFFF7CADA); 
  static const bgGradient2  = Color(0xFFD4C2FC); 
  static const textDark     = Color(0xFF421C4A);
  static const textMuted    = Color(0xFF7A5880);
  static const borderLight  = Color(0xFF63326E);

  // Premium Dark Mode Tokens (Deep Black / Premium Charcoal Slate Transitions)
  static const bgDark1      = Color(0xFF121212); // Elegant true black background base
  static const bgDark2      = Color(0xFF1E1622); // Subtle luxury plum tint gradient
  static const textWhite    = Color(0xFFF5EEF7);
  static const textMutedDark= Color(0xFFA68FA9);
  static const borderDark   = Color(0xFFCE9FD7);
}

class TTText {
  TTText._();

  static TextStyle display({
    required double size,
    FontWeight weight = FontWeight.w700,
    required Color color,
    double spacing = 0.0,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
        height: 1.2,
      );

  static TextStyle body({
    required double size,
    FontWeight weight = FontWeight.w400,
    required Color color,
    double spacing = 0.1,
  }) =>
      GoogleFonts.nunito(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
        height: 1.35,
      );
}

// ─────────────────────────────────────────────────────────────
// FIXED DYNAMIC BACKGROUND SCAFFOLD
// ─────────────────────────────────────────────────────────────
class TTGradientScaffold extends StatelessWidget {
  final Widget child;

  const TTGradientScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Watches the theme state provider configuration to switch the canvas colors automatically
    final isDark = context.watch<LayoutConfigLogic>().dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300), // Smooth transition when toggling background style
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark 
                ? [TTColors.bgDark1, TTColors.bgDark2] 
                : [TTColors.bgGradient1, TTColors.bgGradient2],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: child,
      ),
    );
  }
}

ThemeData ttSkinCareTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );

// ─────────────────────────────────────────────────────────────
// NAVIGATION MAIN WRAPPER COMPONENT
// ─────────────────────────────────────────────────────────────
class ShopParentScreen extends StatefulWidget {
  const ShopParentScreen({super.key});

  @override
  State<ShopParentScreen> createState() => _ShopParentScreenState();
}

class _ShopParentScreenState extends State<ShopParentScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<LayoutConfigLogic>().dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark 
                  ? [TTColors.bgDark1, TTColors.bgDark2] 
                  : [TTColors.bgGradient1, TTColors.bgGradient2],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: PersistentTabView(
            backgroundColor: Colors.transparent,
            tabs: [
              PersistentTabConfig(
                screen: const ProductCatalogScreen(),
                item: ItemConfig(
                  icon: const Icon(Icons.storefront_outlined),
                  title: 'Shop',
                ),
              ),
              PersistentTabConfig(
                screen: const SearchSkincareScreen(),
                item: ItemConfig(
                  icon: const Icon(Icons.search_rounded),
                  title: 'Search',
                ),
              ),
              PersistentTabConfig(
                screen: const ShopSettingsScreen(),
                item: ItemConfig(
                  icon: const Icon(Icons.tune_rounded),
                  title: 'Settings',
                ),
              ),
            ],
            navBarBuilder: (c) => _TTNavBar(navBarConfig: c),
          ),
        ),
      ),
    );
  }
}

class _TTNavBar extends StatelessWidget {
  final NavBarConfig navBarConfig;
  const _TTNavBar({required this.navBarConfig});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<LayoutConfigLogic>().dark;
    
    final activeColor = isDark ? TTColors.borderDark : TTColors.primary;
    final inactiveColor = isDark ? Colors.grey.shade600 : const Color(0xFFCBB6CF);
    final navBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: navBg,
        border: Border(top: BorderSide(color: isDark ? Colors.black45 : const Color(0xFFEFE8F2), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              navBarConfig.items.length,
              (i) => GestureDetector(
                onTap: () => navBarConfig.onItemSelected(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme(
                      data: IconThemeData(
                        color: navBarConfig.selectedIndex == i ? activeColor : inactiveColor,
                      ),
                      child: navBarConfig.items[i].icon,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      navBarConfig.items[i].title ?? '',
                      style: TTText.body(
                        size: 10,
                        weight: navBarConfig.selectedIndex == i ? FontWeight.w700 : FontWeight.w500,
                        color: navBarConfig.selectedIndex == i ? activeColor : inactiveColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// REUSABLE PRODUCT DISPLAY CARD (UPDATED WITH DARK CONFIGS)
// ─────────────────────────────────────────────────────────────
class TTProductCard extends StatelessWidget {
  final String name;
  final String brand;
  final String price;
  final String imageUrl;
  final VoidCallback onAddTap;

  const TTProductCard({
    super.key,
    required this.name,
    required this.brand,
    required this.price,
    required this.imageUrl,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<LayoutConfigLogic>().dark;

    final cardBg = isDark ? const Color(0xFF1A151D) : Colors.white;
    final textColor = isDark ? TTColors.textWhite : TTColors.textDark;
    final subTextColor = isDark ? TTColors.textMutedDark : TTColors.textMuted;
    final borderColor = isDark ? TTColors.borderDark.withOpacity(0.4) : TTColors.borderLight;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (c, e, s) => Container(color: Colors.grey.shade300),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            brand.toUpperCase(),
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: isDark ? TTColors.borderDark : TTColors.primaryLight, letterSpacing: 1),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            name,
            style: TTText.display(size: 15, weight: FontWeight.w700, color: textColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '\$$price',
            style: TTText.display(size: 14.5, weight: FontWeight.w800, color: textColor),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: isDark 
                      ? [const Color(0xFF8C5294), const Color(0xFF63326E)]
                      : [const Color(0xFFCE9FD7), const Color(0xFFAD8BC9)],
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: onAddTap,
                child: Text('ADD TO BAG', style: TTText.body(size: 10, weight: FontWeight.w800, color: Colors.white, spacing: 0.5)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}