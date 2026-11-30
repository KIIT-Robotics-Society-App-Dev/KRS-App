import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/search_bar_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/mom.dart';
import '../providers/mom_provider.dart';
import 'mom_detail_page.dart';
import 'upload_mom_page.dart';

class MoMViewPage extends StatefulWidget {
  const MoMViewPage({super.key, this.connectivityService});

  final ConnectivityService? connectivityService;

  @override
  State<MoMViewPage> createState() => _MoMViewPageState();
}

class _MoMViewPageState extends State<MoMViewPage> {
  late final ConnectivityService _connectivityService =
      widget.connectivityService ?? sl<ConnectivityService>();
  bool _isConnected = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedDate = '';
  String _selectedType = 'All';
  String _selectedDomain = 'All';
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initData());
  }

  Future<void> _initConnectivity() async {
    final connected = await _connectivityService.isConnected();
    if (mounted) {
      setState(() => _isConnected = connected);
    }
    _connectivitySubscription = _connectivityService.connectivityStream.listen((
      results,
    ) {
      final wasConnected = _isConnected;
      final isNowConnected = !results.contains(ConnectivityResult.none);
      if (mounted) {
        setState(() => _isConnected = isNowConnected);
      }
      if (!wasConnected && isNowConnected) {
        Future<void>.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.read<MoMProvider>().loadMoMs();
          }
        });
      }
    });
  }

  Future<void> _initData() async {
    final authProvider = context.read<AuthProvider>();
    final user =
        authProvider.currentUser ?? await authProvider.loadCachedUser();
    if (mounted) {
      setState(() => _isAdmin = user?.isAdmin ?? false);
    }
    if (mounted) {
      await context.read<MoMProvider>().loadMoMs();
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _navigateToUpload() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const UploadMoMPage()),
    );
    if (result == true && mounted) {
      await context.read<MoMProvider>().loadMoMs();
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.gold,
              surface: AppColors.cardDark,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.cardDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = DateFormatter.toIsoDateOnly(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Text(
                'MOM DETAILS',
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
                  Icons.description,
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
          child:
              _isConnected
                  ? Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: screenWidth * 0.01,
                          left: screenWidth * 0.04,
                          right: screenWidth * 0.04,
                          bottom: screenWidth * 0.02,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SearchBarField(
                                controller: _searchController,
                                onChanged:
                                    (value) =>
                                        setState(() => _searchQuery = value),
                                placeholder: 'Search MoMs by title',
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            GestureDetector(
                              onTap: () => _pickDate(context),
                              child: Container(
                                padding: EdgeInsets.all(isTablet ? 12 : 10),
                                decoration: BoxDecoration(
                                  color: AppColors.cardDark,
                                  borderRadius: BorderRadius.circular(
                                    isTablet ? 10 : 8,
                                  ),
                                  border: Border.all(
                                    color: AppColors.gold,
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.gold,
                                  size: isTablet ? 28 : 24,
                                ),
                              ),
                            ),
                            if (_selectedDate.isNotEmpty)
                              IconButton(
                                icon: Icon(
                                  Icons.close,
                                  color: AppColors.gold,
                                  size: isTablet ? 24 : 20,
                                ),
                                tooltip: 'Clear date',
                                onPressed:
                                    () => setState(() => _selectedDate = ''),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildFilterDropdown(
                                value: _selectedType,
                                items: ['All', ...AppConstants.meetingTypes],
                                hint: 'Meeting Type',
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedType = value);
                                  }
                                },
                                isTablet: isTablet,
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Expanded(
                              child: _buildFilterDropdown(
                                value: _selectedDomain,
                                items: ['All', ...AppConstants.domains],
                                hint: 'Domain',
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedDomain = value);
                                  }
                                },
                                isTablet: isTablet,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Expanded(
                        child: Consumer<MoMProvider>(
                          builder: (context, provider, _) {
                            return Skeletonizer(
                              enabled: provider.isLoading,
                              child:
                                  provider.isLoading
                                      ? _buildSkeletonList(
                                        screenWidth,
                                        screenHeight,
                                        isTablet,
                                      )
                                      : _buildMoMsList(
                                        context,
                                        provider,
                                        screenWidth,
                                        screenHeight,
                                        isTablet,
                                      ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                  : _buildNoInternetView(screenWidth, screenHeight, isTablet),
        ),
        floatingActionButton:
            _isAdmin && _isConnected
                ? FloatingActionButton(
                  onPressed: _navigateToUpload,
                  backgroundColor: AppColors.gold,
                  shape: const CircleBorder(),
                  child: Icon(
                    Icons.add,
                    color: Colors.black,
                    size: isTablet ? 32 : 28,
                  ),
                )
                : null,
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
    required bool isTablet,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
        border: Border.all(color: Colors.grey.withAlpha(128), width: 1),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        dropdownColor: AppColors.background,
        style: TextStyle(color: Colors.white, fontSize: isTablet ? 14 : 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: isTablet ? 14 : 12,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 16 : 12,
            vertical: isTablet ? 16 : 12,
          ),
        ),
        iconEnabledColor: AppColors.gold,
        isExpanded: true,
        items:
            items
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      item,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 14 : 12,
                      ),
                    ),
                  ),
                )
                .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSkeletonList(
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      itemCount: 6,
      itemBuilder: (_, __) {
        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.02),
          padding: EdgeInsets.all(screenWidth * 0.04),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
            border: Border.all(color: Colors.grey.withAlpha(78), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: isTablet ? 24 : 20,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 8),
              Container(
                width: screenWidth * 0.4,
                height: isTablet ? 16 : 14,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: isTablet ? 14 : 12,
                color: Colors.grey[300],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMoMsList(
    BuildContext context,
    MoMProvider provider,
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    final filteredList = provider.filterMoMsAdvanced(
      titleQuery: _searchQuery,
      dateQuery: _selectedDate,
      selectedType: _selectedType,
      selectedDomain: _selectedDomain,
    );

    if (filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: isTablet ? 120 : 80,
              color: Colors.grey[400],
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              provider.error ?? 'No MoMs found',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: isTablet ? 20 : 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final mom = filteredList[index];
        return _MoMCard(
          mom: mom,
          screenWidth: screenWidth,
          screenHeight: screenHeight,
          isTablet: isTablet,
          onTap: () {
            Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => MoMDetailPage(mom: mom)),
            );
          },
        );
      },
    );
  }

  Widget _buildNoInternetView(
    double screenWidth,
    double screenHeight,
    bool isTablet,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/no_internet.svg',
            width: screenWidth * 0.5,
            height: screenHeight * 0.3,
          ),
          SizedBox(height: screenHeight * 0.03),
          Text(
            'Not Connected to Internet',
            style: TextStyle(
              fontSize: isTablet ? 24 : 20,
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            'Please check your connection and try again',
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              color: Colors.grey[400],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MoMCard extends StatelessWidget {
  const _MoMCard({
    required this.mom,
    required this.screenWidth,
    required this.screenHeight,
    required this.isTablet,
    required this.onTap,
  });

  final MoM mom;
  final double screenWidth;
  final double screenHeight;
  final bool isTablet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isScrum = mom.meetingType.toLowerCase() == 'scrum';

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.02),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.cardDark, Color(0xff0A1A35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
        border: Border.all(color: AppColors.gold.withAlpha(51), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(isTablet ? 16 : 12),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        mom.title,
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: isTablet ? 18 : 15,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 14 : 10,
                        vertical: isTablet ? 8 : 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.gold.withAlpha(26),
                            AppColors.gold.withAlpha(51),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.gold.withAlpha(128),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        mom.meetingType,
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: isTablet ? 12 : 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.008),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.grey[500],
                      size: isTablet ? 14 : 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      mom.date,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: isTablet ? 13 : 11,
                      ),
                    ),
                    if (mom.date.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[600],
                          shape: BoxShape.circle,
                        ),
                      ),
                    Icon(
                      Icons.person_outline,
                      color: Colors.grey[500],
                      size: isTablet ? 14 : 12,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        mom.uploadedBy,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: isTablet ? 13 : 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (!isScrum && mom.domains.isNotEmpty) ...[
                  SizedBox(height: screenHeight * 0.015),
                  Container(
                    padding: EdgeInsets.all(isTablet ? 12 : 10),
                    decoration: BoxDecoration(
                      color: AppColors.background.withAlpha(128),
                      borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
                      border: Border.all(
                        color: Colors.grey.withAlpha(51),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(isTablet ? 6 : 4),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withAlpha(26),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.groups_3_rounded,
                            color: AppColors.gold,
                            size: isTablet ? 16 : 14,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            mom.domains.join(' • '),
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: isTablet ? 12 : 10,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
