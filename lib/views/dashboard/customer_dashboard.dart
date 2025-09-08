// screens/customer_dashboard_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smart_becho_customer/controllers/dashboard%20controller/customer_dashboard_controller.dart';
import 'package:smart_becho_customer/core/constants/static_constants.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';
import 'package:smart_becho_customer/core/utils/sliding_text.dart';
import 'package:smart_becho_customer/models/cutomer_bill_response.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';
import 'package:smart_becho_customer/views/dashboard/widgets/animated_counter_widget.dart';
import 'package:smart_becho_customer/views/dashboard/widgets/purchase_card_widget.dart';
import 'package:smart_becho_customer/views/dashboard/widgets/quick_action_widget.dart';

class CustomerDashboardScreen extends StatelessWidget {
  const CustomerDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.find<DashboardController>();

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
              stops: [0.0, 0.4],
            ),
          ),
          child: SafeArea(
            child: Obx(
              () =>
                  controller.isLoading.value
                      ? Center(
                        child: CircularProgressIndicator(
                          color: const Color(0xFF6366F1),
                          strokeWidth: 3,
                        ),
                      )
                      : RefreshIndicator(
                        onRefresh: controller.refreshData,
                        color: const Color(0xFF6366F1),
                        backgroundColor: Colors.white,
                        child: CustomScrollView(
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            // Custom App Bar
                            _buildCustomAppBar(controller),
                            //shop name
                            SliverToBoxAdapter(
                              child:
                                  controller.getCustomerShopCount()
                                      ? slidingShopName(controller)
                                      : SizedBox(),
                            ),

                            // CIBIL Score Card
                            SliverToBoxAdapter(child: _buildCibilCard()),

                            // // Stats Cards
                            // SliverToBoxAdapter(child: _buildStatsCards(controller)),

                            // Latest Purchases Section
                            SliverToBoxAdapter(
                              child: _buildLatestPurchasesSection(controller),
                            ),

                            // Quick Actions
                            SliverToBoxAdapter(child: _buildQuickActions()),

                            // Exclusive Offers
                            SliverToBoxAdapter(child: _buildExclusiveOffers()),
                          ],
                        ),
                      ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(DashboardController controller) {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      automaticallyImplyLeading: false,
      pinned: true,
      backgroundColor: const Color(0xFFF8FAFC),
      elevation: 0,
      centerTitle: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
              stops: [0.0, 0.4],
            ),
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Obx(
          () => Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('👋', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back , ',
                    style: AppStyles.custom(
                      color: const Color(0xFF6B7280),
                      size: 12,
                      weight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    controller.customerName.value,
                    style: AppStyles.custom(
                      color: const Color(0xFF111827),
                      size: 14,
                      weight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.person_outline,
              color: Color(0xFF6B7280),
              size: 22,
            ),
            onPressed: () {
              Get.toNamed(
                AppRoutes.profile,
                arguments:
                    controller.sales.isNotEmpty
                        ? controller.sales[0].customer
                        : null,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget slidingShopName(DashboardController controller) {
    return SizedBox(
      height: 17,
      child: MarqueeText(
        text: controller.sales[0].shopName,
        style: AppStyles.custom(
          color: const Color(0xFF111827),
          size: 14,
          weight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        duration: const Duration(seconds: 8), // Adjust speed
      ),
    );
  }

  Widget _buildCibilCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFB347), Color(0xFFFF8C42)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8C42).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.credit_score,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Check your CIBIL score',
                  style: AppStyles.custom(
                    color: Colors.white,
                    size: 18,
                    weight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Get instant credit report & improve your score',
                  style: AppStyles.custom(
                    color: Colors.white.withOpacity(0.9),
                    size: 14,
                    weight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(DashboardController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Total Spent',
              '₹${controller.totalSpent.toStringAsFixed(0)}',
              Icons.account_balance_wallet_outlined,
              const Color(0xFF10B981),
              const Color(0xFFD1FAE5),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Purchases',
              '${controller.sales.length}',
              Icons.shopping_bag_outlined,
              const Color(0xFF3B82F6),
              const Color(0xFFDBEAFE),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Pending',
              '₹${controller.totalPendingAmount.toStringAsFixed(0)}',
              Icons.schedule_outlined,
              const Color(0xFFEF4444),
              const Color(0xFFFEE2E2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppStyles.custom(
              color: const Color(0xFF6B7280),
              size: 11,
              weight: FontWeight.w500,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedCounter(
            value: value,
            style: AppStyles.custom(
              color: const Color(0xFF111827),
              size: 16,
              weight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestPurchasesSection(DashboardController controller) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Purchases',
                style: AppStyles.custom(
                  color: const Color(0xFF111827),
                  size: 22,
                  weight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              GestureDetector(
                onTap: controller.viewAllPurchases,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: AppStyles.custom(
                          color: Colors.white,
                          size: 12,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildPurchaseCarousel(controller),
      ],
    );
  }

  Widget _buildPurchaseCarousel(DashboardController controller) {
    return Obx(
      () =>
          controller.latestPurchases.isEmpty
              ? Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF3F4F6), width: 1),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 36,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No purchases yet',
                      style: AppStyles.custom(
                        color: const Color(0xFF6B7280),
                        size: 13,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your purchase history will appear here',
                      style: AppStyles.custom(
                        color: const Color(0xFF9CA3AF),
                        size: 11,
                        weight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              )
              : CarouselSlider.builder(
                itemCount: controller.latestPurchases.length,
                options: CarouselOptions(
                  height: 140, // Reduced from 220
                  viewportFraction: 0.92, // Increased to show more content
                  enlargeCenterPage: false,
                  enableInfiniteScroll: false,
                  autoPlay: controller.latestPurchases.length > 1,
                  autoPlayInterval: const Duration(seconds: 5),
                  scrollDirection: Axis.horizontal,
                ),
                itemBuilder: (context, index, realIndex) {
                  final sale = controller.latestPurchases[index];
                  return Hero(
                    tag: 'purchase_${sale.id}',
                    child: _buildPurchaseCard(sale, controller),
                  );
                },
              ),
    );
  }

  Widget _buildPurchaseCard(Sale sale, DashboardController controller) {
    final firstItem = sale.items.isNotEmpty ? sale.items.first : null;

    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => controller.viewPurchaseDetail(sale),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              // Image Section (Left - More compact)
              Container(
                width: 140, // Fixed width instead of flex
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFFF8FAFC), Colors.grey[100]!],
                  ),
                ),
                child: Stack(
                  children: [
                    // Product Image
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(12), // Reduced padding
                        child: cachedImage(
                          getCategoryImage(
                            firstItem?.itemCategory ?? 'SMARTPHONE',
                          ),
                          fit: BoxFit.fill,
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
                                  size: 24, // Reduced icon size
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  firstItem?.company ?? 'Device',
                                  style: AppStyles.custom(
                                    color: Colors.grey[600],
                                    size: 9,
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
                    // Brand Badge - Smaller
                    if (firstItem?.company != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            firstItem!.company,
                            style: AppStyles.custom(
                              color: const Color(0xFF374151),
                              size: 8,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Details Section (Right)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12), // Reduced padding
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Invoice Number - Smaller
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF6366F1,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'INV ${sale.invoiceNumber}',
                                  style: AppStyles.custom(
                                    color: const Color(0xFF6366F1),
                                    size: 9,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Spacer(),
                              Text(
                                sale.formattedSaleDate,
                                style: AppStyles.custom(
                                  color: const Color(0xFF9CA3AF),
                                  size: 9,
                                  weight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Product Name - More compact
                          Text(
                            firstItem != null
                                ? '${firstItem.company} ${firstItem.model}'
                                : 'Multiple Items',
                            style: AppStyles.custom(
                              color: const Color(0xFF111827),
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),

                          // Product Details - Inline
                          if (firstItem != null &&
                              (firstItem.ram.isNotEmpty ||
                                  firstItem.color.isNotEmpty)) ...[
                            const SizedBox(height: 4),
                            Text(
                              [
                                if (firstItem.ram.isNotEmpty &&
                                    firstItem.rom.isNotEmpty)
                                  '${firstItem.ram}/${firstItem.rom}',
                                if (firstItem.color.isNotEmpty) firstItem.color,
                              ].join(' • '),
                              style: AppStyles.custom(
                                color: const Color(0xFF6B7280),
                                size: 9,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Amount and Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '₹${sale.totalPayableAmount.toStringAsFixed(0)}',
                                style: AppStyles.custom(
                                  color: const Color(0xFF111827),
                                  size: 14,
                                  weight: FontWeight.w800,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      sale.paid
                                          ? const Color(
                                            0xFF10B981,
                                          ).withOpacity(0.1)
                                          : const Color(
                                            0xFFEF4444,
                                          ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  sale.paymentStatus,
                                  style: AppStyles.custom(
                                    color:
                                        sale.paid
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFEF4444),
                                    size: 9,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }

  // Cached Image Helper
  Widget cachedImage(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
    Widget? placeholder,
    Widget? error,
  }) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder:
            (_, __) =>
                placeholder ?? const Center(child: CircularProgressIndicator()),
        errorWidget:
            (_, __, ___) =>
                error ?? const Center(child: Icon(Icons.broken_image)),
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {
        'title': 'Purchases',
        'icon': Icons.shopping_bag_outlined,
        'color': const Color(0xFF3B82F6),
        'bg': const Color(0xFFDBEAFE),
      },
      {
        'title': 'Book Repair',
        'icon': Icons.build_outlined,
        'color': const Color(0xFF10B981),
        'bg': const Color(0xFFD1FAE5),
      },
      {
        'title': 'Spin & Win',
        'icon': Icons.casino_outlined,
        'color': const Color(0xFFFF8C42),
        'bg': const Color(0xFFFED7AA),
      },
      {
        'title': 'CIBIL Score',
        'icon': Icons.credit_score_outlined,
        'color': const Color(0xFF8B5CF6),
        'bg': const Color(0xFFEDE9FE),
      },
      {
        'title': 'Loan',
        'icon': Icons.account_balance_outlined,
        'color': const Color(0xFF06B6D4),
        'bg': const Color(0xFFCFFAFE),
      },
      {
        'title': 'EMI',
        'icon': Icons.schedule_outlined,
        'color': const Color(0xFFEF4444),
        'bg': const Color(0xFFFEE2E2),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Text(
            'Quick Actions',
            style: AppStyles.custom(
              color: const Color(0xFF111827),
              size: 20,
              weight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.0,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              final action = actions[index];
              return _buildQuickActionCard(
                title: action['title'] as String,
                icon: action['icon'] as IconData,
                iconColor: action['color'] as Color,
                backgroundColor: action['bg'] as Color,
                onTap: () {
                  Get.snackbar(
                    'Action',
                    '${action['title']} tapped!',
                    backgroundColor: Colors.white,
                    colorText: const Color(0xFF111827),
                    snackPosition: SnackPosition.TOP,
                    margin: const EdgeInsets.all(16),
                    borderRadius: 12,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: AppStyles.custom(
                  color: const Color(0xFF374151),
                  size: 11,
                  weight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExclusiveOffers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Text(
            'Exclusive Offers',
            style: AppStyles.custom(
              color: const Color(0xFF111827),
              size: 20,
              weight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          height: 140,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF8C42), Color(0xFFFFB347)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8C42).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 24,
                top: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ONLINE',
                      style: AppStyles.custom(
                        color: Colors.white,
                        size: 22,
                        weight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      'SHOPPING',
                      style: AppStyles.custom(
                        color: Colors.white,
                        size: 18,
                        weight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Get 20% OFF',
                        style: AppStyles.custom(
                          color: Colors.white,
                          size: 12,
                          weight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(80),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 70,
                    color: Colors.white38,
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
