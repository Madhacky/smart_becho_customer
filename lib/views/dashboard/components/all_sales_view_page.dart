// screens/all_purchases_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smart_becho_customer/common/widgets/common_appbar.dart';
import 'package:smart_becho_customer/core/constants/static_constants.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';
import 'package:smart_becho_customer/core/utils/cached_image_loader.dart';
import 'package:smart_becho_customer/models/cutomer_bill_response.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';
import 'package:smart_becho_customer/views/dashboard/widgets/purchase_item_list_widget.dart';

class AllPurchasesScreen extends StatefulWidget {
  const AllPurchasesScreen({Key? key}) : super(key: key);

  @override
  State<AllPurchasesScreen> createState() => _AllPurchasesScreenState();
}

class _AllPurchasesScreenState extends State<AllPurchasesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Sale> sales = [];
  List<Sale> allSales = [];

  List<Sale> paidSales = [];
  List<Sale> pendingSales = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Get sales data from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['sales'] != null) {
      allSales = List<Sale>.from(args['sales']);
      _filterSales();
    }
  }

  void _filterSales() {
    paidSales =
        allSales
            .where((sale) => sale.paid || sale.paymentMode == 'FULL')
            .toList();
    pendingSales =
        allSales
            .where(
              (sale) =>
                  !sale.paid &&
                  (sale.paymentMode == 'DUES' || sale.paymentMode == 'EMI'),
            )
            .toList();
  }

  List<Sale> _getFilteredSales(List<Sale> salesList) {
    if (_searchQuery.isEmpty) return salesList;

    return salesList.where((sale) {
      final customerName = sale.customer.name.toLowerCase();
      final orderId = sale.id.toString();
      final invoiceNumber = sale.invoiceNumber.toLowerCase();
      final searchLower = _searchQuery.toLowerCase();

      // Check customer name and order details
      bool matchesCustomer = customerName.contains(searchLower);
      bool matchesOrderId = orderId.contains(searchLower);
      bool matchesInvoice = invoiceNumber.contains(searchLower);

      // Check items (company, model, itemCategory)
      bool matchesItems = sale.items.any(
        (item) =>
            item.company.toLowerCase().contains(searchLower) ||
            item.model.toLowerCase().contains(searchLower) ||
            item.itemCategory.toLowerCase().contains(searchLower),
      );

      return matchesCustomer ||
          matchesOrderId ||
          matchesInvoice ||
          matchesItems;
    }).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              // Modern App Bar
              _buildSliverAppBar(),

              // Stats Section
              // SliverToBoxAdapter(child: _buildStatsSection()),

              // Search and Filter Section
              SliverToBoxAdapter(child: _buildSearchSection()),

              // Tab Bar
              SliverToBoxAdapter(child: _buildModernTabBar()),
            ];
          },
          body: _buildTabBarView(),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return buildStyledSliverAppBar(
      title: "All Purchases",
      isDark: false,
      action: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            onPressed: _showSortOptions,
            icon: const Icon(Icons.sort, color: Color(0xFF6B7280), size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    final totalAmount = allSales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalAmount,
    );
    final paidAmount = paidSales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalAmount,
    );
    final pendingAmount = pendingSales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalAmount,
    );

    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildStatCard(
            'Total Purchases',
            '${allSales.length}',
            '₹${totalAmount.toStringAsFixed(0)}',
            Icons.shopping_bag_outlined,
            const Color(0xFF6366F1),
            const Color(0xFFEDE9FE),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Paid Orders',
            '${paidSales.length}',
            '₹${paidAmount.toStringAsFixed(0)}',
            Icons.check_circle_outline,
            const Color(0xFF10B981),
            const Color(0xFFD1FAE5),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Pending Payments',
            '${pendingSales.length}',
            '₹${pendingAmount.toStringAsFixed(0)}',
            Icons.schedule_outlined,
            const Color(0xFFEF4444),
            const Color(0xFFFEE2E2),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'This Month',
            _getThisMonthCount().toString(),
            '₹${_getThisMonthAmount().toStringAsFixed(0)}',
            Icons.trending_up_outlined,
            const Color(0xFF06B6D4),
            const Color(0xFFCFFAFE),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
    String amount,
    IconData icon,
    Color iconColor,
    Color bgColor,
  ) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppStyles.custom(
                    size: 10,
                    color: const Color(0xFF6B7280),
                    weight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: AppStyles.custom(
              size: 20,
              weight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: AppStyles.custom(
              size: 11,
              color: iconColor,
              weight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF6366F1), size: 20),
                const SizedBox(width: 8),
                Text(
                  'Search Purchases',
                  style: AppStyles.custom(
                    size: 14,
                    weight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
                const Spacer(),
                if (_searchQuery.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_getFilteredSales(allSales).length} found',
                      style: AppStyles.custom(
                        color: Colors.white,
                        size: 9,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      _searchQuery.isNotEmpty
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFE5E7EB),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                style: AppStyles.custom(
                  size: 14,
                  color: const Color(0xFF111827),
                ),
                decoration: InputDecoration(
                  hintText:
                      'Search by customer, order ID, invoice, or product...',
                  hintStyle: AppStyles.custom(
                    color: const Color(0xFF9CA3AF),
                    size: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF6366F1),
                    size: 20,
                  ),
                  suffixIcon:
                      _searchQuery.isNotEmpty
                          ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(
                              Icons.clear,
                              color: Color(0xFF6366F1),
                              size: 18,
                            ),
                          )
                          : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernTabBar() {
    final filteredAllSales = _getFilteredSales(allSales);
    final filteredPaidSales = _getFilteredSales(paidSales);
    final filteredPendingSales = _getFilteredSales(pendingSales);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(8),
        child: TabBar(
          controller: _tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: const Color(0xFF6366F1),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFF6B7280),
          labelStyle: AppStyles.custom(weight: FontWeight.w600, size: 12),
          unselectedLabelStyle: AppStyles.custom(
            weight: FontWeight.w500,
            size: 12,
          ),
          dividerColor: Colors.white,
          tabs: [
            Tab(text: 'All (${filteredAllSales.length})'),
            Tab(text: 'Paid (${filteredPaidSales.length})'),
            Tab(text: 'Pending (${filteredPendingSales.length})'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBarView() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildPurchasesGrid(_getFilteredSales(allSales)),
          _buildPurchasesGrid(_getFilteredSales(paidSales)),
          _buildPurchasesGrid(_getFilteredSales(pendingSales)),
        ],
      ),
    );
  }

  Widget _buildPurchasesGrid(List<Sale> salesList) {
    if (salesList.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75, // Adjust this ratio as needed
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: salesList.length,
      itemBuilder: (context, index) {
        final sale = salesList[index];
        return Hero(
          tag: 'purchase_detail_${sale.id}',
          child: _buildCompactPurchaseCard(sale, index),
        );
      },
    );
  }

  Widget _buildCompactPurchaseCard(Sale sale, int index) {
    final bool isPaid = sale.paid || sale.paymentMode == 'FULL';
    final Color statusColor =
        isPaid ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final firstItem = sale.items.isNotEmpty ? sale.items.first : null;

    return InkWell(
      onTap: () => _navigateToDetail(sale),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section (Top)
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFFF8FAFC), Colors.grey[50]!],
                  ),
                ),
                child: Stack(
                  children: [
                    // Product Image
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: cachedImage(
                          getCategoryImage(firstItem?.itemCategory ?? 'SMARTPHONE'),
                          fit: BoxFit.contain,
                          borderRadius: BorderRadius.circular(8),
                          placeholder: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF6366F1),
                              ),
                            ),
                          ),
                          error: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.phone_android,
                                  size: 32,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  firstItem?.company ?? 'Device',
                                  style: AppStyles.custom(
                                    color: Colors.grey[600],
                                    size: 10,
                                    weight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Status Badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          isPaid ? 'PAID' : 'PENDING',
                          style: AppStyles.custom(
                            size: 9,
                            color: statusColor,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    // Items count badge (if multiple items)
                    if (sale.items.length > 1)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withOpacity(0.9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '+${sale.items.length - 1}',
                            style: AppStyles.custom(
                              size: 10,
                              color: Colors.white,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            // Details Section (Bottom)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order ID and Amount Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Order #${sale.id}',
                            style: AppStyles.custom(
                              size: 12,
                              weight: FontWeight.w700,
                              color: const Color(0xFF111827),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '₹${(sale.totalAmount / 1000).toStringAsFixed(0)}K',
                          style: AppStyles.custom(
                            size: 14,
                            weight: FontWeight.w800,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 3),
                    
                    

                    // Product Info
                    if (firstItem != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.phone_android,
                              size: 12,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${firstItem.company} ${firstItem.model}',
                                style: AppStyles.custom(
                                  size: 10,
                                  color: const Color(0xFF374151),
                                  weight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const Spacer(),

                    // Bottom Info Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 10,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              sale.formattedSaleDate,
                              style: AppStyles.custom(
                                size: 9,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                        if (!isPaid && sale.remainingAmount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Due: ₹${(sale.remainingAmount / 1000).toStringAsFixed(0)}K',
                              style: AppStyles.custom(
                                size: 8,
                                color: Colors.orange[700],
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    String message = 'No purchases found';
    String subtitle = 'No purchases match your search criteria';

    if (_searchQuery.isNotEmpty) {
      message = 'No results for "$_searchQuery"';
      subtitle = 'Try adjusting your search terms';
    }

    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _searchQuery.isNotEmpty
                  ? Icons.search_off
                  : Icons.shopping_bag_outlined,
              size: 60,
              color: const Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            message,
            style: AppStyles.custom(
              size: 16,
              color: const Color(0xFF6B7280),
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppStyles.custom(size: 13, color: const Color(0xFF9CA3AF)),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
              icon: const Icon(Icons.clear, size: 16),
              label: Text(
                'Clear Search',
                style: AppStyles.custom(size: 12, weight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _navigateToDetail(Sale sale) {
    Get.toNamed(AppRoutes.purchaseDetail, arguments: {'sale': sale});
  }

  void _showSortOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.sort, color: Color(0xFF6366F1)),
                const SizedBox(width: 8),
                Text(
                  'Sort Options',
                  style: AppStyles.custom(size: 16, weight: FontWeight.w700),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSortOption('Date (Newest First)', Icons.calendar_today, () {
              setState(() {
                allSales.sort((a, b) => b.saleDate.compareTo(a.saleDate));
                _filterSales();
              });
            }),
            _buildSortOption('Date (Oldest First)', Icons.calendar_today, () {
              setState(() {
                allSales.sort((a, b) => a.saleDate.compareTo(b.saleDate));
                _filterSales();
              });
            }),
            _buildSortOption('Amount (High to Low)', Icons.attach_money, () {
              setState(() {
                allSales.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
                _filterSales();
              });
            }),
            _buildSortOption('Amount (Low to High)', Icons.attach_money, () {
              setState(() {
                allSales.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
                _filterSales();
              });
            }),
            _buildSortOption('Customer Name (A-Z)', Icons.person, () {
              setState(() {
                allSales.sort(
                  (a, b) => a.customer.name.compareTo(b.customer.name),
                );
                _filterSales();
              });
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6366F1)),
      title: Text(
        title,
        style: AppStyles.custom(size: 14, weight: FontWeight.w500),
      ),
      onTap: () {
        onTap();
        Get.back();
        Get.showSnackbar(
          GetSnackBar(
            message: 'Sorted by $title',
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF6366F1),
            borderRadius: 8,
            margin: const EdgeInsets.all(16),
          ),
        );
      },
    );
  }


  // FIXED: Get this month count using DateTime
  int _getThisMonthCount() {
    final now = DateTime.now();
    return allSales.where((sale) {
      return sale.createdAt.month == now.month && 
             sale.createdAt.year == now.year;
    }).length;
  }

  // FIXED: Get this month amount using DateTime
  double _getThisMonthAmount() {
    final now = DateTime.now();
    return allSales
        .where((sale) {
          return sale.createdAt.month == now.month &&
                 sale.createdAt.year == now.year;
        })
        .fold<double>(0, (sum, sale) => sum + sale.totalAmount);
  }

 

}