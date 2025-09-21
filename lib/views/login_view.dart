import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../viewmodels/login_cubit.dart';
import 'dashboard_view.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _emailFocused = false;
  bool _passwordFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale; // Ensures rebuild on language change
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 400;
    final isTablet = width > 600;
    final cardWidth = isTablet ? 420.0 : width * 0.95;
    final padding = isSmall ? 12.0 : 24.0;
    final logoSize = isSmall ? 60.0 : 80.0;
    const mainColor = Color(0xFF2C2C54);
    const accentColor = Color(0xFFF8C291);

    return BlocProvider(
      create: (_) => LoginCubit(),
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Scaffold(
          backgroundColor: Colors.grey[100],
          body: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.topRight,
                    child: _LanguageSwitcher(),
                  ),
                  const SizedBox(height: 16),
                  SlideTransition(
                    position: _slideAnim,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                      width: cardWidth,
                      padding: EdgeInsets.all(padding),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(36),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: BlocConsumer<LoginCubit, LoginState>(
                        listener: (context, state) async {
                          if (state is LoginSuccess) {
                            if (context.mounted) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => const DashboardView()),
                              );
                            }
                          } else if (state is LoginError) {
                            if (context.mounted) {
                              final errorMsg = state.message.contains('Access denied')
                                  ? trWarn('accessDenied')
                                  : trWarn(state.message);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(errorMsg)),
                              );
                            }
                          }
                        },
                        builder: (context, state) {
                          return Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Remove the logo image
                                // Text(
                                //   'adminLogin'.tr(),
                                //   textAlign: TextAlign.center,
                                //   style: TextStyle(
                                //     fontFamily: 'Tajawal',
                                //     fontWeight: FontWeight.bold,
                                //     fontSize: isSmall ? 22 : 28,
                                //     color: mainColor,
                                //   ),
                                // ),
                                // const SizedBox(height: 32),
                                Text(
                                  trWarn('adminLogin'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Tajawal',
                                    fontWeight: FontWeight.bold,
                                    fontSize: isSmall ? 22 : 28,
                                    color: mainColor,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Focus(
                                  onFocusChange: (hasFocus) => setState(() => _emailFocused = hasFocus),
                                  child: _RoundedTextField(
                                    label: trWarn('email'),
                                    controller: _emailController,
                                    prefixIcon: Icons.email,
                                    validator: (value) => value == null || value.isEmpty ? trWarn('enterEmail') : null,
                                    focused: _emailFocused,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Focus(
                                  onFocusChange: (hasFocus) => setState(() => _passwordFocused = hasFocus),
                                  child: _RoundedTextField(
                                    label: trWarn('password'),
                                    controller: _passwordController,
                                    prefixIcon: Icons.lock,
                                    obscureText: _obscurePassword,
                                    validator: (value) => value == null || value.isEmpty ? trWarn('enterPassword') : null,
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                    ),
                                    focused: _passwordFocused,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                if (state is LoginError)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(state.message, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                                  ),
                                AnimatedScale(
                                  scale: 1.0,
                                  duration: const Duration(milliseconds: 300),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                        backgroundColor: mainColor,
                                        elevation: 6,
                                      ),
                                      onPressed: state is LoginLoading
                                          ? null
                                          : () {
                                              if (_formKey.currentState?.validate() ?? false) {
                                                context.read<LoginCubit>().login(
                                                      _emailController.text.trim(),
                                                      _passwordController.text,
                                                    );
                                              }
                                            },
                                      child: state is LoginLoading
                                          ? const CircularProgressIndicator(color: Colors.white)
                                          : Text(trWarn('login'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18,color: Colors.white)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundedTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final bool focused;
  const _RoundedTextField({
    required this.label,
    required this.controller,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.focused = false,
  });
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: focused
            ? [
                BoxShadow(
                  color: const Color(0xFFF8C291).withOpacity(0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        style: const TextStyle(fontFamily: 'Tajawal', color: Color(0xFF2C2C54)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: focused ? const Color(0xFF2C2C54) : Colors.grey[700],
            fontWeight: focused ? FontWeight.bold : FontWeight.normal,
          ),
          prefixIcon: Icon(prefixIcon, color: focused ? const Color(0xFF2C2C54) : Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.grey[300]!)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.grey[300]!)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Color(0xFF2C2C54), width: 2)),
          filled: true,
          fillColor: Colors.white,
          suffixIcon: suffixIcon,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }
}

class _LanguageSwitcher extends StatefulWidget {
  @override
  State<_LanguageSwitcher> createState() => _LanguageSwitcherState();
}

class _LanguageSwitcherState extends State<_LanguageSwitcher> {
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.only(right: 24.0, top: 8.0),
      child: GestureDetector(
        onTap: () async {
          final newLocale = isArabic ? const Locale('en') : const Locale('ar');
          await context.setLocale(newLocale);
          setState(() {});
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C54),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            isArabic ? 'EN' : 'AR',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
} 