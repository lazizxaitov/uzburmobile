class Address {
  const Address({
    required this.id,
    required this.title,
    required this.addressLine,
    required this.entrance,
    required this.floor,
    required this.comment,
    required this.isDefault,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String title;
  final String addressLine;
  final String entrance;
  final String floor;
  final String comment;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  Address copyWith({
    String? id,
    String? title,
    String? addressLine,
    String? entrance,
    String? floor,
    String? comment,
    bool? isDefault,
    double? latitude,
    double? longitude,
  }) {
    return Address(
      id: id ?? this.id,
      title: title ?? this.title,
      addressLine: addressLine ?? this.addressLine,
      entrance: entrance ?? this.entrance,
      floor: floor ?? this.floor,
      comment: comment ?? this.comment,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
