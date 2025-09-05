import 'package:cloud_firestore/cloud_firestore.dart';

enum ExpenseCategory {
  food,
  entertainment,
  transportation,
  shopping,
  bills,
  health,
  travel,
  gifts,
  home,
  other,
}

enum ExpenseSplitType {
  equal,
  percentage,
  custom,
  onePerson,
}

class ExpenseModel {
  final String id;
  final String title;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final String coupleId;
  final String paidBy;
  final ExpenseSplitType splitType;
  final Map<String, double> splitDetails; // userId -> amount
  final DateTime date;
  final String? receiptUrl;
  final String? location;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.category,
    required this.coupleId,
    required this.paidBy,
    required this.splitType,
    required this.splitDetails,
    required this.date,
    this.receiptUrl,
    this.location,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.toString() == 'ExpenseCategory.${data['category']}',
        orElse: () => ExpenseCategory.other,
      ),
      coupleId: data['coupleId'] ?? '',
      paidBy: data['paidBy'] ?? '',
      splitType: ExpenseSplitType.values.firstWhere(
        (e) => e.toString() == 'ExpenseSplitType.${data['splitType']}',
        orElse: () => ExpenseSplitType.equal,
      ),
      splitDetails: Map<String, double>.from(data['splitDetails'] ?? {}),
      date: (data['date'] as Timestamp).toDate(),
      receiptUrl: data['receiptUrl'],
      location: data['location'],
      metadata: data['metadata'] ?? {},
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isDeleted: data['isDeleted'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'amount': amount,
      'category': category.toString().split('.').last,
      'coupleId': coupleId,
      'paidBy': paidBy,
      'splitType': splitType.toString().split('.').last,
      'splitDetails': splitDetails,
      'date': Timestamp.fromDate(date),
      'receiptUrl': receiptUrl,
      'location': location,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isDeleted': isDeleted,
    };
  }

  ExpenseModel copyWith({
    String? id,
    String? title,
    String? description,
    double? amount,
    ExpenseCategory? category,
    String? coupleId,
    String? paidBy,
    ExpenseSplitType? splitType,
    Map<String, double>? splitDetails,
    DateTime? date,
    String? receiptUrl,
    String? location,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      coupleId: coupleId ?? this.coupleId,
      paidBy: paidBy ?? this.paidBy,
      splitType: splitType ?? this.splitType,
      splitDetails: splitDetails ?? this.splitDetails,
      date: date ?? this.date,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      location: location ?? this.location,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  String get categoryEmoji {
    switch (category) {
      case ExpenseCategory.food:
        return '🍕';
      case ExpenseCategory.entertainment:
        return '🎬';
      case ExpenseCategory.transportation:
        return '🚗';
      case ExpenseCategory.shopping:
        return '🛍️';
      case ExpenseCategory.bills:
        return '📄';
      case ExpenseCategory.health:
        return '🏥';
      case ExpenseCategory.travel:
        return '✈️';
      case ExpenseCategory.gifts:
        return '🎁';
      case ExpenseCategory.home:
        return '🏠';
      case ExpenseCategory.other:
        return '💰';
    }
  }

  String get categoryText {
    switch (category) {
      case ExpenseCategory.food:
        return 'Food & Dining';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.transportation:
        return 'Transportation';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.bills:
        return 'Bills & Utilities';
      case ExpenseCategory.health:
        return 'Health & Medical';
      case ExpenseCategory.travel:
        return 'Travel';
      case ExpenseCategory.gifts:
        return 'Gifts';
      case ExpenseCategory.home:
        return 'Home & Living';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  bool get isThisMonth => DateTime.now().month == date.month && DateTime.now().year == date.year;
  bool get isThisWeek => DateTime.now().difference(date).inDays <= 7;
} 