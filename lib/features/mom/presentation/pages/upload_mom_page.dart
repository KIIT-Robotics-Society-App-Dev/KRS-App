import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../providers/mom_provider.dart';
import '../widgets/mom_form_widgets.dart';

class UploadMoMPage extends StatefulWidget {
  const UploadMoMPage({super.key});

  @override
  State<UploadMoMPage> createState() => _UploadMoMPageState();
}

class _UploadMoMPageState extends State<UploadMoMPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _linkController = TextEditingController();

  String _selectedType = 'Scrum';
  List<String> _selectedDomains = List<String>.from(AppConstants.domains);
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  void _onTypeChanged(String newType) {
    setState(() {
      _selectedType = newType;
      if (newType == 'Scrum') {
        _selectedDomains = List<String>.from(AppConstants.domains);
      } else {
        _selectedDomains = [];
      }
    });
  }

  Future<void> _uploadMoM() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedDomains.isEmpty) {
      await ToastHelper.error('Please select at least one domain');
      return;
    }

    setState(() => _isLoading = true);
    final result = await context.read<MoMProvider>().uploadMoM(
      title: _titleController.text.trim(),
      docLink: _linkController.text.trim(),
      domains: _selectedDomains.map((d) => d.trim()).toList(),
      meetType: _selectedType.replaceAll(' ', '-'),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    await result.fold(
      onFailure: (failure) => ToastHelper.error(failure.message),
      onSuccess: (message) async {
        await ToastHelper.success(message, long: true);
        if (mounted) {
          Navigator.pop(context, true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'UPLOAD MOM',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: isTablet ? 28 : 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.all(isTablet ? 10 : 8),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(26),
                borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
              ),
              child: Icon(
                Icons.upload_file,
                color: Colors.white,
                size: isTablet ? 28 : 24,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        toolbarHeight: isTablet ? 70 : 56,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: isTablet ? 28 : 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.02,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MoMFormSection(
                        title: 'Meeting Title',
                        icon: Icons.title,
                        child: MoMTextField(
                          controller: _titleController,
                          hint: 'Enter meeting title',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.025),
                      MoMFormSection(
                        title: 'Document Link',
                        icon: Icons.link,
                        child: MoMTextField(
                          controller: _linkController,
                          hint: 'Enter Google Docs / Drive link',
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.025),
                      MoMFormSection(
                        title: 'Meeting Type',
                        icon: Icons.meeting_room,
                        child: MoMMeetingTypeDropdown(
                          selectedType: _selectedType,
                          onChanged: _onTypeChanged,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.025),
                      MoMFormSection(
                        title: 'Domains Involved',
                        icon: Icons.groups,
                        subtitle:
                            _selectedType == 'Scrum'
                                ? 'All domains auto-selected for Scrum'
                                : 'Select relevant domains',
                        child: MoMDomainSelector(
                          selectedDomains: _selectedDomains,
                          onDomainsChanged:
                              (domains) =>
                                  setState(() => _selectedDomains = domains),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _uploadMoM,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: isTablet ? 18 : 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
                    ),
                  ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                          : Text(
                            'Upload MoM',
                            style: TextStyle(
                              fontSize: isTablet ? 18 : 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
