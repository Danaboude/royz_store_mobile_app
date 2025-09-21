import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/auth_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key});

  @override
  State<LoginRegisterPage> createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> with SingleTickerProviderStateMixin {
  bool isLogin = true;
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  String loginIdentifier = '';
  String loginPassword = '';
  String regName = '';
  String regEmail = '';
  String regPhone = '';
  String regAddress = '';
  String regPassword = '';
  String regConfirmPassword = '';
  bool loginObscure = true;
  bool regObscure = true;
  bool regConfirmObscure = true;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: BlocProvider.of<AuthBloc>(context, listen: false),
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            _LoginRegisterPageContent(
              isLogin: isLogin,
              loginFormKey: _loginFormKey,
              registerFormKey: _registerFormKey,
              loginIdentifier: loginIdentifier,
              loginPassword: loginPassword,
              regName: regName,
              regEmail: regEmail,
              regPhone: regPhone,
              regAddress: regAddress,
              regPassword: regPassword,
              loginObscure: loginObscure,
              regObscure: regObscure,
              regConfirmPassword: regConfirmPassword,
              regConfirmObscure: regConfirmObscure,
              onLoginObscureChanged: (v) => setState(() => loginObscure = v),
              onRegObscureChanged: (v) => setState(() => regObscure = v),
              onRegConfirmObscureChanged: (v) => setState(() => regConfirmObscure = v),
              onIsLoginChanged: (v) => setState(() => isLogin = v),
              onLoginIdentifierChanged: (v) => setState(() => loginIdentifier = v),
              onLoginPasswordChanged: (v) => setState(() => loginPassword = v),
              onRegNameChanged: (v) => setState(() => regName = v),
              onRegEmailChanged: (v) => setState(() => regEmail = v),
              onRegPhoneChanged: (v) => setState(() => regPhone = v),
              onRegAddressChanged: (v) => setState(() => regAddress = v),
              onRegPasswordChanged: (v) => setState(() => regPassword = v),
              onRegConfirmPasswordChanged: (v) => setState(() => regConfirmPassword = v),
            ),
            Positioned(
              top: 32,
              right: 24,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.close_rounded, size: 28, color: Color(0xFF2C2C54)),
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

class _LoginRegisterPageContent extends StatelessWidget {
  final bool isLogin;
  final GlobalKey<FormState> loginFormKey;
  final GlobalKey<FormState> registerFormKey;
  final String loginIdentifier;
  final String loginPassword;
  final String regName;
  final String regEmail;
  final String regPhone;
  final String regAddress;
  final String regPassword;
  final String regConfirmPassword;
  final bool loginObscure;
  final bool regObscure;
  final bool regConfirmObscure;
  final ValueChanged<bool> onLoginObscureChanged;
  final ValueChanged<bool> onRegObscureChanged;
  final ValueChanged<bool> onRegConfirmObscureChanged;
  final ValueChanged<bool> onIsLoginChanged;
  final ValueChanged<String> onLoginIdentifierChanged;
  final ValueChanged<String> onLoginPasswordChanged;
  final ValueChanged<String> onRegNameChanged;
  final ValueChanged<String> onRegEmailChanged;
  final ValueChanged<String> onRegPhoneChanged;
  final ValueChanged<String> onRegAddressChanged;
  final ValueChanged<String> onRegPasswordChanged;
  final ValueChanged<String> onRegConfirmPasswordChanged;

  const _LoginRegisterPageContent({
    required this.isLogin,
    required this.loginFormKey,
    required this.registerFormKey,
    required this.loginIdentifier,
    required this.loginPassword,
    required this.regName,
    required this.regEmail,
    required this.regPhone,
    required this.regAddress,
    required this.regPassword,
    required this.regConfirmPassword,
    required this.loginObscure,
    required this.regObscure,
    required this.regConfirmObscure,
    required this.onLoginObscureChanged,
    required this.onRegObscureChanged,
    required this.onRegConfirmObscureChanged,
    required this.onIsLoginChanged,
    required this.onLoginIdentifierChanged,
    required this.onLoginPasswordChanged,
    required this.onRegNameChanged,
    required this.onRegEmailChanged,
    required this.onRegPhoneChanged,
    required this.onRegAddressChanged,
    required this.onRegPasswordChanged,
    required this.onRegConfirmPasswordChanged,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 400;
    final isTablet = width > 600;
    final cardWidth = isTablet ? 500.0 : width * 0.95;
    final padding = isSmall ? 12.0 : 24.0;
    final logoSize = isSmall ? 60.0 : 80.0;
    final fontFamily = 'Tajawal, sans-serif';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo with Hero animation
                Hero(
                  tag: 'app_logo',
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.asset(
                        'assets/images/royz.png',
                        width: logoSize,
                        height: logoSize,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                // Title
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                  child: Text(
                    isLogin ? tr('auth.login') : tr('auth.signup'),
                    key: ValueKey(isLogin),
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontWeight: FontWeight.bold,
                      fontSize: isSmall ? 22 : 28,
                      color: const Color(0xFF2C2C54),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Tab Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _TabButton(
                      text: tr('auth.login'),
                      selected: isLogin,
                      onTap: () => onIsLoginChanged(true),
                    ),
                    const SizedBox(width: 16),
                    _TabButton(
                      text:  tr('auth.signup'),
                      selected: !isLogin,
                      onTap: () => onIsLoginChanged(false),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                BlocConsumer<AuthBloc, AuthState>(
                  listener: (context, state) {
                    if (state is Authenticated) {
                      Navigator.pop(context);
                    }
                  },
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return const LinearProgressIndicator();
                    }
                    String? errorMsg;
                    if (state is Unauthenticated && state.error != null) {
                      errorMsg = state.error;
                    }
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, anim) => SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.1),
                          end: Offset.zero,
                        ).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Column(
                        key: ValueKey(isLogin),
                        children: [
                          if (errorMsg != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                errorMsg,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          if (isLogin)
                            Form(
                              key: loginFormKey,
                              child: Column(
                                children: [
                                  _RoundedTextField(
                                    label: tr('auth.emailOrPhone'),
                                    onChanged: onLoginIdentifierChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter email or phone' : null,
                                  ),
                                  const SizedBox(height: 14),
                                  _RoundedTextField(
                                    label: tr('auth.password'),
                                    obscureText: loginObscure,
                                    onChanged: onLoginPasswordChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter password' : null,
                                    suffixIcon: IconButton(
                                      icon: Icon(loginObscure ? Icons.visibility : Icons.visibility_off),
                                      onPressed: () => onLoginObscureChanged(!loginObscure),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  AnimatedScale(
                                    scale: 1.0,
                                    duration: const Duration(milliseconds: 300),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          if (loginFormKey.currentState?.validate() ?? false) {
                                            context.read<AuthBloc>().add(LoginRequested(loginIdentifier, loginPassword));
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 16),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                          backgroundColor: const Color(0xFF2C2C54),
                                          elevation: 6,
                                        ),
                                        child: Text(tr('auth.login'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Form(
                              key: registerFormKey,
                              child: Column(
                                children: [
                                  _RoundedTextField(
                                    label: tr('auth.fullName'),
                                    onChanged: onRegNameChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter your name' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  _RoundedTextField(
                                    label: tr('auth.email'),
                                    onChanged: onRegEmailChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter your email' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  _RoundedTextField(
                                    label: tr('auth.phone'),
                                    onChanged: onRegPhoneChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter your phone' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  _RoundedTextField(
                                    label: tr('auth.address'),
                                    onChanged: onRegAddressChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter your address' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  _RoundedTextField(
                                    label: tr('auth.password'),
                                    obscureText: regObscure,
                                    onChanged: onRegPasswordChanged,
                                    validator: (v) => v == null || v.isEmpty ? 'Enter password' : null,
                                    suffixIcon: IconButton(
                                      icon: Icon(regObscure ? Icons.visibility : Icons.visibility_off),
                                      onPressed: () => onRegObscureChanged(!regObscure),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _RoundedTextField(
                                    label: tr('auth.confirmPassword'),
                                    obscureText: regConfirmObscure,
                                    onChanged: onRegConfirmPasswordChanged,
                                    validator: (v) {
                                      if (v == null || v.isEmpty) return tr('auth.confirmYourPassword');
                                      if (v != regPassword) return tr('auth.passwordsDoNotMatch');
                                      return null;
                                    },
                                    suffixIcon: IconButton(
                                      icon: Icon(regConfirmObscure ? Icons.visibility : Icons.visibility_off),
                                      onPressed: () => onRegConfirmObscureChanged(!regConfirmObscure),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  AnimatedScale(
                                    scale: 1.0,
                                    duration: const Duration(milliseconds: 300),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          if (registerFormKey.currentState?.validate() ?? false) {
                                            context.read<AuthBloc>().add(RegisterRequested(regName, regEmail, regPassword,regAddress,regPhone));
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 16),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                          backgroundColor: const Color(0xFF2C2C54),
                                          elevation: 6,
                                        ),
                                        child: Text(tr('auth.signup'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                  child: isLogin
                      ? TextButton(
                          key: const ValueKey('forgot'),
                          onPressed: () async {
                            await showDialog(
                              context: context,
                              builder: (context) => const _ForgotPasswordDialog(),
                            );
                          },
                          child: Text(
                            tr('auth.forgotPassword'),
                            style: const TextStyle(color: Color(0xFF2C2C54), fontWeight: FontWeight.bold),
                          ),
                        )
                      : TextButton(
                          key: const ValueKey('switch'),
                          onPressed: () => onIsLoginChanged(!isLogin),
                          child: Text(
                            tr('auth.alreadyHaveAccount'),
                            style: const TextStyle(color: Color(0xFF2C2C54), fontWeight: FontWeight.bold),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundedTextField extends StatelessWidget {
  final String label;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  const _RoundedTextField({
    required this.label,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: obscureText,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        filled: true,
        fillColor: Colors.grey[50],
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 28),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFF8C291) : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: const Color(0xFFF8C291).withOpacity(0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            color: selected ? const Color(0xFF2C2C54) : Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
          child: Text(text),
        ),
      ),
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog();
  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  bool _submitted = false;
  bool _loading = false;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SizedBox(
          width: 320,
          child: _submitted
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 48),
                    const SizedBox(height: 16),
                    Text(tr('auth.resetLinkSent'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        backgroundColor: const Color(0xFF2C2C54),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
                      ),
                      child: Text(tr('auth.close')),
                    ),
                  ],
                )
              : Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(tr('auth.resetPassword'),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 18),
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: tr('auth.email'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v == null || v.isEmpty ? tr('auth.enterEmail') : null,
                        onChanged: (v) => _email = v,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _loading
                              ? null
                              : () async {
                                  if (_formKey.currentState?.validate() ?? false) {
                                    setState(() => _loading = true);
                                    await Future.delayed(const Duration(seconds: 1)); // Simulate API call
                                    setState(() {
                                      _loading = false;
                                      _submitted = true;
                                    });
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            backgroundColor: const Color(0xFF2C2C54),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(tr('auth.sendResetLink'), style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
 