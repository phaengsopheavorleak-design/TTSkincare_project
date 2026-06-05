// main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_logic.dart';
import 'layout_config_logic.dart';
import 'shop_parent_screen.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('=== FLUTTER ERROR ===');
      debugPrint(details.exceptionAsString());
      debugPrint(details.stack.toString());
    };
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LayoutConfigLogic()), // Fixed here!
          ChangeNotifierProvider(create: (_) => CartLogic()),
        ],
        child: const SkincareApp(),
      ),
    );
  }, (error, stack) {
    debugPrint('=== ZONE ERROR ===');
    debugPrint(error.toString());
    debugPrint(stack.toString());
  });
}

class SkincareApp extends StatelessWidget {
  const SkincareApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = context.watch<LayoutConfigLogic>();

    return MaterialApp(
      title: 'TT SkinCare',
      debugShowCheckedModeBanner: false,
      themeMode: config.dark ? ThemeMode.dark : ThemeMode.light,
      theme: ttSkinCareTheme(),
      darkTheme: ttSkinCareTheme(), 
      home: const ShopParentScreen(),
    );
  }
}