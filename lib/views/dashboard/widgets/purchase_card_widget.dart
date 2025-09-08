// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:smart_becho_customer/models/cutomer_bill_response.dart';

// class PurchaseCard extends StatelessWidget {
//   final Sale sale;
//   final VoidCallback onTap;

//   const PurchaseCard({
//     Key? key,
//     required this.sale,
//     required this.onTap,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final item = sale.items.first;

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(20),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.85),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: Colors.grey.withOpacity(0.15),
//                   width: 1,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 15,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Top Row
//                   Row(
//                     children: [
//                       _buildIcon(item.company),
//                       const SizedBox(width: 14),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               '${item.company} ${item.model}',
//                               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.black87,
//                                   ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             const SizedBox(height: 4),
//                             Row(
//                               children: [
//                                 Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey[500]),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   sale.formattedSaleDate,
//                                   style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                                 ),
//                               ],
//                             ),
//                             Row(
//                               children: [
//                                 Icon(Icons.storefront_rounded, size: 14, color: Colors.grey[500]),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   sale.shopName,
//                                   style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       Icon(Icons.more_vert_rounded, color: Colors.grey[500]),
//                     ],
//                   ),

//                   const SizedBox(height: 14),

//                   // Price & Status
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         '₹ ${sale.totalPayableAmount.toStringAsFixed(0)}',
//                         style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                       ),
//                       _buildStatusChip(sale.paymentStatus),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildIcon(String company) {
//     final color = _getGradientColor(company);
//     return Container(
//       width: 54,
//       height: 54,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [color.withOpacity(0.15), color.withOpacity(0.9)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Icon(
//         Icons.smartphone_rounded,
//         color: color,
//         size: 28,
//       ),
//     );
//   }

//   Widget _buildStatusChip(String status) {
//     final color = _getStatusColor(status);
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         status.toUpperCase(),
//         style: TextStyle(
//           fontSize: 12,
//           fontWeight: FontWeight.w600,
//           color: color,
//           letterSpacing: 0.5,
//         ),
//       ),
//     );
//   }

//   Color _getGradientColor(String company) {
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
// }
