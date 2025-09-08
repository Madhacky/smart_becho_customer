// // widgets/purchase_list_item.dart
// import 'package:flutter/material.dart';
// import 'package:smart_becho_customer/models/cutomer_bill_response.dart';

// class PurchaseListItem extends StatefulWidget {
//   final Sale sale;
//   final VoidCallback onTap;

//   const PurchaseListItem({
//     Key? key,
//     required this.sale,
//     required this.onTap,
//   }) : super(key: key);

//   @override
//   State<PurchaseListItem> createState() => _PurchaseListItemState();
// }

// class _PurchaseListItemState extends State<PurchaseListItem>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(milliseconds: 200),
//       vsync: this,
//     );
//     _scaleAnimation = Tween<double>(
//       begin: 1.0,
//       end: 0.98,
//     ).animate(CurvedAnimation(
//       parent: _controller,
//       curve: Curves.easeInOut,
//     ));
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final item = widget.sale.items.first;

//     return GestureDetector(
//       onTapDown: (_) => _controller.forward(),
//       onTapUp: (_) {
//         _controller.reverse();
//         widget.onTap();
//       },
//       onTapCancel: () => _controller.reverse(),
//       child: AnimatedBuilder(
//         animation: _scaleAnimation,
//         builder: (context, child) {
//           return Transform.scale(
//             scale: _scaleAnimation.value,
//             child: Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.08),
//                     blurRadius: 10,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//                 border: Border.all(
//                   color: Colors.grey.withOpacity(0.1),
//                   width: 1,
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       // Product Image/Icon
//                       Container(
//                         width: 60,
//                         height: 60,
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               _getCompanyColor(item.company).withOpacity(0.1),
//                               _getCompanyColor(item.company).withOpacity(0.2),
//                             ],
//                           ),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: Icon(
//                           Icons.smartphone,
//                           color: _getCompanyColor(item.company),
//                           size: 28,
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       // Product Details
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               '${item.company} ${item.model}',
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black87,
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               '${item.ram} RAM • ${item.rom} Storage',
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Row(
//                               children: [
//                                 Container(
//                                   width: 12,
//                                   height: 12,
//                                   decoration: BoxDecoration(
//                                     color: _getColorFromName(item.color),
//                                     borderRadius: BorderRadius.circular(6),
//                                     border: Border.all(
//                                       color: Colors.grey.withOpacity(0.3),
//                                       width: 1,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 6),
//                                 Text(
//                                   item.color,
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.grey[600],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       // Price and Status
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Text(
//                             '₹${widget.sale.totalPayableAmount.toStringAsFixed(0)}',
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 6,
//                             ),
//                             decoration: BoxDecoration(
//                               color: _getStatusColor(widget.sale.paymentStatus).withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: Text(
//                               widget.sale.paymentStatus,
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                                 color: _getStatusColor(widget.sale.paymentStatus),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   // Purchase Info
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.grey.withOpacity(0.05),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: _buildInfoItem(
//                             'Invoice',
//                             widget.sale.invoiceNumber,
//                             Icons.receipt,
//                           ),
//                         ),
//                         Container(
//                           width: 1,
//                           height: 30,
//                           color: Colors.grey.withOpacity(0.3),
//                         ),
//                         Expanded(
//                           child: _buildInfoItem(
//                             'Date',
//                             widget.sale.formattedSaleDate,
//                             Icons.calendar_today,
//                           ),
//                         ),
//                         Container(
//                           width: 1,
//                           height: 30,
//                           color: Colors.grey.withOpacity(0.3),
//                         ),
//                         Expanded(
//                           child: _buildInfoItem(
//                             'Store',
//                             widget.sale.shopName,
//                             Icons.store,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildInfoItem(String title, String value, IconData icon) {
//     return Column(
//       children: [
//         Icon(
//           icon,
//           size: 16,
//           color: Colors.grey[600],
//         ),
//         const SizedBox(height: 4),
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 10,
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//             color: Colors.black87,
//           ),
//           textAlign: TextAlign.center,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ],
//     );
//   }

//   Color _getCompanyColor(String company) {
//     switch (company.toLowerCase()) {
//       case 'apple':
//         return const Color(0xFF007AFF);
//       case 'samsung':
//         return const Color(0xFF1428A0);
//       case 'google':
//         return const Color(0xFF4285F4);
//       case 'nothing':
//         return const Color(0xFF000000);
//       case 'freedom 251':
//         return const Color(0xFFFF5722);
//       default:
//         return const Color(0xFF6A4C93);
//     }
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'paid':
//         return const Color(0xFF4CAF50);
//       case 'emi':
//         return const Color(0xFF2196F3);
//       case 'pending':
//         return const Color(0xFFFF9800);
//       default:
//         return const Color(0xFF757575);
//     }
//   }

//   Color _getColorFromName(String colorName) {
//     switch (colorName.toLowerCase()) {
//       case 'red':
//         return Colors.red;
//       case 'green':
//         return Colors.green;
//       case 'blue':
//         return Colors.blue;
//       case 'black':
//         return Colors.black87;
//       case 'white':
//         return Colors.grey[300]!;
//       default:
//         return Colors.grey;
//     }
//   }
// }