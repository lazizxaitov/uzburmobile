import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../formatters/uzbek_phone_input_formatter.dart';
import '../../routing/app_router.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../utils/layout.dart';
import '../../widgets/app_backdrop.dart';
import '../../widgets/brand_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  String? _phoneError, _passwordError;

  Future<void> _submit(AppState state) async {
    if (_submitting) return;
    final uz = Localizations.localeOf(context).languageCode == 'uz';
    setState(() {
      _phoneError = AppState.validPhone(_loginController.text)
          ? null
          : (uz
                ? 'Telefon raqamini to‘liq kiriting'
                : 'Введите номер телефона полностью');
      _passwordError = _passwordController.text.trim().isNotEmpty
          ? null
          : (uz ? 'Parolni kiriting' : 'Введите пароль');
    });
    if (_phoneError != null || _passwordError != null) return;
    setState(() => _submitting = true);
    final result = await state.loginCustomer(
      phone: _loginController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Не удалось выполнить вход')),
      );
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (r) => false);
  }

  @override
  void initState() {
    super.initState();
    _loginController.text = '+998 ';
    _loginController.selection = TextSelection.collapsed(
      offset: _loginController.text.length,
    );
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = AppStateScope.of(context);
    final horizontalPadding = AppLayout.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text(l10n.login)),
      body: AppBackdrop(
        topGlowAlignment: Alignment.topRight,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            16,
            horizontalPadding,
            24,
          ),
          children: [
            const Center(child: BrandLogo(height: 72)),
            const SizedBox(height: 14),
            Text(
              l10n.loginToGetBonuses,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMain.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 18),
            _Card(
              child: Column(
                children: [
                  TextField(
                    controller: _loginController,
                    onChanged: (_) => setState(() => _phoneError = null),
                    keyboardType: TextInputType.phone,
                    inputFormatters: [UzbekPhoneInputFormatter()],
                    decoration: InputDecoration(
                      errorText: _phoneError,
                      hintText: l10n.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    onChanged: (_) => setState(() => _passwordError = null),
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      errorText: _passwordError,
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
                              l10n.continueLabel,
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
              onPressed: () => Navigator.of(
                context,
              ).pushReplacementNamed(AppRoutes.register),
              child: Text(l10n.noAccount),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgWhite.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6)),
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
