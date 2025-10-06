class Company {
  final int? id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String sector;
  final String siret;
  final int headcount;
  final String? website;

  Company({
    this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    required this.sector,
    required this.siret,
    required this.headcount,
    this.website,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'],
      name: json['name'] ?? 'N/A',
      address: json['address'] ?? 'N/A',
      phone: json['phone'] ?? 'N/A',
      email: json['email'] ?? 'N/A',
      sector: json['sector'] ?? 'N/A',
      siret: json['siret'] ?? 'N/A',
      headcount: json['headcount'] ?? 0,
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'sector': sector,
      'siret': siret,
      'headcount': headcount,
      'website': website,
    };
  }
}
