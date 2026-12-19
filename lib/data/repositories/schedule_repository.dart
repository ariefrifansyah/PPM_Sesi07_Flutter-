import '../../domain/models/course.dart';
import '../services/campus_service.dart';

class ScheduleRepository {
  ScheduleRepository(this._campusService);

  final CampusService _campusService;

  Future<List<Course>> getCourses() async {
    final response = await _campusService.fetchCourses();
    return response.map(Course.fromJson).toList(growable: false);
  }
}
