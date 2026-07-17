class Staff {
  final String phone;
  final String firstName;
  final String lastName;
  final int staffStatusId;
  final String? imageFilePath;

  Staff({
    required this.phone,
    required this.firstName,
    required this.lastName,
    required this.staffStatusId,
    this.imageFilePath,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Staff.fromJson(Map<String, dynamic> json) => Staff(
        phone: json['phone']?.toString() ?? '',
        firstName: json['firstName']?.toString() ?? '',
        lastName: json['lastName']?.toString() ?? '',
        staffStatusId:
            int.tryParse(json['staffStatusId']?.toString() ?? '') ?? 1,
        imageFilePath: json['imageFilePath']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'firstName': firstName,
        'lastName': lastName,
        'staffStatusId': staffStatusId,
        'imageFilePath': imageFilePath,
      };
}
