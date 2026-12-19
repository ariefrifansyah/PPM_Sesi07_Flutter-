# NusaKampus

Aplikasi Flutter sederhana untuk melihat jadwal kuliah, tugas, dan pengumuman kampus. `CampusService` menyediakan data contoh dengan `Future.delayed()` sebagai simulasi server.

## Fitur

- **Beranda**: jadwal kuliah hari ini dan tugas yang belum selesai.
- **Jadwal**: jadwal Senin sampai Jumat menggunakan `SegmentedButton`.
- **Tugas**: `CheckboxListTile`; tugas yang dicentang berpindah ke bagian Selesai.
- **Pengumuman**: daftar informasi kampus dari `AnnouncementRepository`.
- Badge tab Tugas dan daftar tugas di Beranda ikut berubah saat status tugas diubah.
- UI Material 3 dengan palet hijau kampus, kartu informasi, indikator progres, dan navigasi bawah yang lebih rapi.
- Animasi transisi antar-tab, animasi masuk bertahap pada kartu, transisi pergantian hari, serta animasi progres tugas.
- Seluruh animasi dibuat langsung di file Dart yang sudah ada; tidak menambah file atau dependency Dart baru.

## Arsitektur

Alur dependensi mengikuti View, ViewModel, Repository, dan Service. Service serta repository didaftarkan melalui `MultiProvider` di `config/dependencies.dart` dan diambil menggunakan `context.read()`.

Untuk tetap mengikuti daftar file pada poin 9, kelas ViewModel dan View untuk Beranda, Jadwal, dan Tugas diletakkan bersama di `ui/shell/app_shell.dart`. ViewModel dan screen Pengumuman tetap berada pada dua file yang diminta secara eksplisit.

`TaskRepository` merupakan `ChangeNotifier` dan didengarkan oleh `HomeViewModel`, `TasksViewModel`, serta badge pada `AppShell`.

## Struktur source (13 file Dart di lib)

```text
lib/
├── main.dart
├── app.dart
├── config/
│   └── dependencies.dart
├── domain/
│   └── models/
│       ├── course.dart
│       ├── task.dart
│       └── announcement.dart
├── data/
│   ├── services/
│   │   └── campus_service.dart
│   └── repositories/
│       ├── schedule_repository.dart
│       ├── task_repository.dart
│       └── announcement_repository.dart
└── ui/
    ├── core/
    ├── shell/
    │   └── app_shell.dart
    ├── home/
    ├── schedule/
    ├── tasks/
    └── announcements/
        ├── announcements_view_model.dart
        └── announcements_screen.dart
```

Test untuk `AnnouncementsViewModel` berada terpisah di `test/announcements_view_model_test.dart`, sesuai poin 8 tugas.

## Menyiapkan dan menjalankan

1. Ekstrak proyek ke folder kerja, misalnya `D:\nusa_kampus`.
2. Buka PowerShell pada folder proyek.
3. Jalankan:

```powershell
flutter create --project-name nusa_kampus --platforms=android,web,windows .
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Pilih emulator atau perangkat Android yang tampil pada `flutter devices`.


## Palet warna UI

Tema visual menggunakan palet biru dari referensi: `#0F195C` (navy), `#353DAF` (indigo), `#7098D1` (blue), `#D0E4FE` (pale blue), `#E8F2FE` (ice blue), dan `#F9FBFF` (off-white). Animasi dan struktur file Dart tetap dipertahankan.
