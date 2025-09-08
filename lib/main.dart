import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/routes/app_pages.dart';
import 'routes/app_routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        builder: (context, child) {
        return GestureDetector(
          behavior:
              HitTestBehavior
                  .translucent, // Ensures taps register on empty space
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus(); // Dismiss keyboard
          },
          child: child!,
        );
      },
      title: 'SmartBecho Customer',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'SF Pro Display', // or your preferred font
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}