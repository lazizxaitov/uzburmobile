import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../formatters/uzbek_phone_input_formatter.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController(text: '+998 ');
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _phoneController.selection = TextSelection.collapsed(
      offset: _phoneController.text.length,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppState state) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final result = await state.registerCustomer(
      name: _nameController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (result.ok &&
        result.requiresOtp &&
        (result.requestToken?.isNotEmpty ?? false)) {
      final otp = await _showOtpDialog(result.phone ?? _phoneController.text);
      if (!mounted || otp == null) {
        setState(() => _submitting = false);
        return;
      }
      final confirmed = await state.registerCustomer(
        name: _nameController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        otp: otp,
        requestToken: result.requestToken ?? '',
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      if (!confirmed.ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              confirmed.error ?? 'Не удалось подтвердить регистрацию',
            ),
          ),
        );
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);
      return;
    }
    setState(() => _submitting = false);
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Не удалось создать аккаунт')),
      );
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text(l10n.register)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const Center(child: BrandLogo(height: 72)),
          const SizedBox(height: 14),
          _Card(
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: l10n.name,
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [UzbekPhoneInputFormatter()],
                  decoration: InputDecoration(
                    hintText: l10n.phone,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _submitting ? null : () => _submit(state),
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.createAccount,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.login),
            child: Text(l10n.haveAccount),
          ),
        ],
      ),
    );
  }

  Future<String?> _showOtpDialog(String phone) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    final l10n = AppLocalizations.of(context)!;
    String? errorText;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(l10n.smsConfirmation),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.smsCodeSentTo(phone),
                    style: Theme.of(dialogContext).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  _OtpDotsField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: () => setModalState(() => errorText = null),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorText!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    final otp = controller.text.replaceAll(RegExp(r'\D'), '');
                    if (otp.length != 6) {
                      setModalState(() => errorText = l10n.invalidSmsCode);
                      return;
                    }
                    Navigator.of(dialogContext).pop(otp);
                  },
                  child: Text(_confirmText(context)),
                ),
              ],
            );
          },
        );
      },
    );
    focusNode.dispose();
    controller.dispose();
    return result;
  }
}

class _OtpDotsField extends StatelessWidget {
  const _OtpDotsField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => focusNode.requestFocus(),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              final filled = controller.text.length > index;
              return Container(
                width: 40,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.bgMain,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: filled ? AppColors.primary : AppColors.secondary,
                  ),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: filled ? 10 : 6,
                  height: filled ? 10 : 6,
                  decoration: BoxDecoration(
                    color: filled
                        ? AppColors.primaryDark
                        : AppColors.textMain.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
          Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}

String _confirmText(BuildContext context) {
  return Localizations.localeOf(context).languageCode == 'uz'
      ? 'Tasdiqlash'
      : 'Подтвердить';
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
