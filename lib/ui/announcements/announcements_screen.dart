import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/announcement.dart';
import 'announcements_view_model.dart';

const _announcementInk = Color(0xFF0F195C);
const _announcementMuted = Color(0xFF353DAF);
const _announcementLine = Color(0xFFD0E4FE);

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AnnouncementsViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<AnnouncementsViewModel>(),
      builder: (context, _) {
        final viewModel = context.read<AnnouncementsViewModel>();

        if (viewModel.isLoading) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 38,
                  height: 38,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF0F195C),
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Memuat informasi kampus...',
                  style: TextStyle(
                    color: _announcementMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        if (viewModel.error != null) {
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
                      Icons.campaign_rounded,
                      size: 32,
                      color: Color(0xFF353DAF),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    viewModel.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _announcementMuted),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: viewModel.load,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CAMPUS BULLETIN',
                        style: TextStyle(
                          color: Color(0xFF353DAF),
                          fontSize: 10,
                          letterSpacing: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pengumuman',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: _announcementInk,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Informasi terbaru seputar kehidupan kampus.',
                        style: TextStyle(
                          color: _announcementMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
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
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: Color(0xFF0F195C),
                    size: 25,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _AnnouncementHero(count: viewModel.announcements.length),
            const SizedBox(height: 23),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Informasi terbaru',
                    style: TextStyle(
                      color: _announcementInk,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  '${viewModel.announcements.length} informasi',
                  style: const TextStyle(
                    color: Color(0xFF353DAF),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (viewModel.announcements.isEmpty)
              const _AnnouncementEmptyState()
            else
              ...viewModel.announcements.asMap().entries.map(
                    (entry) => _AnnouncementEntrance(
                      index: entry.key,
                      child: _AnnouncementCard(entry.value),
                    ),
                  ),
          ],
        );
      },
    );
  }
}

class _AnnouncementHero extends StatelessWidget {
  const _AnnouncementHero({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F195C), Color(0xFF353DAF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'JANGAN LEWATKAN',
                  style: TextStyle(
                    color: Color(0xFFD0E4FE),
                    fontSize: 9,
                    letterSpacing: 1.15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Tetap terhubung\ndengan kampusmu.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  '$count informasi tersedia untukmu',
                  style: const TextStyle(
                    color: Color(0xFFE8F2FE),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              size: 31,
              color: Color(0xFFD0E4FE),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementEntrance extends StatefulWidget {
  const _AnnouncementEntrance({
    required this.child,
    required this.index,
  });

  final Widget child;
  final int index;

  @override
  State<_AnnouncementEntrance> createState() => _AnnouncementEntranceState();
}

class _AnnouncementEntranceState extends State<_AnnouncementEntrance>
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
            offset: Offset(0, 15 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}

class _AnnouncementEmptyState extends StatelessWidget {
  const _AnnouncementEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _announcementLine),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.mark_email_read_rounded,
            size: 38,
            color: Color(0xFF353DAF),
          ),
          SizedBox(height: 11),
          Text(
            'Belum ada pengumuman',
            style: TextStyle(
              color: _announcementInk,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Informasi kampus akan ditampilkan di halaman ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _announcementMuted,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard(this.announcement);

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final categoryColor = switch (announcement.category) {
      'Akademik' => const Color(0xFFE8F2FE),
      'Kegiatan' => const Color(0xFFD0E4FE),
      _ => const Color(0xFFF9FBFF),
    };
    final categoryInk = switch (announcement.category) {
      'Akademik' => const Color(0xFF353DAF),
      'Kegiatan' => const Color(0xFF353DAF),
      _ => const Color(0xFF353DAF),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: _announcementLine),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    announcement.category,
                    style: TextStyle(
                      color: categoryInk,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 13,
                  color: _announcementMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatAnnouncementDate(announcement.publishedAt),
                  style: const TextStyle(
                    color: _announcementMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              announcement.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _announcementInk,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              announcement.content,
              style: const TextStyle(
                color: _announcementMuted,
                height: 1.5,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatAnnouncementDate(DateTime date) {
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
