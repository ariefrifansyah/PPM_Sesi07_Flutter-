import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/repositories/announcement_repository.dart';
import '../data/repositories/schedule_repository.dart';
import '../data/repositories/task_repository.dart';
import '../data/services/campus_service.dart';
import '../ui/announcements/announcements_view_model.dart';
import '../ui/shell/app_shell.dart';

class AppDependencies extends StatelessWidget {
  const AppDependencies({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CampusService>(
          create: (_) => CampusService(),
        ),
        Provider<ScheduleRepository>(
          create: (context) => ScheduleRepository(
            context.read<CampusService>(),
          ),
        ),
        ChangeNotifierProvider<TaskRepository>(
          create: (context) => TaskRepository(
            context.read<CampusService>(),
          ),
        ),
        Provider<AnnouncementRepository>(
          create: (context) => AnnouncementRepository(
            context.read<CampusService>(),
          ),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(
            scheduleRepository: context.read<ScheduleRepository>(),
            taskRepository: context.read<TaskRepository>(),
          ),
        ),
        ChangeNotifierProvider<ScheduleViewModel>(
          create: (context) => ScheduleViewModel(
            context.read<ScheduleRepository>(),
          ),
        ),
        ChangeNotifierProvider<TasksViewModel>(
          create: (context) => TasksViewModel(
            context.read<TaskRepository>(),
          ),
        ),
        ChangeNotifierProvider<AnnouncementsViewModel>(
          create: (context) => AnnouncementsViewModel(
            announcementRepository: context.read<AnnouncementRepository>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
