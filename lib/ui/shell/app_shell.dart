import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/models/course.dart';
import '../../domain/models/task.dart';
import '../announcements/announcements_screen.dart';

const _ink = Color(0xFF0F195C);
const _muted = Color(0xFF353DAF);
const _line = Color(0xFFD0E4FE);
const _paleBlue = Color(0xFFD0E4FE);

// -----------------------------------------------------------------------------
// ViewModel Beranda
// -----------------------------------------------------------------------------

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required ScheduleRepository scheduleRepository,
    required TaskRepository taskRepository,
  })  : _scheduleRepository = scheduleRepository,
        _taskRepository = taskRepository {
    _taskRepository.addListener(_onTasksChanged);
  }

  final ScheduleRepository _scheduleRepository;
  final TaskRepository _taskRepository;
  bool _isLoading = false;
  String? _error;
  List<Course> _courses = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Course> get todayCourses {
    final today = _weekdayName(DateTime.now().weekday);
    return _courses.where((course) => course.day == today).toList();
  }

  List<Task> get pendingTasks =>
      _taskRepository.tasks.where((task) => !task.isCompleted).toList();

  int get pendingTaskCount => _taskRepository.pendingCount;
  int get completedTaskCount => _taskRepository.completedCount;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _courses = await _scheduleRepository.getCourses();
      await _taskRepository.load();
    } catch (exception) {
      _error = 'Gagal memuat beranda: $exception';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _onTasksChanged() => notifyListeners();

  String _weekdayName(int weekday) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[weekday - 1];
  }

  @override
  void dispose() {
    _taskRepository.removeListener(_onTasksChanged);
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
// ViewModel Jadwal
// -----------------------------------------------------------------------------

class ScheduleViewModel extends ChangeNotifier {
  ScheduleViewModel(this._scheduleRepository);

  static const weekdays = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];
  final ScheduleRepository _scheduleRepository;
  bool _isLoading = false;
  String? _error;
  String _selectedDay = weekdays[0];
  List<Course> _courses = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedDay => _selectedDay;
  List<Course> get selectedDayCourses => _courses
      .where((course) => course.day == _selectedDay)
      .toList(growable: false);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _courses = await _scheduleRepository.getCourses();
    } catch (exception) {
      _error = 'Gagal memuat jadwal: $exception';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectDay(String day) {
    if (!weekdays.contains(day) || day == _selectedDay) return;
    _selectedDay = day;
    notifyListeners();
  }
}

// -----------------------------------------------------------------------------
// ViewModel Tugas
// -----------------------------------------------------------------------------

