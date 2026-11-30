import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../pages/attendance_marking_page.dart';
import '../providers/attendance_marking_provider.dart';

class AttendanceSetupDialog extends StatefulWidget {
  const AttendanceSetupDialog({super.key});

  @override
  State<AttendanceSetupDialog> createState() => _AttendanceSetupDialogState();
}

class _AttendanceSetupDialogState extends State<AttendanceSetupDialog> {
  final _topicController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _categoryType = 'General';
  String _team = 'General';
  bool _isLoading = false;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.gold,
              onPrimary: Colors.black,
              surface: AppColors.cardDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSubmit() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) {
      await ToastHelper.error('Please enter a topic/session name');
      return;
    }

    setState(() => _isLoading = true);
    final provider = context.read<AttendanceMarkingProvider>();
    provider.setAttendanceSession(
      topic: topic,
      date: _selectedDate,
      categoryType: _categoryType,
      team: _categoryType == 'General' ? 'General' : _team,
    );

    if (!mounted) return;
    Navigator.pop(context);
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const AttendanceMarkingPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return Dialog(
      backgroundColor: AppColors.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isTablet ? 20 : 16),
      ),
      child: Container(
        width: isTablet ? screenWidth * 0.6 : screenWidth * 0.9,
        constraints: BoxConstraints(maxHeight: screenHeight * 0.8),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Setup Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 28 : 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),
                Text(
                  'Topic/Session Name',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _topicController,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 18 : 16,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter the topic or session name',
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: isTablet ? 16 : 14,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      borderSide: BorderSide(
                        color: AppColors.gold.withAlpha(78),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      borderSide: BorderSide(
                        color: AppColors.gold.withAlpha(78),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      borderSide: const BorderSide(color: AppColors.gold),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Category Type',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                    border: Border.all(color: AppColors.gold.withAlpha(78)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _categoryType,
                      isExpanded: true,
                      dropdownColor: AppColors.cardDark,
                      iconEnabledColor: AppColors.gold,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 18 : 16,
                      ),
                      items:
                          AppConstants.attendanceCategoryTypes
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _categoryType = value;
                          if (value == 'General') {
                            _team = 'General';
                          } else if (!AppConstants.domains.contains(_team)) {
                            _team = AppConstants.domains.first;
                          }
                        });
                      },
                    ),
                  ),
                ),
                if (_categoryType == 'Domain') ...[
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Team',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isTablet ? 18 : 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      border: Border.all(color: AppColors.gold.withAlpha(78)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value:
                            AppConstants.domains.contains(_team)
                                ? _team
                                : AppConstants.domains.first,
                        isExpanded: true,
                        dropdownColor: AppColors.cardDark,
                        iconEnabledColor: AppColors.gold,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 18 : 16,
                        ),
                        items:
                            AppConstants.domains
                                .map(
                                  (team) => DropdownMenuItem(
                                    value: team,
                                    child: Text(team),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _team = value);
                          }
                        },
                      ),
                    ),
                  ),
                ],
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Date',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 18 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: isTablet ? 16 : 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
                      border: Border.all(color: AppColors.gold.withAlpha(78)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 18 : 16,
                          ),
                        ),
                        const Icon(Icons.calendar_today, color: AppColors.gold),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: isTablet ? 16 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              isTablet ? 10 : 8,
                            ),
                            side: const BorderSide(color: Colors.grey),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: isTablet ? 18 : 16,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          padding: EdgeInsets.symmetric(
                            vertical: isTablet ? 16 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              isTablet ? 10 : 8,
                            ),
                          ),
                        ),
                        child:
                            _isLoading
                                ? SizedBox(
                                  height: isTablet ? 24 : 20,
                                  width: isTablet ? 24 : 20,
                                  child: const CircularProgressIndicator(
                                    color: Colors.black,
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(
                                  'Submit',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: isTablet ? 18 : 16,
                                    fontWeight: FontWeight.bold,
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
      ),
    );
  }
}
