class Course {
  const Course({
    required this.id,
    required this.code,
    required this.title,
    required this.lecturer,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.room,
  });

  final String id;
  final String code;
  final String title;
  final String lecturer;
  final String day;
  final String startTime;
  final String endTime;
  final String room;

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String,
      lecturer: json['lecturer'] as String,
      day: json['day'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      room: json['room'] as String,
    );
  }
}
