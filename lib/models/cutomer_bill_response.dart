// models/customer_model.dart
class Customer {
  final int id;
  final String name;
  final String email;
  final String primaryPhone;
  final String primaryAddress;
  final String shopId;
  final String profilePhotoUrl;
  final String location;
  final List<String> alternatePhones;
  final List<String> addresses;
  final List<String> documents;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.primaryPhone,
    required this.primaryAddress,
    required this.shopId,
    required this.profilePhotoUrl,
    required this.location,
    required this.alternatePhones,
    required this.addresses,
    required this.documents,
    required this.createdAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      primaryPhone: json['primaryPhone'] ?? '',
      primaryAddress: json['primaryAddress'] ?? '',
      shopId: json['shopId'] ?? '',
      profilePhotoUrl: json['profilePhotoUrl'] ?? '',
      location: json['location'] ?? '',
      alternatePhones: List<String>.from(json['alternatePhones'] ?? []),
      addresses: List<String>.from(json['addresses'] ?? []),
      documents: List<String>.from(json['documents'] ?? []),
      createdAt: _parseDate(json['createdAt']),
    );
  }
  factory Customer.empty() => Customer(
  id: 0,
  name: "Unknown",
  email: "",
  primaryPhone: "",
  primaryAddress: "",
  shopId: "",
  profilePhotoUrl: "",
  location: "",
  alternatePhones: [],
  addresses: [],
  documents: [],
  createdAt: DateTime.now(),
);

}

// models/item_model.dart
class Item {
  final int id;
  final String itemCategory;
  final String model;
  final String color;
  final String ram;
  final String rom;
  final String imei;
  final int quantity;
  final String company;
  final double sellingPrice;
  final bool accessoryIncluded;

  Item({
    required this.id,
    required this.itemCategory,
    required this.model,
    required this.color,
    required this.ram,
    required this.rom,
    required this.imei,
    required this.quantity,
    required this.company,
    required this.sellingPrice,
    required this.accessoryIncluded,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] ?? 0,
      itemCategory: json['itemCategory'] ?? '',
      model: json['model'] ?? '',
      color: json['color'] ?? '',
      ram: json['ram'] ?? '',
      rom: json['rom'] ?? '',
      imei: json['imei'] ?? '',
      quantity: json['quantity'] ?? 0,
      company: json['company'] ?? '',
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
      accessoryIncluded: json['accessoryIncluded'] ?? false,
    );
  }
}

// models/sale_model.dart
class Sale {
  final int id;
  final Customer customer;
  final String paymentMode;
  final String paymentMethod;
  final String shopId;
  final String shopName;
  final String invoiceNumber;
  final DateTime saleDate;
  final List<Item> items;
  final double gstPercentage;
  final double amountWithGst;
  final double amountWithoutGst;
  final double extraCharges;
  final double accessoriesCost;
  final double repairCharges;
  final double totalAmount;
  final double totalDiscount;
  final double totalPayableAmount;
  final double downPayment;
  final String invoicePdf;
  final String invoiceUrlPath;
  final String emi;
  final String due;
  final String paymentRetriableDate;
  final DateTime createdAt;
  final bool paid;

  Sale({
    required this.id,
    required this.customer,
    required this.paymentMode,
    required this.paymentMethod,
    required this.shopId,
    required this.shopName,
    required this.invoiceNumber,
    required this.saleDate,
    required this.items,
    required this.gstPercentage,
    required this.amountWithGst,
    required this.amountWithoutGst,
    required this.extraCharges,
    required this.accessoriesCost,
    required this.repairCharges,
    required this.totalAmount,
    required this.totalDiscount,
    required this.totalPayableAmount,
    required this.downPayment,
    required this.invoicePdf,
    required this.invoiceUrlPath,
    required this.emi,
    required this.due,
    required this.paymentRetriableDate,
    required this.createdAt,
    required this.paid,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'] ?? 0,
      customer: json['customer'] != null
          ? Customer.fromJson(json['customer'])
          : Customer.fromJson({}),
      paymentMode: json['paymentMode'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      shopId: json['shopId'] ?? '',
      shopName: json['shopName'] ?? '',
      invoiceNumber: json['invoiceNumber'] ?? '',
      saleDate: _parseDate(json['saleDate']),
      items: (json['items'] as List? ?? [])
          .map((item) => Item.fromJson(item))
          .toList(),
      gstPercentage: (json['gstPercentage'] ?? 0).toDouble(),
      amountWithGst: (json['amountWithGst'] ?? 0).toDouble(),
      amountWithoutGst: (json['amountWithoutGst'] ?? 0).toDouble(),
      extraCharges: (json['extraCharges'] ?? 0).toDouble(),
      accessoriesCost: (json['accessoriesCost'] ?? 0).toDouble(),
      repairCharges: (json['repairCharges'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      totalDiscount: (json['totalDiscount'] ?? 0).toDouble(),
      totalPayableAmount: (json['totalPayableAmount'] ?? 0).toDouble(),
      downPayment: (json['downPayment'] ?? 0).toDouble(),
      invoicePdf: json['invoicePdf'] ?? '',
      invoiceUrlPath: json['invoiceUrlPath'] ?? '',
      emi: json['emi'] ?? '',
      due: json['due'] ?? '',
      paymentRetriableDate: json['paymentRetriableDate'] ?? '',
      createdAt: _parseDate(json['createdAt']),
      paid: json['paid'] ?? false,
    );
  }

  // Helper method to get formatted date
  String get formattedSaleDate {
    return "${saleDate.day}/${saleDate.month}/${saleDate.year}";
  }

  // Helper method to get payment status
  String get paymentStatus {
    if (paid) return "Paid";
    if (paymentMode == "FULL") return "Paid";
    if (paymentMode == "EMI") return "EMI";
    if (paymentMode == "DUES") return "Pending";
    return "Unknown";
  }

  // Helper method to get remaining amount
  double get remainingAmount {
    return totalPayableAmount - downPayment;
  }
}

// Common date parsing helper
DateTime _parseDate(dynamic dateValue) {
  if (dateValue == null) return DateTime.now();
  try {
    return DateTime.parse(dateValue.toString());
  } catch (_) {
    return DateTime.now();
  }
}
