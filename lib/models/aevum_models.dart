import 'package:intl/intl.dart';

enum UserRole { customer, vendor, planner, admin }

const double kBudgetMin = 5000; // ₹5 K
const double kBudgetSliderMax = 50000000; // Slider top stop represents ₹5 Cr+ (uncapped)

const List<double> kBudgetSteps = [
  5000,
  10000,
  25000,
  50000,
  100000,
  250000,
  500000,
  1000000,
  2500000,
  5000000,
  10000000,
  25000000,
  50000000,
];

const List<String> kAllCategories = [
  'Decoration',
  'Photography',
  'Videography',
  'Catering',
  'Venues',
  'Cakes & Bakeries',
  'Sweets',
  'Florists',
  'DJ',
  'Sound & Lighting',
  'Stage Production',
  'Event Equipment',
  'Other Services',
];

const List<String> kDesignCategories = [
  'Decoration',
  'Stage',
  'Mandap',
  'Birthday',
  'Entrance & Gate',
  'Floral',
  'Lighting',
  'Table Setup',
  'Cake',
  'Invitation',
  'Other',
];

String formatINR(double amount) {
  final f = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  return f.format(amount);
}

String formatINRCompact(double amount) {
  if (amount >= 10000000) {
    final cr = amount / 10000000;
    return '₹${cr % 1 == 0 ? cr.toInt() : cr.toStringAsFixed(1)} Cr';
  }
  if (amount >= 100000) {
    final l = amount / 100000;
    return '₹${l % 1 == 0 ? l.toInt() : l.toStringAsFixed(1)} L';
  }
  if (amount >= 1000) {
    final k = amount / 1000;
    return '₹${k % 1 == 0 ? k.toInt() : k.toStringAsFixed(1)} K';
  }
  return formatINR(amount);
}

String formatBudgetCapLabel(double amount) {
  return amount >= kBudgetSliderMax ? '₹5 Cr+' : formatINRCompact(amount);
}

class Vendor {
  final String id;
  final String businessName;
  final String category;
  final String city;
  final String location;
  final String description;
  final bool verified;
  final double rating;
  final int reviewCount;
  final double startingPrice;
  final int feeRatePercent;
  final String contactPhone;
  final String contactEmail;
  final String approvalStatus; // 'approved' | 'pending' | 'rejected'
  final List<String> unavailableDates;

  const Vendor({
    required this.id,
    required this.businessName,
    required this.category,
    required this.city,
    required this.location,
    required this.description,
    required this.verified,
    required this.rating,
    required this.reviewCount,
    required this.startingPrice,
    required this.feeRatePercent,
    this.contactPhone = '+91 90000 00000',
    this.contactEmail = 'contact@aevumevents.sample',
    this.approvalStatus = 'approved',
    this.unavailableDates = const [],
  });

  Vendor copyWith({
    bool? verified,
    String? approvalStatus,
  }) {
    return Vendor(
      id: id,
      businessName: businessName,
      category: category,
      city: city,
      location: location,
      description: description,
      verified: verified ?? this.verified,
      rating: rating,
      reviewCount: reviewCount,
      startingPrice: startingPrice,
      feeRatePercent: feeRatePercent,
      contactPhone: contactPhone,
      contactEmail: contactEmail,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      unavailableDates: unavailableDates,
    );
  }
}

class DesignReferenceItem {
  final String id;
  final String title;
  final String category;
  final String localPath;
  final String instructions;
  final bool mandatory;

  const DesignReferenceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.localPath,
    required this.instructions,
    required this.mandatory,
  });
}

class CustomPackageDraft {
  final String id;
  final String title;
  final String eventType;
  final String eventDate;
  final String location;
  final int guestCount;
  final double totalBudget;
  final List<String> services;
  final String requirements;
  final List<DesignReferenceItem> designReferences;
  final String? targetVendorId;
  final String? targetVendorName;
  final bool sharedWithPlanner;
  final String status;

  const CustomPackageDraft({
    required this.id,
    required this.title,
    required this.eventType,
    required this.eventDate,
    required this.location,
    required this.guestCount,
    required this.totalBudget,
    required this.services,
    required this.requirements,
    required this.designReferences,
    this.targetVendorId,
    this.targetVendorName,
    this.sharedWithPlanner = true,
    this.status = 'quoted',
  });
}

class PromotionOffer {
  final String code;
  final String title;
  final String terms;
  final String validUntil;

  const PromotionOffer({
    required this.code,
    required this.title,
    required this.terms,
    required this.validUntil,
  });
}
