class Announcement {
  final int announceId;
  final String announceTitle;
  final String phone;
  final String? announceContents;
  final String announceCratedDate;
  final int announceStatusId;
  final String? firstName;
  final String? lastName;
  final String? announceStatusDescription;
  final List<String> attachments;

  Announcement({
    required this.announceId,
    required this.announceTitle,
    required this.phone,
    this.announceContents,
    required this.announceCratedDate,
    required this.announceStatusId,
    this.firstName,
    this.lastName,
    this.announceStatusDescription,
    this.attachments = const [],
  });

  String get authorName =>
      [firstName, lastName].where((e) => e != null && e.isNotEmpty).join(' ');

  bool get isActive => announceStatusId == 1;

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        announceId: int.tryParse(json['announceId']?.toString() ?? '') ?? 0,
        announceTitle: json['announceTitle']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        announceContents: json['announceContents']?.toString(),
        announceCratedDate: json['announceCratedDate']?.toString() ?? '',
        announceStatusId:
            int.tryParse(json['announceStatusId']?.toString() ?? '') ?? 1,
        firstName: json['firstName']?.toString(),
        lastName: json['lastName']?.toString(),
        announceStatusDescription:
            json['announceStatusDescription']?.toString(),
        attachments: (json['attachments'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}
