import 'package:get/get.dart';
import 'package:smart_becho_customer/controllers/dashboard%20controller/customer_dashboard_controller.dart';

class DashboardBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
   
  }
}