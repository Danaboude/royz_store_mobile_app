import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/orders_bloc.dart';
import 'login_register_page.dart';
import 'widgets/info_page.dart'; // Correct import for InfoPage
import 'change_password_page.dart'; // Added import for ChangePasswordPage
import 'orders_page.dart'; // Added import for OrdersPage

class CustomerProfilePage extends StatelessWidget {
  const CustomerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 400;
    final buttonFontSize = isSmall ? 15.0 : 17.0;
    final buttonPadding = isSmall ? 12.0 : 18.0;
    final buttonSpacing = isSmall ? 10.0 : 16.0;
    final buttonRadius = isSmall ? 16.0 : 22.0;

    return BlocProvider(
      create: (_) => AuthBloc()..add(AppStarted()),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isLoggedIn = state is Authenticated;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: [
                if (state is AuthLoading) const LinearProgressIndicator(),
                if (state is Unauthenticated && state.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      state.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (isLoggedIn) ...[
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: state.user['profile_image'] != null
                        ? NetworkImage(state.user['profile_image'])
                        : null,
                    child: state.user['profile_image'] == null
                        ? const Icon(Icons.person, size: 48)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      state.user['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      state.user['email'] ?? '',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ProfileSettingsList(
                    isLoggedIn: true,
                    buttonFontSize: buttonFontSize,
                    buttonPadding: buttonPadding,
                    buttonSpacing: buttonSpacing,
                    buttonRadius: buttonRadius,
                    onLogout: () {
                      context.read<AuthBloc>().add(LogoutRequested());
                    },
                    onInfoPage: (infoType) {
                      _openInfoPage(context, infoType);
                    },
                  ),
                ] else ...[
                  const Icon(
                    Icons.person_outline,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      tr('auth.login'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  if (state is Unauthenticated)
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      width: width,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final authBloc = BlocProvider.of<AuthBloc>(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: authBloc,
                                child: const LoginRegisterPage(),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: Text(tr('auth.login')),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  _ProfileSettingsList(
                    isLoggedIn: false,
                    buttonFontSize: buttonFontSize,
                    buttonPadding: buttonPadding,
                    buttonSpacing: buttonSpacing,
                    buttonRadius: buttonRadius,
                    onInfoPage: (infoType) {
                      _openInfoPage(context, infoType);
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _openInfoPage(BuildContext context, String infoType) {
    // infoType: 'about', 'privacy', 'return', 'faq'
    String titleKey = '';
    String bodyKey = '';
    String? body2Key;
    IconData? icon;
    switch (infoType) {
      case 'about':
        titleKey = 'infoPages.about.title';
        bodyKey = 'infoPages.about.body';
        body2Key = 'infoPages.about.about2';
        icon = Icons.info_outline_rounded;
        break;
      case 'privacy':
        titleKey = 'infoPages.privacy.title';
        bodyKey = 'infoPages.privacy.body';
        body2Key = 'infoPages.privacy.privacy2';
        icon = Icons.privacy_tip_rounded;
        break;
      case 'return':
        titleKey = 'infoPages.return.title';
        bodyKey = 'infoPages.return.body';
        icon = Icons.assignment_return_rounded;
        break;
      case 'faq':
        titleKey = 'infoPages.faq.title';
        bodyKey = 'infoPages.faq.body';
        icon = Icons.help_outline_rounded;
        break;
    }
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => InfoPage(
          titleKey: titleKey,
          bodyKey: bodyKey,
          body2Key: body2Key,
          icon: icon,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }
}

class _ProfileSettingsList extends StatelessWidget {
  final bool isLoggedIn;
  final double buttonFontSize;
  final double buttonPadding;
  final double buttonSpacing;
  final double buttonRadius;
  final VoidCallback? onLogout;
  final void Function(String infoType)? onInfoPage;
  const _ProfileSettingsList({
    required this.isLoggedIn,
    required this.buttonFontSize,
    required this.buttonPadding,
    required this.buttonSpacing,
    required this.buttonRadius,
    this.onLogout,
    this.onInfoPage,
  });

  @override
  Widget build(BuildContext context) {
    final List<_ProfileOption> options = [
      _ProfileOption(
        icon: Icons.info_outline_rounded,
        labelBuilder: () => tr('settings.aboutUs'),
        onTap: () => onInfoPage?.call('about'),
      ),
      _ProfileOption(
        icon: Icons.privacy_tip_rounded,
        labelBuilder: () => tr('settings.privacyPolicy'),
        onTap: () => onInfoPage?.call('privacy'),
      ),
      _ProfileOption(
        icon: Icons.assignment_return_rounded,
        labelBuilder: () => tr('settings.returnPolicy'),
        onTap: () => onInfoPage?.call('return'),
      ),
      _ProfileOption(
        icon: Icons.help_outline_rounded,
        labelBuilder: () => tr('settings.faq'),
        onTap: () => onInfoPage?.call('faq'),
      ),
    ];
    if (isLoggedIn) {
      options.addAll([
        _ProfileOption(
          icon: Icons.lock_reset_rounded,
          labelBuilder: () => tr('settings.changePassword'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
            );
          },
        ),
        _ProfileOption(
          icon: Icons.shopping_bag_rounded,
          labelBuilder: () => tr('settings.myOrders'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BlocProvider(
                  create: (_) => OrdersBloc(),
                  child: const OrdersPage(),
                ),
              ),
            );
          },
        ),
        _ProfileOption(
          icon: Icons.logout_rounded,
          labelBuilder: () => tr('settings.logout'),
          onTap: onLogout ?? () {},
        ),
      ]);
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: buttonPadding,
        vertical: buttonSpacing,
      ),
      itemCount: options.length,
      separatorBuilder: (_, __) => SizedBox(height: buttonSpacing),
      itemBuilder: (context, i) {
        final option = options[i];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(buttonRadius),
          elevation: 2,
          child: InkWell(
            borderRadius: BorderRadius.circular(buttonRadius),
            onTap: option.onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: buttonPadding,
                horizontal: buttonPadding + 4,
              ),
              child: Row(
                children: [
                  Icon(
                    option.icon,
                    color: const Color(0xFF2C2C54),
                    size: buttonFontSize + 7,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option.labelBuilder(),
                      style: TextStyle(
                        fontSize: buttonFontSize,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C2C54),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileOption {
  final IconData icon;
  final String Function() labelBuilder;
  final VoidCallback onTap;
  _ProfileOption({
    required this.icon,
    required this.labelBuilder,
    required this.onTap,
  });
}
