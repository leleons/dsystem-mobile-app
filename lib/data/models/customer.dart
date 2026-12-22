enum CustomerStatus { active, inactive, blocked }

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.tradeName,
    required this.document,
    required this.email,
    required this.phone,
    required this.city,
    required this.state,
    required this.segment,
    required this.status,
    required this.creditLimit,
    required this.openBalance,
    required this.since,
  });

  final String id;
  final String name;
  final String tradeName;
  final String document;
  final String email;
  final String phone;
  final String city;
  final String state;
  final String segment;
  final CustomerStatus status;
  final double creditLimit;
  final double openBalance;
  final DateTime since;

  String get initials {
    final parts = tradeName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get location => '$city/$state';

  Customer copyWith({
    String? name,
    String? tradeName,
    String? document,
    String? email,
    String? phone,
    String? city,
    String? state,
    String? segment,
    CustomerStatus? status,
    double? creditLimit,
    double? openBalance,
    DateTime? since,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      tradeName: tradeName ?? this.tradeName,
      document: document ?? this.document,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      state: state ?? this.state,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      creditLimit: creditLimit ?? this.creditLimit,
      openBalance: openBalance ?? this.openBalance,
      since: since ?? this.since,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'tradeName': tradeName,
    'document': document,
    'email': email,
    'phone': phone,
    'city': city,
    'state': state,
    'segment': segment,
    'status': status.name,
    'creditLimit': creditLimit,
    'openBalance': openBalance,
    'since': since.toIso8601String(),
  };

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      tradeName: json['tradeName'] as String,
      document: json['document'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      segment: json['segment'] as String,
      status: CustomerStatus.values.byName(json['status'] as String),
      creditLimit: (json['creditLimit'] as num).toDouble(),
      openBalance: (json['openBalance'] as num).toDouble(),
      since: DateTime.parse(json['since'] as String),
    );
  }
}
