import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../viewmodels/profile_image_viewmodel.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileImagePage extends StatefulWidget {
  const ProfileImagePage({super.key});

  @override
  State<ProfileImagePage> createState() => _ProfileImagePageState();
}

class _ProfileImagePageState extends State<ProfileImagePage> {
  late final ProfileImageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
        _viewModel = ProfileImageViewModel();
        _viewModel.loadCurrentProfileImage();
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
        title: Text(tr('settings.profileImage')),
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
                                                            return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_viewModel.isLoading)
                  const LinearProgressIndicator(),
                const SizedBox(height: 24),
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      if (_viewModel.selectedImage != null)
                        CircleAvatar(
                          radius: 60,
                          backgroundImage: FileImage(_viewModel.selectedImage!),
                        )
                      else if (_viewModel.currentImageUrl != null)
                        ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: _viewModel.currentImageUrl!,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) => const Center(child: Icon(Icons.person, size: 60)),
                          ),
                        )
                      else
                        CircleAvatar(
                          radius: 60,
                          child: const Icon(Icons.person, size: 60),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: FloatingActionButton(
                          mini: true,
                          onPressed: _viewModel.isLoading ? null : _pickImage,
                          child: const Icon(Icons.edit),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                if (_viewModel.selectedImage != null)
                  ElevatedButton.icon(
                    onPressed: _viewModel.isLoading ? null : _uploadImage,
                    icon: const Icon(Icons.upload_rounded),
                    label: Text(tr('profileImage.upload')),
                  ),
                if (_viewModel.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Text(
                      _viewModel.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (_viewModel.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Text(
                      _viewModel.successMessage!,
                      style: const TextStyle(color: Colors.green),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      _viewModel.setSelectedImage(File(picked.path));
    }
  }

  Future<void> _uploadImage() async {
    await _viewModel.uploadProfileImage();
    setState(() {}); // To refresh after upload
  }
} 