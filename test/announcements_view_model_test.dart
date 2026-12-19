import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kampus/data/repositories/announcement_repository.dart';
import 'package:nusa_kampus/domain/models/announcement.dart';
import 'package:nusa_kampus/ui/announcements/announcements_view_model.dart';

class FakeAnnouncementRepository implements AnnouncementRepository {
  FakeAnnouncementRepository(this.result);

  final List<Announcement> result;

  @override
  Future<List<Announcement>> getAnnouncements() async => result;
}

void main() {
  group('AnnouncementsViewModel', () {
    test('load mengisi daftar pengumuman dan mengakhiri loading', () async {
      final publishedAt = DateTime(2026, 11, 17);
      final viewModel = AnnouncementsViewModel(
        announcementRepository: FakeAnnouncementRepository([
          Announcement(
            id: 'ANN-TEST',
            title: 'Seminar Kampus',
            content: 'Seminar dimulai pukul 09.00.',
            category: 'Kegiatan',
            publishedAt: publishedAt,
          ),
        ]),
      );

      await viewModel.load();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.error, isNull);
      expect(viewModel.announcements, hasLength(1));
      expect(viewModel.announcements.single.title, 'Seminar Kampus');
      viewModel.dispose();
    });
  });
}
