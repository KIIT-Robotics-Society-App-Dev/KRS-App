import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/toast_helper.dart';

class NoticeActions extends StatelessWidget {
  const NoticeActions({
    super.key,
    this.attachmentUrl,
    this.onEdit,
    this.onDelete,
    this.showActions = false,
  });

  final String? attachmentUrl;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  Future<void> _handleAttachment() async {
    final trimmed = attachmentUrl?.trim() ?? '';
    if (trimmed.isEmpty) {
      await ToastHelper.error('No Attachment Found !!!', long: false);
      return;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      await ToastHelper.error('Could not open attachment', long: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAttachment =
        attachmentUrl != null && attachmentUrl!.trim().isNotEmpty;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasAttachment)
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 0),
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(
              Icons.attach_file,
              color: Color(0xFFE5A122),
              size: 14,
            ),
            label: const Text(
              'Attachment',
              style: TextStyle(color: Color(0xFFE5A122), fontSize: 14),
            ),
            onPressed: _handleAttachment,
          ),
        if (hasAttachment &&
            showActions &&
            (onEdit != null || onDelete != null))
          const SizedBox(width: 4),
        if (showActions && (onEdit != null || onDelete != null)) ...[
          if (onEdit != null)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white, size: 20),
              onPressed: onEdit,
              tooltip: 'Edit',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              onPressed: onDelete,
              tooltip: 'Delete',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ],
    );
  }
}
