class Session {
  const Session({
    required this.email,
    required this.companyId,
    required this.companyName,
  });

  final String email;
  final String companyId;
  final String companyName;

  Map<String, dynamic> toJson() => {
    'email': email,
    'companyId': companyId,
    'companyName': companyName,
  };

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      email: json['email'] as String,
      companyId: json['companyId'] as String,
      companyName: json['companyName'] as String? ?? json['companyId'] as String,
    );
  }
}