class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._taskRepository) {
    _taskRepository.addListener(_onTasksChanged);
  }

  final TaskRepository _taskRepository;
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Task> get pendingTasks => _taskRepository.tasks
      .where((task) => !task.isCompleted)
      .toList(growable: false);

  List<Task> get completedTasks => _taskRepository.tasks
      .where((task) => task.isCompleted)
      .toList(growable: false);

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _taskRepository.load();
    } catch (exception) {
      _error = 'Gagal memuat tugas: $exception';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleTask(String taskId) {
    _taskRepository.toggleTask(taskId);
  }

  void _onTasksChanged() => notifyListeners();

  @override
  void dispose() {
    _taskRepository.removeListener(_onTasksChanged);
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
// Navigation shell
// -----------------------------------------------------------------------------

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  late final List<Widget> _screens = [
    HomeScreen(onOpenSchedule: _openSchedule),
    const ScheduleScreen(),
    const TasksScreen(),
    const AnnouncementsScreen(),
  ];

  void _openSchedule(String? day) {
    final targetDay = day ?? _weekdayName(DateTime.now().weekday);

    if (ScheduleViewModel.weekdays.contains(targetDay)) {
      context.read<ScheduleViewModel>().selectDay(targetDay);
    }

    setState(() => _selectedIndex = 1);
  }

  String _weekdayName(int weekday) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final taskRepository = context.read<TaskRepository>();
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          reverseDuration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slide = Tween<Offset>(
              begin: const Offset(0.035, 0),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: _screens[_selectedIndex],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: taskRepository,
        builder: (context, _) {
          final pendingCount = taskRepository.pendingCount;
          return SafeArea(
            top: false,
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _line),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x100F195C),
                    blurRadius: 22,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  if (index != _selectedIndex) {
                    setState(() => _selectedIndex = index);
                  }
                },
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Beranda',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    selectedIcon: Icon(Icons.calendar_month_rounded),
                    label: 'Jadwal',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: pendingCount > 0,
                      label: Text('$pendingCount'),
                      child: const Icon(Icons.checklist_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: pendingCount > 0,
                      label: Text('$pendingCount'),
                      child: const Icon(Icons.checklist_rounded),
                    ),
                    label: 'Tugas',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.campaign_outlined),
                    selectedIcon: Icon(Icons.campaign_rounded),
                    label: 'Pengumuman',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// View Beranda
// -----------------------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenSchedule,
  });

  final ValueChanged<String?> onOpenSchedule;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<HomeViewModel>(),
      builder: (context, _) {
        final viewModel = context.read<HomeViewModel>();
        if (viewModel.isLoading) return const _LoadingState();
        if (viewModel.error != null) {
          return _ErrorState(
              message: viewModel.error!, onRetry: viewModel.load);
        }
        final totalTasks =
            viewModel.pendingTaskCount + viewModel.completedTaskCount;
        final progress =
            totalTasks == 0 ? 0.0 : viewModel.completedTaskCount / totalTasks;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            _HomeWelcomeHeader(date: _formatLongDate(DateTime.now())),
            const SizedBox(height: 20),
            _TaskSummaryCard(
              pendingCount: viewModel.pendingTaskCount,
              progress: progress,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.menu_book_rounded,
                    label: 'Kelas hari ini',
                    value: '${viewModel.todayCourses.length}',
                    tint: const Color(0xFFE8F2FE),
                    iconColor: const Color(0xFF353DAF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.task_alt_rounded,
                    label: 'Tugas selesai',
                    value: '${viewModel.completedTaskCount}',
                    tint: const Color(0xFFE8F2FE),
                    iconColor: const Color(0xFF7098D1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            _SectionHeading(
              title: 'Kuliah hari ini',
              trailing: 'Lihat jadwal',
              icon: Icons.calendar_today_rounded,
              onTap: () => widget.onOpenSchedule(null),
            ),
            const SizedBox(height: 12),
            if (viewModel.todayCourses.isEmpty)
              const _EmptyState(
                icon: Icons.event_available_outlined,
                title: 'Tidak ada jadwal kuliah',
                message: 'Tidak ada kelas yang dijadwalkan hari ini.',
              )
            else
              ...viewModel.todayCourses.asMap().entries.map(
                    (entry) => _Entrance(
                      index: entry.key,
                      child: _HomeCourseCard(
                        entry.value,
                        onTap: () => widget.onOpenSchedule(entry.value.day),
                      ),
                    ),
                  ),
            const SizedBox(height: 24),
            _SectionHeading(
              title: 'Tugas belum selesai',
              trailing: '${viewModel.pendingTasks.length} tugas',
              icon: Icons.assignment_rounded,
            ),
            const SizedBox(height: 12),
            if (viewModel.pendingTasks.isEmpty)
              const _EmptyState(
                icon: Icons.task_alt_outlined,
                title: 'Semua tugas beres!',
                message: 'Kamu tidak memiliki tugas yang tertunda.',
              )
            else
              ...viewModel.pendingTasks.take(3).toList().asMap().entries.map(
                    (entry) => _Entrance(
                      index: entry.key,
                      child: _HomeTaskCard(entry.value),
                    ),
                  ),
          ],
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// View Jadwal
// -----------------------------------------------------------------------------

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ScheduleViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<ScheduleViewModel>(),
      builder: (context, _) {
        final viewModel = context.read<ScheduleViewModel>();
        if (viewModel.isLoading) return const _LoadingState();
        if (viewModel.error != null) {
          return _ErrorState(
              message: viewModel.error!, onRetry: viewModel.load);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const _PageHeader(
              eyebrow: 'RENCANA PERKULIAHAN',
              title: 'Jadwal Kuliah',
              subtitle: 'Atur kegiatan akademikmu setiap hari.',
              icon: Icons.calendar_month_rounded,
            ),
            const SizedBox(height: 23),
            SegmentedButton<String>(
              segments: ScheduleViewModel.weekdays
                  .map(
                    (day) => ButtonSegment<String>(
                      value: day,
                      label: Text(day.substring(0, 3)),
                    ),
                  )
                  .toList(),
              selected: {viewModel.selectedDay},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  viewModel.selectDay(selection.first);
                }
              },
              showSelectedIcon: false,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    viewModel.selectedDay,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _paleBlue,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '${viewModel.selectedDayCourses.length} kelas',
                    style: const TextStyle(
                      color: Color(0xFF0F195C),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.035),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(viewModel.selectedDay),
                child: viewModel.selectedDayCourses.isEmpty
                    ? const _EmptyState(
                        icon: Icons.event_busy_outlined,
                        title: 'Tidak ada kelas',
                        message: 'Tidak ada jadwal perkuliahan untuk hari ini.',
                      )
                    : Column(
                        children: viewModel.selectedDayCourses
                            .asMap()
                            .entries
                            .map(
                              (entry) => _Entrance(
                                index: entry.key,
                                child: _ScheduleCourseCard(entry.value),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// View Tugas
// -----------------------------------------------------------------------------

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TasksViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<TasksViewModel>(),
      builder: (context, _) {
        final viewModel = context.read<TasksViewModel>();
        if (viewModel.isLoading) return const _LoadingState();
        if (viewModel.error != null) {
          return _ErrorState(
              message: viewModel.error!, onRetry: viewModel.load);
        }
        final total =
            viewModel.pendingTasks.length + viewModel.completedTasks.length;
        final progress =
            total == 0 ? 0.0 : viewModel.completedTasks.length / total;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const _PageHeader(
              eyebrow: 'RUANG PRODUKTIVITAS',
              title: 'Daftar Tugas',
              subtitle: 'Satu per satu, semua bisa diselesaikan.',
              icon: Icons.checklist_rounded,
            ),
            const SizedBox(height: 20),
            _TaskProgressCard(
              completed: viewModel.completedTasks.length,
              total: total,
              progress: progress,
            ),
            const SizedBox(height: 24),
            _SectionHeading(
              title: 'Belum selesai',
              trailing: '${viewModel.pendingTasks.length}',
              icon: Icons.pending_actions_rounded,
            ),
            const SizedBox(height: 12),
            if (viewModel.pendingTasks.isEmpty)
              const _EmptyState(
                icon: Icons.task_alt_outlined,
                title: 'Tidak ada tugas tertunda',
                message: 'Semua tugas sudah kamu selesaikan. Pertahankan!',
              )
            else
              ...viewModel.pendingTasks.asMap().entries.map(
                    (entry) => _Entrance(
                      index: entry.key,
                      child: _TaskCheckboxCard(
                        task: entry.value,
                        onChanged: () => viewModel.toggleTask(entry.value.id),
                      ),
                    ),
                  ),
            const SizedBox(height: 24),
            _SectionHeading(
              title: 'Selesai',
              trailing: '${viewModel.completedTasks.length}',
              icon: Icons.task_alt_rounded,
            ),
            const SizedBox(height: 12),
            if (viewModel.completedTasks.isEmpty)
              const _EmptyState(
                icon: Icons.inbox_outlined,
                title: 'Belum ada tugas selesai',
                message: 'Tugas yang kamu centang akan muncul di sini.',
              )
            else
              ...viewModel.completedTasks.asMap().entries.map(
                    (entry) => _Entrance(
                      index: entry.key,
                      child: _TaskCheckboxCard(
                        task: entry.value,
                        onChanged: () => viewModel.toggleTask(entry.value.id),
                      ),
                    ),
                  ),
          ],
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Komponen UI dan animasi - tetap di dalam app_shell.dart
// -----------------------------------------------------------------------------

class _Entrance extends StatefulWidget {
  const _Entrance({required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 430),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    final delay = widget.index > 5 ? 300 : widget.index * 55;
    Future<void>.delayed(Duration(milliseconds: delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final value = _animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Menyiapkan informasi kampus...',
            style: TextStyle(color: _muted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _HomeWelcomeHeader extends StatelessWidget {
  const _HomeWelcomeHeader({required this.date});

  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NUSAKAMPUS  /  STUDENT SPACE',
                style: TextStyle(
                  color: Color(0xFF353DAF),
                  fontSize: 10,
                  letterSpacing: 1.15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Halo, Mahasiswa! 👋',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.7,
                    ),
              ),
              const SizedBox(height: 4),
              Text(date, style: const TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
        ),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: _paleBlue,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFD0E4FE)),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: Color(0xFF0F195C),
            size: 27,
          ),
        ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: Color(0xFF353DAF),
                  fontSize: 10,
                  letterSpacing: 1.15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE8F2FE), Color(0xFFD0E4FE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Icon(icon, color: const Color(0xFF0F195C), size: 25),
        ),
      ],
    );
  }
}

class _TaskSummaryCard extends StatelessWidget {
  const _TaskSummaryCard({required this.pendingCount, required this.progress});

  final int pendingCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F195C), Color(0xFF353DAF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260F195C),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -35,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 42,
            bottom: -54,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFFD0E4FE),
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'MULAI HARI DENGAN TERARAH',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 9,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tetap produktif\nhari ini.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        '$pendingCount tugas menunggu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 850),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return SizedBox.square(
                    dimension: 104,
                    child: CustomPaint(
                      painter: _ProgressRingPainter(progress: value),
                      child: Center(
                        child: Text(
                          '${(value * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 7.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final bounds = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    final progressPaint = Paint()
      ..color = const Color(0xFFD0E4FE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Gambar track utuh 360 derajat agar lingkaran selalu terlihat sempurna.
    canvas.drawCircle(center, radius, trackPaint);

    final normalizedProgress = progress.clamp(0.0, 1.0).toDouble();
    if (normalizedProgress >= 1.0) {
      // Pada 100%, gunakan lingkaran penuh agar sambungan tidak terlihat.
      canvas.drawCircle(center, radius, progressPaint);
    } else if (normalizedProgress > 0.0) {
      canvas.drawArc(
        bounds,
        -0.5 * 3.141592653589793,
        2 * 3.141592653589793 * normalizedProgress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _MiniMetricCard extends StatelessWidget {
  const _MiniMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskProgressCard extends StatelessWidget {
  const _TaskProgressCard({
    required this.completed,
    required this.total,
    required this.progress,
  });

  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded,
                  color: Color(0xFF353DAF), size: 19),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Progres tugasmu',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '$completed dari $total selesai',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 9,
                backgroundColor: const Color(0xFFE8F2FE),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF353DAF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F2FE),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 32,
                color: Color(0xFF353DAF),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Data belum dapat dimuat',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, height: 1.45),
            ),
            const SizedBox(height: 17),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: _paleBlue,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Icon(icon, size: 29, color: const Color(0xFF353DAF)),
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, height: 1.45, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.trailing,
    this.icon,
    this.onTap,
  });

  final String title;
  final String trailing;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final heading = Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: const Color(0xFF353DAF)),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: _ink,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            color: Color(0xFF353DAF),
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
        if (onTap != null) ...[
          const SizedBox(width: 3),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 15,
            color: Color(0xFF353DAF),
          ),
        ],
      ],
    );

    if (onTap == null) return heading;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: heading,
        ),
      ),
    );
  }
}

