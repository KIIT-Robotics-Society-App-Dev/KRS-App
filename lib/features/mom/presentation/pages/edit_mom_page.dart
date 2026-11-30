import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../../domain/entities/mom.dart';
import '../providers/mom_provider.dart';
import '../widgets/mom_form_widgets.dart';

class EditMoMPage extends StatefulWidget {
  const EditMoMPage({super.key, required this.mom});

  final MoM mom;

  @override
  State<EditMoMPage> createState() => _EditMoMPageState();
}

class _EditMoMPageState extends State<EditMoMPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _linkController;

  late String _selectedType;
  late List<String> _selectedDomains;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.mom.title);
    _linkController = TextEditingController(text: widget.mom.meetingLink);
    _selectedType = _matchMeetingType(widget.mom.meetingType);
    _selectedDomains =
        widget.mom.domains.isNotEmpty
            ? List<String>.from(widget.mom.domains)
            : List<String>.from(AppConstants.domains);
  }

  String _matchMeetingType(String raw) {
    final normalized = raw.toLowerCase();
    for (final candidate in AppConstants.meetingTypes) {
      if (candidate.toLowerCase() == normalized) {
        return candidate;
      }
    }
    return AppConstants.meetingTypes.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  void _onTypeChanged(String newType) {
    setState(() {
      _selectedType = newType;
      if (newType.toLowerCase() == 'scrum') {
        _selectedDomains = List<String>.from(AppConstants.domains);
      }
    });
  }

  Future<void> _saveMoM() async {
    if (_selectedDomains.isEmpty) {
      await ToastHelper.error('Please select at least one domain');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final momProvider = context.read<MoMProvider>();
    setState(() => _isLoading = true);
    await ToastHelper.success('Saving MoM', long: true);
    if (!mounted) return;

    final result = await momProvider.editMoM(
      id: widget.mom.id,
      title: _titleController.text.trim(),
      docLink: _linkController.text.trim(),
      domains: _selectedDomains,
      meetType: _selectedType,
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
              'EDIT MOM',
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
                Icons.edit_note,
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
                  onPressed: _isLoading ? null : _saveMoM,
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
                            'Save Changes',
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
