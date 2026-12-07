class Contact {
  final String name;
  final String surname;
  final String phone;
  final DateTime? createdAt;
  final List<String> types;

  const Contact({
    required this.name,
    this.surname = '',
    required this.phone,
    this.createdAt,
    this.types = const [],
  });

  String get fullName => '$name $surname'.trim();

  Contact copyWith({String? name, String? surname, String? phone,
    DateTime? createdAt, List<String>? types}) => Contact(
      name: name ?? this.name,
      surname: surname ?? this.surname,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      types: types ?? this.types,
    );

  Map<String, dynamic> toJson() => {
    'name': name,
    'surname': surname,
    'phone': phone,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    'types': types,
  };

  factory Contact.fromJson(Map<String, dynamic> json) {
    final fullName = (json['name'] ?? '').toString().trim();
    final parts = fullName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final explicitSurname = (json['surname'] ?? json['surName'] ?? '').toString();
    final name = parts.isEmpty ? '' : parts.first;
    final surname = explicitSurname.isNotEmpty ? explicitSurname : parts.skip(1).join(' ');
    final rawDate = json['createdAt'] ?? json['created_at'] ?? json['created'];
    DateTime? createdAt;
    if (rawDate is String) createdAt = DateTime.tryParse(rawDate);
    if (rawDate is num) createdAt = DateTime.fromMillisecondsSinceEpoch(rawDate.toInt());
    final phone = (json['phone'] ?? json['telephone'] ?? json['email'] ?? '').toString();
    // Mantém suporte ao formato antigo em que o número vinha antes de @.
    final normalizedPhone = phone.contains('@') ? phone.split('@').first : phone;
    return Contact(name: name, surname: surname, phone: normalizedPhone,
      createdAt: createdAt,
      types: (json['types'] is List) ? (json['types'] as List).map((e) => e.toString()).toList() : const []);
  }
}
