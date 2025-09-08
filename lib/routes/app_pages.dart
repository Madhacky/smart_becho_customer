import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:smart_becho_customer/bindings/dashboard/dashboard_binding.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';
import 'package:smart_becho_customer/views/auth/login/login.dart';
import 'package:smart_becho_customer/views/dashboard/components/all_sales_view_page.dart';
import 'package:smart_becho_customer/views/dashboard/components/invoice_screen.dart';
import 'package:smart_becho_customer/views/dashboard/components/purchase_detail_page.dart';
import 'package:smart_becho_customer/views/dashboard/customer_dashboard.dart';
import 'package:smart_becho_customer/views/profile/profile.dart';
import 'package:smart_becho_customer/views/splash/landing_screen.dart';
import 'package:smart_becho_customer/views/splash/splash_screen.dart';

class AppPages {
  static const String initial = AppRoutes.dashboard;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
        GetPage(
      name: AppRoutes.onboardPage,
      page: () => const LandingPageScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
     GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
        GetPage(
      name: AppRoutes.profile,
      page: () =>  CustomerProfileScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const CustomerDashboardScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
      binding: DashboardBinding()
    ),
    GetPage(
      name: AppRoutes.allPurchases,
      page: () => const AllPurchasesScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.purchaseDetail,
      page: () => const PurchaseDetailScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
        GetPage(
      name: AppRoutes.invoiceScreen,
      page: () =>  InvoiceScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
