class AppRoutes {
  static const splash = "/splash";
  static const onboardPage = "/onboard-page";


  static const login = "/login";
  static const profile = "/profile";


  static const String dashboard = '/dashboard';
  static const String allPurchases = '/all-purchases';
  static const String purchaseDetail = '/purchase-detail';
  static const String invoiceScreen= '/invoice-screen';


  // Get all routes as a list for easy reference
  static List<String> get allRoutes => [
    splash,
    onboardPage,
    dashboard,
    allPurchases,
    purchaseDetail,
    
  ];
}
