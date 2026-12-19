class CampusService {
  Future<List<Map<String, dynamic>>> fetchCourses() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    return const [
      {
        'id': 'CRS-001',
        'code': 'IF201',
        'title': 'Pemrograman Mobile',
        'lecturer': 'Ibu Rina Kurniasih, M.Kom.',
        'day': 'Senin',
        'startTime': '08:00',
        'endTime': '09:40',
        'room': 'Lab Komputer 2',
      },
      {
        'id': 'CRS-002',
        'code': 'IF203',
        'title': 'Basis Data Lanjut',
        'lecturer': 'Bapak Dedi Firmansyah, M.T.',
        'day': 'Senin',
        'startTime': '10:00',
        'endTime': '11:40',
        'room': 'Ruang 301',
      },
      {
        'id': 'CRS-003',
        'code': 'IF205',
        'title': 'Rekayasa Perangkat Lunak',
        'lecturer': 'Ibu Siti Nurhaliza, M.Kom.',
        'day': 'Selasa',
        'startTime': '08:00',
        'endTime': '09:40',
        'room': 'Ruang 204',
      },
      {
        'id': 'CRS-004',
        'code': 'IF207',
        'title': 'Jaringan Komputer',
        'lecturer': 'Bapak Aditya Pratama, M.T.',
        'day': 'Selasa',
        'startTime': '13:00',
        'endTime': '14:40',
        'room': 'Lab Jaringan',
      },
      {
        'id': 'CRS-005',
        'code': 'IF209',
        'title': 'Kecerdasan Buatan',
        'lecturer': 'Ibu Maya Putri, M.Kom.',
        'day': 'Rabu',
        'startTime': '09:00',
        'endTime': '10:40',
        'room': 'Ruang 302',
      },
      {
        'id': 'CRS-006',
        'code': 'IF211',
        'title': 'Interaksi Manusia dan Komputer',
        'lecturer': 'Bapak Fajar Nugraha, M.Kom.',
        'day': 'Rabu',
        'startTime': '13:00',
        'endTime': '14:40',
        'room': 'Ruang 205',
      },
      {
        'id': 'CRS-007',
        'code': 'IF213',
        'title': 'Analisis dan Desain Sistem',
        'lecturer': 'Ibu Nia Lestari, M.Kom.',
        'day': 'Kamis',
        'startTime': '08:00',
        'endTime': '09:40',
        'room': 'Ruang 201',
      },
      {
        'id': 'CRS-008',
        'code': 'IF215',
        'title': 'Keamanan Informasi',
        'lecturer': 'Bapak Rizky Maulana, M.T.',
        'day': 'Kamis',
        'startTime': '10:00',
        'endTime': '11:40',
        'room': 'Ruang 303',
      },
      {
        'id': 'CRS-009',
        'code': 'IF217',
        'title': 'Manajemen Proyek TI',
        'lecturer': 'Ibu Citra Dewi, M.M.',
        'day': 'Jumat',
        'startTime': '08:00',
        'endTime': '09:40',
        'room': 'Ruang 202',
      },
      {
        'id': 'CRS-010',
        'code': 'IF219',
        'title': 'Etika Profesi',
        'lecturer': 'Bapak Hendra Saputra, M.H.',
        'day': 'Jumat',
        'startTime': '10:00',
        'endTime': '11:40',
        'room': 'Ruang 304',
      },
    ];
  }

  Future<List<Map<String, dynamic>>> fetchTasks() async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final now = DateTime.now();

    return [
      {
        'id': 'TSK-001',
        'title': 'Membuat UI aplikasi Flutter',
        'description': 'Selesaikan halaman utama dan navigasi aplikasi.',
        'courseName': 'Pemrograman Mobile',
        'dueDate': now.add(const Duration(days: 2)).toIso8601String(),
        'isCompleted': false,
      },
      {
        'id': 'TSK-002',
        'title': 'Normalisasi database',
        'description': 'Buat hasil normalisasi sampai bentuk 3NF.',
        'courseName': 'Basis Data Lanjut',
        'dueDate': now.add(const Duration(days: 3)).toIso8601String(),
        'isCompleted': false,
      },
      {
        'id': 'TSK-003',
        'title': 'Dokumentasi kebutuhan sistem',
        'description': 'Lengkapi use case dan kebutuhan fungsional.',
        'courseName': 'Rekayasa Perangkat Lunak',
        'dueDate': now.add(const Duration(days: 5)).toIso8601String(),
        'isCompleted': false,
      },
      {
        'id': 'TSK-004',
        'title': 'Rangkuman keamanan jaringan',
        'description': 'Buat rangkuman materi firewall dan enkripsi.',
        'courseName': 'Keamanan Informasi',
        'dueDate': now.subtract(const Duration(days: 1)).toIso8601String(),
        'isCompleted': true,
      },
    ];
  }

  Future<List<Map<String, dynamic>>> fetchAnnouncements() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    return [
      {
        'id': 'ANN-001',
        'title': 'Pengisian Kartu Rencana Studi',
        'content':
            'Mahasiswa diimbau memeriksa dan menyelesaikan pengisian KRS sebelum batas waktu yang ditentukan oleh program studi.',
        'category': 'Akademik',
        'publishedAt': now.subtract(const Duration(hours: 3)).toIso8601String(),
      },
      {
        'id': 'ANN-002',
        'title': 'Seminar Teknologi dan Inovasi',
        'content':
            'Seminar terbuka untuk seluruh mahasiswa. Peserta dapat mengikuti sesi perkembangan teknologi dan diskusi bersama praktisi industri.',
        'category': 'Kegiatan',
        'publishedAt': now.subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 'ANN-003',
        'title': 'Pemeliharaan Sistem Akademik',
        'content':
            'Portal akademik mungkin tidak dapat diakses sementara selama proses pemeliharaan sistem berlangsung.',
        'category': 'Informasi',
        'publishedAt': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'id': 'ANN-004',
        'title': 'Batas Pengumpulan Tugas Semester',
        'content':
            'Pastikan seluruh tugas diunggah melalui platform perkuliahan sesuai tenggat masing-masing mata kuliah.',
        'category': 'Akademik',
        'publishedAt': now.subtract(const Duration(days: 4)).toIso8601String(),
      },
    ];
  }
}
