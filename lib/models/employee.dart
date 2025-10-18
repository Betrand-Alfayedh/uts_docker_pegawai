class Employee {
  int? id;
  String name;
  String role;
  String phone;
  String email;
  String department;
  String? createdAt;
  String? updatedAt;

  Employee({
    this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.email,
    required this.department,
    this.createdAt,
    this.updatedAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
    id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
    name: json['name'] ?? '',
    role: json['role'] ?? '',
    phone: json['phone'] ?? '',
    email: json['email'] ?? '',
    department: json['department'] ?? '',
    createdAt: json['created_at'],
    updatedAt: json['updated_at'],
  );

  Map<String, dynamic> toJson() {
    final map = {
      'name': name,
      'role': role,
      'phone': phone,
      'email': email,
      'department': department,
    };
    if (id != null) map['id'] = id.toString();
    return map;
  }
}
