import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../viewmodels/change_password_viewmodel.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  late final ChangePasswordViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChangePasswordViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('changePassword.title')),
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_viewModel.successMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      border: Border.all(color: Colors.green[200]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _viewModel.successMessage!,
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),
                if (_viewModel.errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      border: Border.all(color: Colors.red[200]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _viewModel.errorMessage!,
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                TextField(
                  obscureText: !_viewModel.showCurrentPassword,
                  onChanged: _viewModel.setCurrentPassword,
                  decoration: InputDecoration(
                    labelText: tr('changePassword.currentPassword'),
                    suffixIcon: IconButton(
                      icon: Icon(_viewModel.showCurrentPassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: _viewModel.toggleShowCurrentPassword,
                    ),
                  ),
                  enabled: !_viewModel.isLoading,
                ),
                const SizedBox(height: 16),
                TextField(
                  obscureText: !_viewModel.showNewPassword,
                  onChanged: _viewModel.setNewPassword,
                  decoration: InputDecoration(
                    labelText: tr('changePassword.newPassword'),
                    suffixIcon: IconButton(
                      icon: Icon(_viewModel.showNewPassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: _viewModel.toggleShowNewPassword,
                    ),
                  ),
                  enabled: !_viewModel.isLoading,
                ),
                const SizedBox(height: 16),
                TextField(
                  obscureText: !_viewModel.showConfirmPassword,
                  onChanged: _viewModel.setConfirmPassword,
                  decoration: InputDecoration(
                    labelText: tr('changePassword.confirmPassword'),
                    suffixIcon: IconButton(
                      icon: Icon(_viewModel.showConfirmPassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: _viewModel.toggleShowConfirmPassword,
                    ),
                  ),
                  enabled: !_viewModel.isLoading,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _viewModel.isLoading ? null : () async {
                      await _viewModel.changePassword(context);
                    },
                    child: _viewModel.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(tr('changePassword.changePassword')),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
} 