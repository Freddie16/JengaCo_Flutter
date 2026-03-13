class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        role: j['role'] ?? 'Homeowner',
      );
}

class Project {
  final String id;
  final String name;
  final String location;
  final double budget;
  final double spent;
  final String status;
  final String completionDate;
  final List<SpendingPoint> spendingHistory;

  Project({
    required this.id,
    required this.name,
    required this.location,
    required this.budget,
    required this.spent,
    required this.status,
    required this.completionDate,
    required this.spendingHistory,
  });

  double get remaining => budget - spent;
  double get progress => budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;

  factory Project.fromJson(Map<String, dynamic> j) => Project(
        id: j['_id'] ?? j['id'] ?? '',
        name: j['name'] ?? '',
        location: j['location'] ?? '',
        budget: (j['budget'] ?? 0).toDouble(),
        spent: (j['spent'] ?? 0).toDouble(),
        status: j['status'] ?? 'Planning',
        completionDate: j['completionDate'] ?? '',
        spendingHistory: (j['spendingHistory'] as List? ?? [])
            .map((s) => SpendingPoint.fromJson(s))
            .toList(),
      );
}

class SpendingPoint {
  final String month;
  final double budget;
  final double spent;

  SpendingPoint({required this.month, required this.budget, required this.spent});

  factory SpendingPoint.fromJson(Map<String, dynamic> j) => SpendingPoint(
        month: j['month'] ?? '',
        budget: (j['budget'] ?? 0).toDouble(),
        spent: (j['spent'] ?? 0).toDouble(),
      );
}

class MaterialLog {
  final String id;
  final String date;
  final String item;
  final double quantity;
  final String unit;
  final double cost;
  final bool verified;

  MaterialLog({
    required this.id,
    required this.date,
    required this.item,
    required this.quantity,
    required this.unit,
    required this.cost,
    required this.verified,
  });

  factory MaterialLog.fromJson(Map<String, dynamic> j) => MaterialLog(
        id: j['_id'] ?? j['id'] ?? '',
        date: j['date'] ?? '',
        item: j['item'] ?? '',
        quantity: (j['quantity'] ?? 0).toDouble(),
        unit: j['unit'] ?? 'Units',
        cost: (j['cost'] ?? 0).toDouble(),
        verified: j['verified'] ?? false,
      );
}

class Milestone {
  final String id;
  final String title;
  final String description;
  final double cost;
  final String status;

  Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.cost,
    required this.status,
  });

  factory Milestone.fromJson(Map<String, dynamic> j) => Milestone(
        id: j['_id'] ?? j['id'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        cost: (j['cost'] ?? 0).toDouble(),
        status: j['status'] ?? 'Pending',
      );
}

class Fundi {
  final String id;
  final String name;
  final String category;
  final double rating;
  final int reviews;
  final bool verified;
  final String avatar;
  final String phone;
  final String location;
  final String bio;

  Fundi({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.verified,
    required this.avatar,
    required this.phone,
    required this.location,
    required this.bio,
  });

  factory Fundi.fromJson(Map<String, dynamic> j) => Fundi(
        id: j['_id'] ?? j['id'] ?? '',
        name: j['name'] ?? '',
        category: j['category'] ?? '',
        rating: (j['rating'] ?? 0).toDouble(),
        reviews: (j['reviews'] ?? 0).toInt(),
        verified: j['verified'] ?? false,
        avatar: j['avatar'] ?? '',
        phone: j['phone'] ?? '',
        location: j['location'] ?? '',
        bio: j['bio'] ?? '',
      );
}

class Permit {
  final String id;
  final String name;
  final String status;
  final String agency;
  final String renewalDate;

  Permit({
    required this.id,
    required this.name,
    required this.status,
    required this.agency,
    required this.renewalDate,
  });

  factory Permit.fromJson(Map<String, dynamic> j) => Permit(
        id: j['_id'] ?? j['id'] ?? '',
        name: j['name'] ?? '',
        status: j['status'] ?? 'Pending',
        agency: j['agency'] ?? '',
        renewalDate: j['renewalDate'] ?? '',
      );
}

class Activity {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String iconColor;
  final String createdAt;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> j) => Activity(
        id: j['_id'] ?? '',
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        icon: j['icon'] ?? '',
        iconColor: j['iconColor'] ?? '',
        createdAt: j['createdAt'] ?? '',
      );
}
