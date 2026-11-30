import 'dart:io';
import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/core/app_image.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/presentation/profile_screen/widget/avatar_picker_bottom_sheet.dart';
import 'package:dompetlog/presentation/profile_screen/widget/profile_avatar_section.dart';
import 'package:dompetlog/presentation/profile_screen/widget/profile_form_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _nameController;

  bool _isEditing = false;
  bool _isSaving = false;
  late String _selectedAvatar;
  late bool _isCustomPhoto;

  final List<String> _avatarOptions = const [
    AppImage.profileDefault,
    AppImage.photo1,
    AppImage.photo2,
    AppImage.photo3,
    AppImage.photo4,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: AppPreferences.userName);
    _selectedAvatar = AppPreferences.profileImage;
    _isCustomPhoto = AppPreferences.isCustomPhoto;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    setState(() {
      if (_isEditing) {
        _nameController.text = AppPreferences.userName;
      }
      _isEditing = !_isEditing;
    });
  }

  Future<void> _selectAppAvatar(String assetPath) async {
    await AppPreferences.setProfileImage(assetPath, isCustom: false);
    if (!mounted) return;
    setState(() {
      _selectedAvatar = assetPath;
      _isCustomPhoto = false;
    });
    _showSavedSnackBar('Foto profil diperbarui');
  }

  Future<void> _pickFromGallery() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (picked == null) return;

    final Directory appDir = await getApplicationDocumentsDirectory();
    final String fileName =
        'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final File savedFile =
        await File(picked.path).copy('${appDir.path}/$fileName');

    await AppPreferences.setProfileImage(savedFile.path, isCustom: true);

    if (!mounted) return;
    setState(() {
      _selectedAvatar = savedFile.path;
      _isCustomPhoto = true;
    });
    _showSavedSnackBar('Foto profil berhasil diganti');
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    await AppPreferences.setUserName(_nameController.text.trim());

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isEditing = false;
    });
    _showSavedSnackBar('Username berhasil diperbarui');
  }

  void _showSavedSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1A1D26),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openAvatarPicker() {
    AvatarPickerBottomSheet.show(
      context: context,
      avatarOptions: _avatarOptions,
      selectedAvatar: _selectedAvatar,
      isCustomPhoto: _isCustomPhoto,
      onSelectAvatar: _selectAppAvatar,
      onPickFromGallery: _pickFromGallery,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String displayName = _nameController.text.trim().isEmpty
        ? AppPreferences.userName
        : _nameController.text.trim();

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => context.pop(),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1A1D26),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Profil Saya',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Material(
                    color: _isEditing
                        ? const Color(0xFFEF4444).withValues(alpha: 0.08)
                        : const Color(0xFF437BF3).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _toggleEditMode,
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          _isEditing
                              ? Icons.close_rounded
                              : Icons.edit_outlined,
                          color: _isEditing
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF437BF3),
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Konten Utama
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      ProfileAvatarSection(
                        avatarPath: _selectedAvatar,
                        isCustomPhoto: _isCustomPhoto,
                        displayName: displayName,
                        onCameraTap: _openAvatarPicker,
                      ),
                      const SizedBox(height: 32),
                      ProfileFormCard(
                        controller: _nameController,
                        isEditing: _isEditing,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Tombol Navigasi ke /tema
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => context.push('/tema'),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF437BF3)
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.palette_outlined,
                                    color: Color(0xFF437BF3),
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tema Aplikasi',
                                        style: TextStyle(
                                          color: Color(0xFF1A1D26),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Ganti nuansa Spider-Man, Batman & lainnya',
                                        style: TextStyle(
                                          color: Color(0xFF8E95A2),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Color(0xFF8E95A2),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Tombol Simpan
            if (_isEditing)
              Container(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                decoration: BoxDecoration(
                  color: AppColor.white,
                  border: Border(
                    top: BorderSide(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF437BF3),
                      foregroundColor: AppColor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Simpan Perubahan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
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