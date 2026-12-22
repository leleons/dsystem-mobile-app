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
}
