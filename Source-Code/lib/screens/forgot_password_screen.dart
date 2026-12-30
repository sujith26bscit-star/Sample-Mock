import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../state/mendora_controller.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.controller,
    this.initialEmail = '',
  });

  final MendoraController controller;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

enum _ResetStep { enterEmail, verifyCode, setPassword, firebaseLinkSent, done }

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  _ResetStep _step = _ResetStep.enterEmail;
  bool _isBusy = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _errorMessage;
  String? _demoCodePreview;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  static final RegExp _emailRegex = RegExp(
    r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$',
  );

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail.trim());
    _newPasswordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _sendVerification() async {
    setState(() => _errorMessage = null);
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;

    setState(() => _isBusy = true);
    final email = _emailController.text.trim();
    final result = await widget.controller.sendPasswordReset(email);

    if (!mounted) return;
    setState(() => _isBusy = false);

    if (!result.success) {
      setState(
        () => _errorMessage =
            result.errorMessage ?? 'Could not send verification email.',
      );
      return;
    }

    _startResendCooldown();
    if (result.usedDemoFallback && result.verificationCodePreview != null) {
      setState(() {
        _demoCodePreview = result.verificationCodePreview;
        _codeController.clear();
        _step = _ResetStep.verifyCode;
      });
    } else {
      setState(() => _step = _ResetStep.firebaseLinkSent);
    }
  }

  Future<void> _resendCode() async {
    if (_resendSeconds > 0 || _isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    final result = await widget.controller.sendPasswordReset(
      _emailController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (result.success) {
      _startResendCooldown();
      setState(() => _demoCodePreview = result.verificationCodePreview);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new verification email has been sent.')),
      );
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  void _verifyCode() {
    setState(() => _errorMessage = null);
    if (!(_codeFormKey.currentState?.validate() ?? false)) return;

    final ok = widget.controller.verifyPasswordResetCode(
      email: _emailController.text.trim(),
      code: _codeController.text.trim(),
    );
    if (!ok) {
      setState(
        () => _errorMessage =
            'That verification code is incorrect or expired. Please check and try again.',
      );
      return;
    }

    setState(() => _step = _ResetStep.setPassword);
  }

  Future<void> _updatePassword() async {
    setState(() => _errorMessage = null);
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;

    setState(() => _isBusy = true);
    final result = await widget.controller.completePasswordReset(
      email: _emailController.text.trim(),
      code: _codeController.text.trim(),
      newPassword: _newPasswordController.text,
    );
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (!result.success) {
      setState(
        () => _errorMessage = result.errorMessage ?? 'Unable to reset password.',
      );
      return;
    }

    setState(() => _step = _ResetStep.done);
  }

  int get _stepIndicatorIndex {
    return switch (_step) {
      _ResetStep.enterEmail => 0,
      _ResetStep.verifyCode || _ResetStep.firebaseLinkSent => 1,
      _ResetStep.setPassword || _ResetStep.done => 2,
    };
  }

  int get _passwordStrength {
    final pwd = _newPasswordController.text;
    if (pwd.isEmpty) return 0;
    var score = 0;
    if (pwd.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(pwd) && RegExp(r'[a-z]').hasMatch(pwd)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(pwd)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(pwd)) score++;
    return score;
  }

  (String label, Color color, double value) _strengthMeta(int score) {
    return switch (score) {
      0 => ('', Colors.transparent, 0.0),
      1 => ('Weak', AppColors.danger, 0.25),
      2 => ('Fair', AppColors.warning, 0.50),
      3 => ('Good', AppColors.skyBlue, 0.75),
      _ => ('Strong', AppColors.success, 1.0),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ResetProgressBar(currentStep: _stepIndicatorIndex),
              const SizedBox(height: 24),
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.danger,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              switch (_step) {
                _ResetStep.enterEmail => _buildEmailStep(theme, colors),
                _ResetStep.verifyCode => _buildVerifyStep(theme, colors),
                _ResetStep.setPassword => _buildNewPasswordStep(theme, colors),
                _ResetStep.firebaseLinkSent =>
                  _buildFirebaseSentStep(theme, colors),
                _ResetStep.done => _buildDoneStep(theme, colors),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep(ThemeData theme, ColorScheme colors) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderIcon(icon: Icons.mark_email_read_outlined, colors: colors),
          const SizedBox(height: 16),
          Text('Forgot Your Password?', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Enter the email linked to your Mendora account. We’ll send a verification code or reset link.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _sendVerification(),
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'demo@mendora.app',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Enter your email address.';
                  if (!_emailRegex.hasMatch(email)) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _isBusy ? null : _sendVerification,
              child: _isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Send Verification Email'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyStep(ThemeData theme, ColorScheme colors) {
    final email = _emailController.text.trim();
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderIcon(icon: Icons.verified_user_outlined, colors: colors),
          const SizedBox(height: 16),
          Text('Verify Your Email', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Enter the 6-digit verification code sent to $email.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (_demoCodePreview != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.outline),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Demo verification code: $_demoCodePreview',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  TextFormField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      letterSpacing: 6,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      labelText: '6-digit code',
                      hintText: '000000',
                      counterText: '',
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.length != 6) {
                        return 'Enter the full 6-digit verification code.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _errorMessage = null;
                            _step = _ResetStep.enterEmail;
                          });
                        },
                        child: const Text('Change Email'),
                      ),
                      TextButton(
                        onPressed: _resendSeconds == 0 ? _resendCode : null,
                        child: Text(
                          _resendSeconds > 0
                              ? 'Resend in ${_resendSeconds}s'
                              : 'Resend Code',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _verifyCode,
              child: const Text('Verify Email'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewPasswordStep(ThemeData theme, ColorScheme colors) {
    final strength = _strengthMeta(_passwordStrength);
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderIcon(icon: Icons.lock_reset_rounded, colors: colors),
          const SizedBox(height: 16),
          Text('Set a New Password', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Email verified! Choose a strong password with at least 8 characters.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  TextFormField(
                    controller: _newPasswordController,
                    obscureText: _obscureNew,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'New Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _obscureNew = !_obscureNew),
                        icon: Icon(
                          _obscureNew
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'Password must be at least 8 characters.';
                      }
                      return null;
                    },
                  ),
                  if (_newPasswordController.text.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            child: LinearProgressIndicator(
                              value: strength.$3,
                              minHeight: 5,
                              backgroundColor: colors.primaryContainer,
                              color: strength.$2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          strength.$1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: strength.$2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _updatePassword(),
                    decoration: InputDecoration(
                      labelText: 'Confirm New Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscureConfirm = !_obscureConfirm,
                        ),
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value != _newPasswordController.text) {
                        return 'Passwords do not match.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _isBusy ? null : _updatePassword,
              child: const Text('Update Password'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFirebaseSentStep(ThemeData theme, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HeaderIcon(icon: Icons.mark_email_read_rounded, colors: colors),
        const SizedBox(height: 16),
        Text('Check Your Inbox', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Firebase sent a password reset verification link to ${_emailController.text.trim()}. Open the link to choose your new password.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to Sign In'),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: _resendSeconds == 0 ? _resendCode : null,
            child: Text(
              _resendSeconds > 0
                  ? 'Resend in ${_resendSeconds}s'
                  : 'Resend Verification Email',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDoneStep(ThemeData theme, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: AppColors.successSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text('Password Updated', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Your email has been verified and your password is updated. You can now sign in with your new password.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(_emailController.text.trim()),
            child: const Text('Back to Sign In'),
          ),
        ),
      ],
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, required this.colors});

  final IconData icon;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline),
      ),
      child: Icon(icon, size: 28, color: colors.primary),
    );
  }
}

class _ResetProgressBar extends StatelessWidget {
  const _ResetProgressBar({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    const labels = ['Email', 'Verify', 'Reset'];
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= currentStep ? colors.primary : colors.outline,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${i + 1}. ${labels[i]}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: i <= currentStep
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: i == currentStep
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          if (i < labels.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
