import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../../notices/presentation/providers/notice_provider.dart';

class UploadNoticeDialog extends StatefulWidget {
  const UploadNoticeDialog({super.key});

  @override
  State<UploadNoticeDialog> createState() => _UploadNoticeDialogState();
}

class _UploadNoticeDialogState extends State<UploadNoticeDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  bool _isUploading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final link = _linkController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      await ToastHelper.error(
        'Title and Description are required.',
        long: false,
      );
      return;
    }

    setState(() => _isUploading = true);
    final result = await context.read<NoticeProvider>().uploadNotice(
      title: title,
      description: desc,
      attachmentLink: link.isEmpty ? null : link,
    );

    if (!mounted) return;
    setState(() => _isUploading = false);

    await result.fold(
      onFailure: (failure) => ToastHelper.error(failure.message, long: false),
      onSuccess: (_) async {
        if (mounted) {
          Navigator.of(context).pop();
        }
        await ToastHelper.info('Notice uploaded successfully!');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.gold, width: 1.5),
      ),
      backgroundColor: AppColors.cardDark,
      elevation: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(64),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(14),
                child: const Icon(
                  Icons.file_upload_outlined,
                  size: 38,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Upload Notice',
                style: TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration(
                  labelText: 'Title',
                  icon: Icons.title,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _descController,
                style: const TextStyle(color: Colors.white),
                maxLines: null,
                maxLength: AppConstants.maxNoticeDescriptionLength,
                decoration: _inputDecoration(
                  labelText: 'Description',
                  icon: Icons.description,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _linkController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration(
                  labelText: 'Attachment Link (optional)',
                  icon: Icons.link,
                  suffixIcon: Tooltip(
                    message: 'Paste a valid document or web link',
                    child: Icon(Icons.info_outline, color: Colors.grey[400]),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _isUploading
                              ? null
                              : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey[600]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child:
                          _isUploading
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                              : const Text(
                                'Upload',
                                style: TextStyle(fontWeight: FontWeight.bold),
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

  InputDecoration _inputDecoration({
    required String labelText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: AppColors.gold),
      prefixIcon: Icon(icon, color: AppColors.gold),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xff1A233A),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.gold),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.gold),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade700),
      ),
      counterStyle: TextStyle(color: Colors.grey[400]),
    );
  }
}
