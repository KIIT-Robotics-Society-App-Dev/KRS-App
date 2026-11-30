import 'dart:async';

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_helper.dart';
import '../providers/auth_provider.dart';

class WaitingPage extends StatefulWidget {
  const WaitingPage({
    super.key,
    this.pollInterval = const Duration(seconds: 60),
  });

  final Duration pollInterval;

  @override
  State<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage>
    with TickerProviderStateMixin {
  bool _isApproved = false;
  bool _showButton = false;
  bool _isDeactivated = false;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  Timer? _pollTimer;
  Completer<void>? _pollWaitCompleter;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _pollAccountStatus();
  }

  Future<void> _pollAccountStatus() async {
    final authProvider = context.read<AuthProvider>();

    while (mounted && !_isApproved && !_isDeactivated) {
      final result = await authProvider.checkAuthStatus();
      if (!mounted) return;

      bool shouldReturnToLogin = false;
      bool stopPolling = false;

      result.fold(
        onFailure: (failure) {
          if (failure is UnauthorizedFailure) {
            shouldReturnToLogin = true;
          }
          // Transient network/server failures simply wait for the next poll.
        },
        onSuccess: (user) {
          if (user == null) {
            shouldReturnToLogin = true;
          } else if (user.status == 'active') {
            stopPolling = true;
            _onApproved();
          } else if (user.status == 'inactive') {
            stopPolling = true;
            _onDeactivated();
          }
        },
      );

      if (shouldReturnToLogin) {
        if (mounted) {
          await Navigator.pushReplacementNamed(context, AppRoutes.login);
        }
        return;
      }

      if (stopPolling) break;
      await _waitForNextPoll();
    }
  }

  Future<void> _waitForNextPoll() {
    _pollTimer?.cancel();
    final completer = Completer<void>();
    _pollWaitCompleter = completer;
    _pollTimer = Timer(widget.pollInterval, () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  Future<void> _onApproved() async {
    setState(() => _isApproved = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _showButton = true);
    await _fadeController.forward();
  }

  Future<void> _onDeactivated() async {
    setState(() {
      _isDeactivated = true;
      _showButton = true;
    });
    await _fadeController.forward();
    await ToastHelper.error(
      'Your account has been deactivated. Contact admin.',
    );
  }

  Future<void> _logoutAndReturnToLogin() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      await Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  String _getTitle() {
    if (_isDeactivated) return 'Account Deactivated';
    if (_isApproved) return 'Account Approved!';
    return 'Waiting for Approval';
  }

  String _getDescription() {
    if (_isDeactivated) {
      return 'Your account has been deactivated by the admin team. Please contact support for assistance.';
    }
    if (_isApproved) {
      return 'Your account has been reviewed and approved by our admin team. Please login again to access the app.';
    }
    return 'Your account is currently being reviewed by our administrators. You will receive access once your account is approved.';
  }

  Color _getTitleColor() {
    if (_isDeactivated) return Colors.red[700]!;
    if (_isApproved) return Colors.green[700]!;
    return Colors.grey[700]!;
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    if (_pollWaitCompleter != null && !_pollWaitCompleter!.isCompleted) {
      _pollWaitCompleter!.complete();
    }
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0, backgroundColor: AppColors.background),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              SizedBox(
                height: 200,
                width: 200,
                child:
                    _isApproved
                        ? Lottie.asset(
                          'assets/loader_1.json',
                          repeat: false,
                          animate: true,
                        )
                        : _isDeactivated
                        ? Icon(
                          Icons.error_outline,
                          size: 100,
                          color: Colors.red[400],
                        )
                        : Lottie.asset(
                          'assets/loader_2.json',
                          repeat: true,
                          animate: true,
                        ),
              ),
              const SizedBox(height: 32),
              Text(
                _getTitle(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getTitleColor(),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                _getDescription(),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (!_isApproved && !_isDeactivated)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.asset(
                      'assets/loader.json',
                      repeat: true,
                      width: s.width * 0.1,
                    ),
                    Text(
                      'Reviewing your account...',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              const Spacer(flex: 2),
              if (_showButton)
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _logoutAndReturnToLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isDeactivated ? Colors.red[600] : AppColors.gold,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.login_rounded),
                          const SizedBox(width: 8),
                          Text(
                            'Login Again',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (!_showButton && !_isApproved && !_isDeactivated)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _logoutAndReturnToLogin,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.gold, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Logout',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
