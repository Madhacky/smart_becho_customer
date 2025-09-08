// screens/purchase_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smart_becho_customer/common/widgets/common_appbar.dart';
import 'package:smart_becho_customer/core/constants/static_constants.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';
import 'package:smart_becho_customer/models/cutomer_bill_response.dart';
import 'package:smart_becho_customer/routes/app_routes.dart';
import 'package:smart_becho_customer/views/dashboard/components/invoice_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class PurchaseDetailScreen extends StatelessWidget {
  const PurchaseDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>?;
    if (args == null || args['sale'] == null) {
      return const Scaffold(body: Center(child: Text('Sale not found')));
    }

    final Sale sale = args['sale'];
    final item = sale.items.first;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[_buildSliverAppBar()];
          },
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildProductHeader(item),
                const SizedBox(height: 20),
                _buildPriceBreakdown(sale),
                const SizedBox(height: 20),
                _buildOrderDetails(sale),
                const SizedBox(height: 20),
                _buildStoreInfo(sale),
                const SizedBox(height: 20),
                if (sale.items.length > 1) _buildAdditionalItems(sale),
                if (sale.items.length > 1) const SizedBox(height: 20),
                _buildPaymentInfo(sale),
                const SizedBox(height: 20),
                _buildActionButtons(sale),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return buildStyledSliverAppBar(
      title: "Purchase Details",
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
            onPressed: () {
              _shareInvoice();
            },
            icon: const Icon(Icons.share, color: Color(0xFF6B7280), size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildProductHeader(Item item) {
    // Get image URL based on brand and model
    String imageUrl = getCategoryImage(item.itemCategory);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Product Image
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFF8FAFC),
                  _getCompanyColor(item.company).withOpacity(0.05),
                ],
              ),
            ),
            child: cachedImage(
              imageUrl,
              fit: BoxFit.contain,
              borderRadius: BorderRadius.circular(20),
              placeholder: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF6366F1),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Loading...',
                      style: AppStyles.custom(
                        color: Colors.grey[600],
                        size: 10,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              error: Container(
                decoration: BoxDecoration(
                  color: _getCompanyColor(item.company).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.smartphone,
                      color: _getCompanyColor(item.company),
                      size: 50,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.company,
                      style: AppStyles.custom(
                        color: _getCompanyColor(item.company),
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Product Name and Model
          Text(
            '${item.company} ${item.model}',
            style: AppStyles.custom(
              size: 24,
              weight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // Category Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getCompanyColor(item.company).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _getCompanyColor(item.company).withOpacity(0.2),
              ),
            ),
            child: Text(
              item.itemCategory,
              style: AppStyles.custom(
                size: 12,
                color: _getCompanyColor(item.company),
                weight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Specifications
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSpecChip('${item.ram} RAM', Icons.memory),
              const SizedBox(width: 8),
              _buildSpecChip('${item.rom} Storage', Icons.storage),
              const SizedBox(width: 8),
              _buildSpecChip(item.color, Icons.palette),
            ],
          ),

          // IMEI Information
          if (item.imei != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'IMEI Number',
                          style: AppStyles.custom(
                            size: 11,
                            color: const Color(0xFF6B7280),
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.imei!,
                          style: AppStyles.custom(
                            size: 12,
                            color: const Color(0xFF111827),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Copy IMEI to clipboard
                      Get.snackbar(
                        'Copied',
                        'IMEI copied to clipboard',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: const Color(
                          0xFF10B981,
                        ).withOpacity(0.1),
                        colorText: const Color(0xFF10B981),
                        icon: const Icon(Icons.check, color: Color(0xFF10B981)),
                        duration: const Duration(seconds: 2),
                      );
                    },
                    icon: const Icon(
                      Icons.copy,
                      size: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF6B7280)),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppStyles.custom(
              size: 11,
              weight: FontWeight.w600,
              color: const Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown(Sale sale) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Price Breakdown',
                style: AppStyles.custom(
                  size: 18,
                  weight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPriceRow(
            'Base Amount',
            '₹${sale.amountWithoutGst.toStringAsFixed(2)}',
          ),
          _buildPriceRow(
            'GST (${sale.gstPercentage}%)',
            '₹${(sale.amountWithGst - sale.amountWithoutGst).toStringAsFixed(2)}',
          ),
          if (sale.extraCharges > 0)
            _buildPriceRow(
              'Extra Charges',
              '₹${sale.extraCharges.toStringAsFixed(2)}',
            ),
          if (sale.accessoriesCost > 0)
            _buildPriceRow(
              'Accessories',
              '₹${sale.accessoriesCost.toStringAsFixed(2)}',
            ),
          if (sale.repairCharges > 0)
            _buildPriceRow(
              'Repair Charges',
              '₹${sale.repairCharges.toStringAsFixed(2)}',
            ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            decoration: BoxDecoration(color: const Color(0xFFE5E7EB)),
          ),
          const SizedBox(height: 16),
          _buildPriceRow(
            'Subtotal',
            '₹${sale.totalAmount.toStringAsFixed(2)}',
            isSubtotal: true,
          ),
          if (sale.totalDiscount > 0)
            _buildPriceRow(
              'Discount',
              '-₹${sale.totalDiscount.toStringAsFixed(2)}',
              isDiscount: true,
            ),
          const SizedBox(height: 16),
          Container(
            height: 2,
            decoration: const BoxDecoration(color: Color(0xFF6366F1)),
          ),
          const SizedBox(height: 16),
          _buildPriceRow(
            'Total Payable',
            '₹${sale.totalPayableAmount.toStringAsFixed(2)}',
            isTotal: true,
          ),
          if (sale.paymentMode != 'FULL') ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6366F1).withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  _buildPriceRow(
                    'Down Payment',
                    '₹${sale.downPayment.toStringAsFixed(2)}',
                    isHighlight: true,
                  ),
                  const SizedBox(height: 8),
                  _buildPriceRow(
                    'Remaining Amount',
                    '₹${sale.remainingAmount.toStringAsFixed(2)}',
                    isPending: true,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    String amount, {
    bool isTotal = false,
    bool isSubtotal = false,
    bool isDiscount = false,
    bool isHighlight = false,
    bool isPending = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyles.custom(
              size:
                  isTotal
                      ? 16
                      : isSubtotal
                      ? 15
                      : 14,
              weight:
                  isTotal
                      ? FontWeight.w700
                      : isSubtotal
                      ? FontWeight.w600
                      : FontWeight.w500,
              color:
                  isDiscount
                      ? const Color(0xFF10B981)
                      : const Color(0xFF374151),
            ),
          ),
          Text(
            amount,
            style: AppStyles.custom(
              size:
                  isTotal
                      ? 18
                      : isSubtotal
                      ? 16
                      : 14,
              weight:
                  isTotal
                      ? FontWeight.w800
                      : isSubtotal
                      ? FontWeight.w700
                      : FontWeight.w600,
              color:
                  isDiscount
                      ? const Color(0xFF10B981)
                      : isPending
                      ? const Color(0xFFEF4444)
                      : isHighlight
                      ? const Color(0xFF6366F1)
                      : isTotal
                      ? const Color(0xFF10B981)
                      : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(Sale sale) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.list_alt,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Order Details',
                style: AppStyles.custom(
                  size: 18,
                  weight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildDetailRow('Invoice Number', sale.invoiceNumber, Icons.receipt),
          _buildDetailRow(
            'Order Date',
            sale.formattedSaleDate,
            Icons.calendar_today,
          ),
          _buildDetailRow('Payment Mode', sale.paymentMode, Icons.payment),
          _buildDetailRow(
            'Payment Method',
            sale.paymentMethod,
            Icons.credit_card,
          ),
          _buildDetailRow(
            'Order Status',
            sale.paymentStatus,
            Icons.info_outline,
            statusColor: _getStatusColor(sale.paymentStatus),
          ),
          if (sale.items.isNotEmpty)
            _buildDetailRow(
              'Quantity',
              '${sale.items.length} item${sale.items.length > 1 ? "s" : ""}',
              Icons.inventory,
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon, {
    Color? statusColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppStyles.custom(
                size: 14,
                color: const Color(0xFF6B7280),
                weight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding:
                statusColor != null
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                    : EdgeInsets.zero,
            decoration:
                statusColor != null
                    ? BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    )
                    : null,
            child: Text(
              value,
              style: AppStyles.custom(
                size: 14,
                weight: FontWeight.w600,
                color: statusColor ?? const Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreInfo(Sale sale) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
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
                child: const Icon(Icons.store, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale.shopName,
                      style: AppStyles.custom(
                        size: 18,
                        weight: FontWeight.w700,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Store ID: ${sale.shopId}',
                      style: AppStyles.custom(
                        size: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.verified,
                  size: 20,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Color(0xFF6B7280),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Authorized retailer with warranty support',
                    style: AppStyles.custom(
                      size: 12,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalItems(Sale sale) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.inventory_2,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Additional Items (${sale.items.length - 1})',
                style: AppStyles.custom(
                  size: 18,
                  weight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...sale.items
              .skip(1)
              .map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      // Item Image
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: _getCompanyColor(
                            item.company,
                          ).withOpacity(0.1),
                        ),
                        child: cachedImage(
                          getCategoryImage(item.itemCategory),
                          fit: BoxFit.contain,
                          borderRadius: BorderRadius.circular(8),
                          placeholder: Container(
                            decoration: BoxDecoration(
                              color: _getCompanyColor(
                                item.company,
                              ).withOpacity(0.1),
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
                              color: _getCompanyColor(
                                item.company,
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.smartphone,
                              color: _getCompanyColor(item.company),
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.company} ${item.model}',
                              style: AppStyles.custom(
                                weight: FontWeight.w600,
                                size: 14,
                                color: const Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.ram} • ${item.rom} • ${item.color}',
                              style: AppStyles.custom(
                                size: 12,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Qty: ${item.quantity}',
                          style: AppStyles.custom(
                            size: 12,
                            weight: FontWeight.w500,
                            color: const Color(0xFF374151),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfo(Sale sale) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Payment Information',
                style: AppStyles.custom(
                  size: 18,
                  weight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (sale.paymentMode == 'EMI') ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6366F1).withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule,
                        color: Color(0xFF6366F1),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'EMI Details',
                        style: AppStyles.custom(
                          weight: FontWeight.w600,
                          size: 16,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Remaining Amount',
                        style: AppStyles.custom(
                          size: 14,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      Text(
                        '₹${sale.remainingAmount.toStringAsFixed(2)}',
                        style: AppStyles.custom(
                          weight: FontWeight.w700,
                          color: const Color(0xFF6366F1),
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else if (sale.paymentMode == 'DUES') ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFEF4444).withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.pending,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pending Payment',
                        style: AppStyles.custom(
                          weight: FontWeight.w600,
                          size: 16,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Amount Due',
                        style: AppStyles.custom(
                          size: 14,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      Text(
                        '₹${sale.remainingAmount.toStringAsFixed(2)}',
                        style: AppStyles.custom(
                          weight: FontWeight.w700,
                          color: const Color(0xFFEF4444),
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Payment Completed',
                    style: AppStyles.custom(
                      weight: FontWeight.w600,
                      size: 16,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(Sale sale) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Primary Action - Download Invoice
          if (sale.invoiceUrlPath != null)
            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.3),
                      spreadRadius: 0,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () =>Get.toNamed(AppRoutes.invoiceScreen,arguments: sale),
                  // _downloadInvoice(sale.invoiceUrlPath!),
                  icon: const Icon(
                    Icons.download,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: Text(
                    'Download Invoice',
                    style: AppStyles.custom(
                      size: 16,
                      weight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Secondary Actions Row
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: OutlinedButton.icon(
                    onPressed: () => _contactSupport(sale),
                    icon: const Icon(
                      Icons.support_agent,
                      color: Color(0xFF6B7280),
                      size: 18,
                    ),
                    label: Text(
                      'Support',
                      style: AppStyles.custom(
                        color: const Color(0xFF6B7280),
                        size: 14,
                        weight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: OutlinedButton.icon(
                    onPressed: () => _reorderItem(sale),
                    icon: const Icon(
                      Icons.refresh,
                      color: Color(0xFF6B7280),
                      size: 18,
                    ),
                    label: Text(
                      'Reorder',
                      style: AppStyles.custom(
                        color: const Color(0xFF6B7280),
                        size: 14,
                        weight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Warranty/Service Button
          // SizedBox(
          //   width: double.infinity,
          //   child: Container(
          //     decoration: BoxDecoration(
          //       color: const Color(0xFF06B6D4).withOpacity(0.05),
          //       borderRadius: BorderRadius.circular(12),
          //       border: Border.all(color: const Color(0xFF06B6D4).withOpacity(0.2)),
          //     ),
          //     child: OutlinedButton.icon(
          //       onPressed: () => _showWarrantyInfo(sale),
          //       icon: const Icon(Icons.security, color: Color(0xFF06B6D4), size: 18),
          //       label: Text(
          //         'Warranty & Service',
          //         style: AppStyles.custom(
          //           color: const Color(0xFF06B6D4),
          //           size: 14,
          //           weight: FontWeight.w600,
          //         ),
          //       ),
          //       style: OutlinedButton.styleFrom(
          //         backgroundColor: Colors.transparent,
          //         padding: const EdgeInsets.symmetric(vertical: 14),
          //         shape: RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(12),
          //         ),
          //         side: BorderSide.none,
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  // Cached Image Helper Function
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

  String getCategoryImage(String category) {
    return categoryImageMap[category.toUpperCase()] ??
        'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=800&q=80'; // default
  }

  Color _getCompanyColor(String company) {
    switch (company.toLowerCase()) {
      case 'apple':
        return const Color(0xFF6366F1);
      case 'samsung':
        return const Color(0xFF8B5CF6);
      case 'google':
        return const Color(0xFF06B6D4);
      case 'nothing':
        return const Color(0xFF374151);
      case 'freedom 251':
        return const Color(0xFFEF4444);
      case 'xiaomi':
      case 'mi':
        return const Color(0xFFEF4444);
      case 'oneplus':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6366F1);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF10B981);
      case 'emi':
        return const Color(0xFF6366F1);
      case 'pending':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  void _downloadInvoice(String url) async {
    try {
      Get.snackbar(
        'Downloading',
        'Invoice download started...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF6366F1).withOpacity(0.1),
        colorText: const Color(0xFF6366F1),
        icon: const Icon(Icons.download, color: Color(0xFF6366F1)),
        duration: const Duration(seconds: 2),
      );

      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          'Error',
          'Could not download invoice. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
          colorText: const Color(0xFFEF4444),
          icon: const Icon(Icons.error, color: Color(0xFFEF4444)),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to download invoice: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
        colorText: const Color(0xFFEF4444),
        icon: const Icon(Icons.error, color: Color(0xFFEF4444)),
      );
    }
  }

  void _shareInvoice() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Share Invoice',
              style: AppStyles.custom(
                size: 18,
                weight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),
            _buildShareTile(
              Icons.message,
              'WhatsApp',
              const Color(0xFF10B981),
              () {
                Get.back();
                Get.snackbar('Share', 'Sharing via WhatsApp...');
              },
            ),
            _buildShareTile(Icons.email, 'Email', const Color(0xFF06B6D4), () {
              Get.back();
              Get.snackbar('Share', 'Sharing via Email...');
            }),
            _buildShareTile(
              Icons.share,
              'Other Apps',
              const Color(0xFF6B7280),
              () {
                Get.back();
                Get.snackbar('Share', 'Opening share menu...');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareTile(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: AppStyles.custom(
            size: 14,
            weight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Color(0xFF6B7280),
        ),
        onTap: onTap,
      ),
    );
  }

  void _contactSupport(Sale sale) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Contact Support',
              style: AppStyles.custom(
                size: 18,
                weight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Need help with invoice ${sale.invoiceNumber}?',
              style: AppStyles.custom(color: const Color(0xFF6B7280), size: 14),
            ),
            const SizedBox(height: 20),
            _buildSupportTile(
              Icons.phone,
              'Call Support',
              '+91 9799476698',
              const Color(0xFF10B981),
              () async {
                Get.back();
                final Uri phoneUri = Uri(scheme: 'tel', path: '+919799476698');
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri);
                } else {
                  Get.snackbar('Error', 'Could not launch phone app');
                }
              },
            ),
            _buildSupportTile(
              Icons.message,
              'WhatsApp Support',
              'Get instant help',
              const Color(0xFF10B981),
              () async {
                Get.back();
                final String message =
                    'Hi, I need help with my order ${sale.invoiceNumber}';
                final Uri whatsappUri = Uri.parse(
                  'https://wa.me/919799476698?text=${Uri.encodeComponent(message)}',
                );
                if (await canLaunchUrl(whatsappUri)) {
                  await launchUrl(
                    whatsappUri,
                    mode: LaunchMode.externalApplication,
                  );
                } else {
                  Get.snackbar('Error', 'WhatsApp not installed');
                }
              },
            ),
            _buildSupportTile(
              Icons.email,
              'Email Support',
              'MultipurposeAIML@gmail.com',
              const Color(0xFF06B6D4),
              () async {
                Get.back();
                final Uri emailUri = Uri(
                  scheme: 'mailto',
                  path: 'MultipurposeAIML@gmail.com',
                  queryParameters: {
                    'subject':
                        'Support Request - Invoice ${sale.invoiceNumber}',
                    'body':
                        'Hi,\n\nI need assistance with my order.\n\nInvoice: ${sale.invoiceNumber}\nOrder Date: ${sale.formattedSaleDate}\n\nPlease help me with:\n\n',
                  },
                );
                if (await canLaunchUrl(emailUri)) {
                  await launchUrl(emailUri);
                } else {
                  Get.snackbar('Error', 'Could not launch email app');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportTile(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: AppStyles.custom(
            size: 14,
            weight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppStyles.custom(size: 12, color: const Color(0xFF6B7280)),
        ),
        onTap: onTap,
      ),
    );
  }

  void _reorderItem(Sale sale) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.refresh, color: Color(0xFF6366F1)),
            ),
            const SizedBox(width: 12),
            Text(
              'Reorder Items',
              style: AppStyles.custom(
                size: 18,
                weight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Would you like to reorder the following items?',
              style: AppStyles.custom(size: 14, color: const Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children:
                    sale.items
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: cachedImage(
                                    getCategoryImage(item.itemCategory),

                                    fit: BoxFit.contain,
                                    borderRadius: BorderRadius.circular(6),
                                    placeholder: Container(
                                      decoration: BoxDecoration(
                                        color: _getCompanyColor(
                                          item.company,
                                        ).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.smartphone,
                                        color: _getCompanyColor(item.company),
                                        size: 16,
                                      ),
                                    ),
                                    error: Container(
                                      decoration: BoxDecoration(
                                        color: _getCompanyColor(
                                          item.company,
                                        ).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.smartphone,
                                        color: _getCompanyColor(item.company),
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '${item.company} ${item.model}',
                                    style: AppStyles.custom(
                                      size: 14,
                                      weight: FontWeight.w500,
                                      color: const Color(0xFF111827),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Total: ₹${sale.totalPayableAmount.toStringAsFixed(2)}',
              style: AppStyles.custom(
                weight: FontWeight.w700,
                size: 16,
                color: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: AppStyles.custom(
                color: const Color(0xFF6B7280),
                size: 14,
                weight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed: () {
                Get.back();
                Get.snackbar(
                  'Added to Cart',
                  '${sale.items.length} item${sale.items.length > 1 ? "s" : ""} added to cart',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: const Color(0xFF10B981).withOpacity(0.1),
                  colorText: const Color(0xFF10B981),
                  icon: const Icon(
                    Icons.shopping_cart,
                    color: Color(0xFF10B981),
                  ),
                  duration: const Duration(seconds: 3),
                  mainButton: TextButton(
                    onPressed: () {
                      Get.snackbar('Navigation', 'Opening cart...');
                    },
                    child: Text(
                      'View Cart',
                      style: AppStyles.custom(
                        color: const Color(0xFF10B981),
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
              ),
              child: const Text('Add to Cart'),
            ),
          ),
        ],
      ),
    );
  }
}
