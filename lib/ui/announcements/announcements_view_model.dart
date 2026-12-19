import 'package:flutter/foundation.dart';

import '../../data/repositories/announcement_repository.dart';
import '../../domain/models/announcement.dart';

class AnnouncementsViewModel extends ChangeNotifier {
  AnnouncementsViewModel({
    required AnnouncementRepository announcementRepository,
  }) : _announcementRepository = announcementRepository;

  final AnnouncementRepository _announcementRepository;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Announcement> _announcements = [];

  List<Announcement> get announcements => List.unmodifiable(_announcements);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _announcements = await _announcementRepository.getAnnouncements();
    } catch (exception) {
      _error = 'Gagal memuat pengumuman: $exception';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
