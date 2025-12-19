class LocaleModel {
  final int id;
  final String name;
  final String code;
  final bool isDefault;

  LocaleModel({
    required this.id,
    required this.name,
    required this.code,
    required this.isDefault,
  });

  factory LocaleModel.fromJson(Map<String, dynamic> json) {
    return LocaleModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'isDefault': isDefault,
    };
  }

  @override
  String toString() => 'LocaleModel(id: $id, name: $name, code: $code, isDefault: $isDefault)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocaleModel && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;
}
