import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/notice.dart';
import '../providers/notice_provider.dart';
import '../widgets/edit_notice_dialog.dart';
import '../widgets/navigation_row.dart';
import '../widgets/notice_board_header.dart';
import '../widgets/notice_card.dart';

class NoticesPage extends StatefulWidget {
  const NoticesPage({super.key});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  bool _isAdmin = false;
  bool _isAdminLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  Future<void> _initialize() async {
    final authProvider = context.read<AuthProvider>();
    final user =
        authProvider.currentUser ?? await authProvider.loadCachedUser();
    if (!mounted) return;
    setState(() {
      _isAdmin = user?.isAdmin ?? false;
      _isAdminLoading = false;
    });
    await context.read<NoticeProvider>().loadNotices(
      page: 1,
      limit: AppConstants.defaultNoticeLimit,
    );
  }

  Future<void> _loadPage(int page) async {
    await context.read<NoticeProvider>().loadNotices(
      page: page,
      limit: AppConstants.defaultNoticeLimit,
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (ctx) => Dialog(
            backgroundColor: const Color(0xff10162a),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.red,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Delete Notice?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Are you sure you want to delete this entire notice? This action cannot be undone.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Colors.white54,
                              width: 1.2,
                            ),
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text(
                            'Delete',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardDark,
      appBar: const NoticeBoardHeader(),
      body: Consumer<NoticeProvider>(
        builder: (context, provider, _) {
          final isLoading = _isAdminLoading || provider.isLoading;
          final totalPages = provider.totalPages;
          final currentPage = provider.currentPage;

          return Column(
            children: [
              if (totalPages > 1)
                NavigationRow(
                  onPrevPressed:
                      currentPage > 1 ? () => _loadPage(currentPage - 1) : null,
                  onNextPressed:
                      currentPage < totalPages
                          ? () => _loadPage(currentPage + 1)
                          : null,
                  showPrev: currentPage > 1,
                  showNext: currentPage < totalPages,
                )
              else
                const SizedBox(height: 20),
              Expanded(child: _buildBody(context, provider, isLoading)),
              if (totalPages > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'Page $currentPage of $totalPages',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NoticeProvider provider,
    bool isLoading,
  ) {
    if (isLoading) {
      return Skeletonizer(
        enabled: true,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          itemCount: 3,
          itemBuilder:
              (_, __) => const NoticeCard(
                day: '00',
                month: '---',
                heading: '',
                body: '',
                onEdit: null,
                onDelete: null,
                isAdmin: false,
                attachmentUrl: '',
              ),
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _loadPage(provider.currentPage),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final notices = provider.notices;
    if (notices.isEmpty) {
      return const Center(
        child: Text('No notices found.', style: TextStyle(color: Colors.white)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      itemCount: notices.length,
      itemBuilder: (context, index) {
        final notice = notices[index];
        final day = notice.uploadedAt.day.toString();
        final month = _months[notice.uploadedAt.month - 1];
        return NoticeCard(
          day: day,
          month: month,
          heading: notice.title,
          body: notice.description,
          isAdmin: _isAdmin,
          attachmentUrl: notice.attachmentLink ?? '',
          onEdit:
              _isAdmin
                  ? () async {
                    final updatedNotice = await showDialog<Notice>(
                      context: context,
                      builder: (_) => EditNoticeDialog(notice: notice),
                    );
                    if (updatedNotice != null) {
                      await ToastHelper.success(
                        'Notice updated successfully',
                        long: true,
                      );
                    }
                  }
                  : null,
          onDelete:
              _isAdmin
                  ? () async {
                    final confirm = await _showDeleteDialog(context);
                    if (confirm == true && context.mounted) {
                      final result = await context
                          .read<NoticeProvider>()
                          .deleteNotice(
                            notice.id,
                            limit: AppConstants.defaultNoticeLimit,
                          );
                      await result.fold(
                        onFailure:
                            (failure) => ToastHelper.error(failure.message),
                        onSuccess:
                            (_) => ToastHelper.success(
                              'Notice deleted successfully',
                              long: true,
                            ),
                      );
                    }
                  }
                  : null,
        );
      },
    );
  }
}