class _HomeCourseCard extends StatelessWidget {
  const _HomeCourseCard(this.course, {required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F2FE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF353DAF),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${course.code}  •  ${course.room}',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course.lecturer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FBFF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  children: [
                    Text(
                      course.startTime,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course.endTime,
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTaskCard extends StatelessWidget {
  const _HomeTaskCard(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: _line),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFD0E4FE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.assignment_rounded,
            color: Color(0xFF353DAF),
            size: 20,
          ),
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${task.courseName}  •  Tenggat ${_formatShortDate(task.dueDate)}',
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: _muted),
      ),
    );
  }
}

class _ScheduleCourseCard extends StatelessWidget {
  const _ScheduleCourseCard(this.course);

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: _line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 5,
              height: 104,
              decoration: BoxDecoration(
                color: const Color(0xFF7098D1),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _paleBlue,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          course.code,
                          style: const TextStyle(
                            color: Color(0xFF0F195C),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: _muted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${course.startTime} – ${course.endTime}',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    course.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course.lecturer,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Color(0xFF353DAF),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        course.room,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCheckboxCard extends StatelessWidget {
  const _TaskCheckboxCard({required this.task, required this.onChanged});

  final Task task;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: task.isCompleted ? const Color(0xFFE8F2FE) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: task.isCompleted ? const Color(0xFFD0E4FE) : _line,
        ),
      ),
      child: CheckboxListTile(
        value: task.isCompleted,
        onChanged: (_) => onChanged(),
        activeColor: const Color(0xFF353DAF),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 220),
          style: TextStyle(
            color: task.isCompleted ? const Color(0xFF7098D1) : _ink,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
          child: Text(task.title),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '${task.courseName}\nTenggat ${_formatShortDate(task.dueDate)}',
            style: const TextStyle(color: _muted, height: 1.5, fontSize: 11),
          ),
        ),
        isThreeLine: true,
      ),
    );
  }
}

String _formatShortDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _formatLongDate(DateTime date) {
  const weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
}
