import '../../domain/models/announcement.dart';
import '../services/campus_service.dart';

class AnnouncementRepository {
  AnnouncementRepository(this._campusService);

  final CampusService _campusService;

  Future<List<Announcement>> getAnnouncements() async {
    final response = await _campusService.fetchAnnouncements();
    return response.map(Announcement.fromJson).toList(growable: false);
  }
}
