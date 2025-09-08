// controllers/dashboard_controller.dart
import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_becho_customer/controllers/auth%20controllers/login_controller.dart';
import 'package:smart_becho_customer/core/services/api_services.dart';
import 'package:smart_becho_customer/core/services/shareprefs_services.dart';
import 'package:smart_becho_customer/models/cutomer_bill_response.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';

class DashboardController extends GetxController {
  final ApiServices _apiServices = ApiServices();

  // Observable variables
  var isLoading = false.obs;
  var sales = <Sale>[].obs;
  var customerName = ''.obs;
  var customerPhone = ''.obs;

  // Latest purchases for carousel (top 5)
  var latestPurchases = <Sale>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCustomerSales();
  }

  Future<void> fetchCustomerSales() async {
    try {
      isLoading.value = true;

      // Get customer phone from secure storage or passed parameter
      String phone = await SharedPreferencesHelper.getPhoneNumber() ?? "";
      customerPhone.value = phone;

      final response = await _apiServices.requestGetForApi(
        url:
            "https://backend-production-91e4.up.railway.app/api/sales/by-phone",
        dictParameter: {"phone": phone.replaceAll(" ", "")},
        authToken: false,
      );

      if (response != null && response.statusCode == 200) {
        // Clear existing sales
        sales.clear();

        // Parse the response data
        if (response.data is List) {
          List<dynamic> salesData = response.data;

          for (var saleJson in salesData) {
            try {
              Sale sale = Sale.fromJson(saleJson);
              sales.add(sale);
            } catch (e) {
              log('Error parsing individual sale: $e');
            }
          }
          log("count : ${getCustomerShopCount()}");

          // Sort by sale date (most recent first)
          sales.sort((a, b) => b.saleDate.compareTo(a.saleDate));

          // Get latest 5 purchases for carousel
          latestPurchases.value = sales.take(5).toList();

          // Set customer name from first sale
          if (sales.isNotEmpty) {
            customerName.value = sales.first.customer.name!;
          }
        } else {
          log('Response data is not a List: ${response.data}');
          Get.snackbar(
            'Error',
            'Invalid data format received',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } else {
        log(
          'API Error: Status Code: ${response?.statusCode}, Data: ${response?.data}',
        );
        Get.snackbar(
          'Error',
          'Failed to fetch sales data',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      log('Exception in fetchCustomerSales: $e');
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Calculate total spent
  double get totalSpent {
    return sales.fold(0.0, (sum, sale) => sum + sale.totalPayableAmount);
  }

  // Get pending payments
  List<Sale> get pendingPayments {
    return sales
        .where(
          (sale) => sale.paymentMode == "DUES" || sale.paymentMode == "EMI",
        )
        .toList();
  }

  // Get total pending amount
  double get totalPendingAmount {
    return pendingPayments.fold(0.0, (sum, sale) => sum + sale.remainingAmount);
  }

  // Get paid sales
  List<Sale> get paidSales {
    return sales
        .where((sale) => sale.paid || sale.paymentMode == "FULL")
        .toList();
  }

  // Get sales from this month
  List<Sale> get thisMonthSales {
    final now = DateTime.now();
    return sales.where((sale) {
      return sale.saleDate.month == now.month && sale.saleDate.year == now.year;
    }).toList();
  }

  // Get this month's total amount
  double get thisMonthAmount {
    return thisMonthSales.fold(
      0.0,
      (sum, sale) => sum + sale.totalPayableAmount,
    );
  }

  // Get sales from today
  List<Sale> get todaySales {
    final today = DateTime.now();
    return sales.where((sale) {
      return sale.saleDate.day == today.day &&
          sale.saleDate.month == today.month &&
          sale.saleDate.year == today.year;
    }).toList();
  }

  // Get today's total amount
  double get todayAmount {
    return todaySales.fold(0.0, (sum, sale) => sum + sale.totalPayableAmount);
  }

  // Get sales statistics
  Map<String, dynamic> get salesStats {
    return {
      'totalSales': sales.length,
      'totalAmount': totalSpent,
      'paidSales': paidSales.length,
      'paidAmount': paidSales.fold(
        0.0,
        (sum, sale) => sum + sale.totalPayableAmount,
      ),
      'pendingSales': pendingPayments.length,
      'pendingAmount': totalPendingAmount,
      'thisMonthSales': thisMonthSales.length,
      'thisMonthAmount': thisMonthAmount,
      'todaySales': todaySales.length,
      'todayAmount': todayAmount,
    };
  }

  // Refresh data
  Future<void> refreshData() async {
    await fetchCustomerSales();
  }

  // Navigate to all purchases
  void viewAllPurchases() {
    Get.toNamed(AppRoutes.allPurchases, arguments: {'sales': sales});
  }

  // Navigate to purchase detail
  void viewPurchaseDetail(Sale sale) {
    Get.toNamed(AppRoutes.purchaseDetail, arguments: {'sale': sale});
  }

  // Filter sales by payment status
  List<Sale> getSalesByPaymentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return paidSales;
      case 'pending':
        return pendingPayments;
      case 'emi':
        return sales.where((sale) => sale.paymentMode == "EMI").toList();
      case 'dues':
        return sales.where((sale) => sale.paymentMode == "DUES").toList();
      default:
        return sales;
    }
  }

  // Search sales by customer name, invoice number, or item details
  List<Sale> searchSales(String query) {
    if (query.isEmpty) return sales;

    final searchLower = query.toLowerCase();
    return sales.where((sale) {
      final customerName = sale.customer.name!.toLowerCase();
      final invoiceNumber = sale.invoiceNumber.toLowerCase();
      final orderId = sale.id.toString();

      // Check customer name, invoice, and order ID
      bool matchesBasic =
          customerName.contains(searchLower) ||
          invoiceNumber.contains(searchLower) ||
          orderId.contains(searchLower);

      // Check items (company, model, category)
      bool matchesItems = sale.items.any(
        (item) =>
            item.company.toLowerCase().contains(searchLower) ||
            item.model.toLowerCase().contains(searchLower) ||
            item.itemCategory.toLowerCase().contains(searchLower),
      );

      return matchesBasic || matchesItems;
    }).toList();
  }

  // Get recent activity (last 7 days)
  List<Sale> get recentActivity {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return sales.where((sale) => sale.saleDate.isAfter(weekAgo)).toList();
  }


  //get no of shops
  bool getCustomerShopCount() {
    List<String> shopId = [];
    for (var numSale in sales) {
      shopId.add(numSale.shopId);
    }
    if (shopId.toSet().toList().length == 1) {
      return true;
    } else {
      return false;
    }
  }

  // Helper method to format currency
  String formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  // Helper method to get payment status color
  String getPaymentStatusColor(Sale sale) {
    if (sale.paid || sale.paymentMode == 'FULL') {
      return 'green';
    } else if (sale.paymentMode == 'EMI') {
      return 'blue';
    } else if (sale.paymentMode == 'DUES') {
      return 'orange';
    }
    return 'gray';
  }
}
