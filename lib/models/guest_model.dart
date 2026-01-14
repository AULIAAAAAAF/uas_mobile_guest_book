class Guest {
  String? id;
  String name;
  String email;
  String phone;
  String address;
  String purpose;
  DateTime visitDate;
  DateTime createdAt;
  String? userId;
  bool isVip; // Tambahkan field isVip
  String? notes; // Tambahkan field notes opsional

  Guest({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.purpose,
    required this.visitDate,
    required this.createdAt,
    this.userId,
    this.isVip = false, // Default false
    this.notes,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      purpose: json['purpose'],
      visitDate: DateTime.parse(json['visit_date']),
      createdAt: DateTime.parse(json['created_at']),
      userId: json['user_id'],
      isVip: json['is_vip'] ?? false,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'purpose': purpose,
      'visit_date': visitDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'is_vip': isVip,
    };
    
    // Hanya tambahkan id jika tidak null
    if (id != null && id!.isNotEmpty) {
      map['id'] = id;
    }
    
    // Hanya tambahkan user_id jika tidak null
    if (userId != null && userId!.isNotEmpty) {
      map['user_id'] = userId;
    }
    
    // Hanya tambahkan notes jika tidak null
    if (notes != null && notes!.isNotEmpty) {
      map['notes'] = notes;
    }
    
    return map;
  }

  @override
  String toString() {
    return 'Guest{id: $id, name: $name, email: $email, isVip: $isVip}';
  }
}