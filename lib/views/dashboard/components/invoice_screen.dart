import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_becho_customer/core/services/pdf_downloader.dart';
import 'package:smart_becho_customer/core/theme/app_styles.dart';
import 'package:smart_becho_customer/models/cutomer_bill_response.dart';

class InvoiceScreen extends StatelessWidget {

   InvoiceScreen({super.key, });
  final Sale sale =Get.arguments;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Invoice',
          style: AppStyles.custom(
            color: Colors.black87,
            size: 20,
            weight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black87),
            onPressed: () => _shareInvoice(),
          ),
          IconButton(
            icon: const Icon(Icons.download, color: Colors.black87),
            onPressed: () => _downloadInvoice(context,sale.invoiceUrlPath,sale.shopName,sale.invoiceNumber),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInvoiceHeader(),
              _buildCompanyAndCustomerInfo(),
              _buildInvoiceDetails(),
              _buildItemsTable(),
              _buildTotalSection(),
              _buildPaymentTerms(),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceHeader() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black, width: 2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sale.shopName.toUpperCase(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  letterSpacing: 2,
                  overflow: TextOverflow.fade,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Electronics & Mobile Store',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 50,),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: sale.paid ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      sale.paid ? 'PAID' : 'UNPAID',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Shop ID: ${sale.shopId}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyAndCustomerInfo() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FROM:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  sale.shopName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Electronics & Mobile Store\nAuthorized Retailer\nGST Registered',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 40),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BILL TO:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  sale.customer.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${sale.customer.primaryPhone}\n${sale.customer.email}\n${sale.customer.primaryAddress}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceDetails() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('INVOICE NUMBER:', '#${sale.invoiceNumber}'),
                const SizedBox(height: 12),
                _buildDetailRow('INVOICE DATE:', sale.formattedSaleDate),
                const SizedBox(height: 12),
                _buildDetailRow('PAYMENT METHOD:', sale.paymentMethod),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('CUSTOMER ID:', '${sale.customer.id}'),
                const SizedBox(height: 12),
                _buildDetailRow('PAYMENT MODE:', sale.paymentMode),
                const SizedBox(height: 12),
                _buildDetailRow('STATUS:', sale.paymentStatus),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemsTable() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 5),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: const BoxDecoration(color: Colors.black87),
            child: Row(
              children: [
                const SizedBox(
                  width: 40,
                  child: Text(
                    '#',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Expanded(
                  flex: 3,
                  child: Text(
                    'DESCRIPTION',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(
                  width: 60,
                  child: Text(
                    'QTY',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(
                  width: 80,
                  child: Text(
                    'UNIT PRICE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(
                  width: 80,
                  child: Text(
                    'TOTAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),

          // Table Rows
          ...sale.items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final itemTotal = (item.sellingPrice ?? 0) * item.quantity;

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
                color: index.isEven ? Colors.grey[50] : Colors.white,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.company} ${item.model}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        if (item.color.isNotEmpty || item.ram.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              [
                                if (item.color.isNotEmpty) item.color,
                                if (item.ram.isNotEmpty && item.rom.isNotEmpty)
                                  '${item.ram}/${item.rom}',
                              ].join(' • '),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        if (item.imei != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'IMEI: ${item.imei}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      '₹${(item.sellingPrice ?? 0).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      '₹${itemTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildTotalSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          //  const Expanded(flex: 2, child: SizedBox()),
          Expanded(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black87, width: 1),
              ),
              child: Column(
                children: [
                  _buildTotalRow('SUBTOTAL:', sale.amountWithoutGst),
                  if (sale.accessoriesCost > 0)
                    _buildTotalRow('ACCESSORIES:', sale.accessoriesCost),
                  if (sale.repairCharges > 0)
                    _buildTotalRow('REPAIR CHARGES:', sale.repairCharges),
                  if (sale.extraCharges > 0)
                    _buildTotalRow('EXTRA CHARGES:', sale.extraCharges),
                  _buildTotalRow(
                    'GST (${sale.gstPercentage}%):',
                    sale.amountWithGst - sale.amountWithoutGst,
                  ),
                  if (sale.totalDiscount > 0)
                    _buildTotalRow(
                      'DISCOUNT:',
                      -sale.totalDiscount,
                      isDiscount: true,
                    ),
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.black87, width: 2),
                      ),
                      color: Colors.black87,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOTAL AMOUNT:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '₹${sale.totalPayableAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (sale.downPayment > 0) ...[
                    _buildTotalRow(
                      'PAID AMOUNT:',
                      sale.downPayment,
                      isPaid: true,
                    ),
                    if (sale.remainingAmount > 0)
                      _buildTotalRow(
                        'BALANCE DUE:',
                        sale.remainingAmount,
                        isDue: true,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    double amount, {
    bool isDiscount = false,
    bool isPaid = false,
    bool isDue = false,
  }) {
    Color bgColor = Colors.white;
    Color textColor = Colors.black87;

    if (isPaid) {
      bgColor = Colors.green[50]!;
      textColor = Colors.green[700]!;
    } else if (isDue) {
      bgColor = Colors.red[50]!;
      textColor = Colors.red[700]!;
    } else if (isDiscount) {
      textColor = Colors.green[700]!;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: const Border(
          bottom: BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          Text(
            '${isDiscount ? '-' : ''}₹${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTerms() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAYMENT INFORMATION:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Payment Mode: ${sale.paymentMode}',
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            'Payment Method: ${sale.paymentMethod}',
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
          if (sale.emi != null) ...[
            const SizedBox(height: 4),
            Text(
              'EMI Details: ${sale.emi}',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
          if (sale.due != null) ...[
            const SizedBox(height: 4),
            Text(
              'Due Amount: ${sale.due}',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
          if (sale.paymentRetriableDate != null) ...[
            const SizedBox(height: 4),
            Text(
              'Next Payment Date: ${sale.paymentRetriableDate}',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'TERMS & CONDITIONS:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '• All sales are final. No returns or exchanges without prior approval.\n'
            '• Warranty terms apply as per manufacturer specifications.\n'
            '• Payment is due within 30 days of invoice date unless otherwise agreed.\n'
            '• Late payment charges may apply for overdue amounts.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.black, width: 2)),
        color: Color.fromARGB(255, 250, 250, 250),
      ),
      child: Column(
        children: [
          const Text(
            'Thank you for your business!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'For any queries, please contact us at support@${sale.shopName.toLowerCase().replaceAll(' ', '')}.com',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Generated on ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} at ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _shareInvoice() {
    Get.snackbar(
      'Share Invoice',
      'Invoice shared successfully',
      backgroundColor: Colors.white,
      colorText: Colors.black87,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  void _downloadInvoice(BuildContext context, String url,String shopName,String invoiceNum) {
    downloadPdf(
      context,
      url,
      "${shopName}_${invoiceNum}_invoice",
    );
  }
}
