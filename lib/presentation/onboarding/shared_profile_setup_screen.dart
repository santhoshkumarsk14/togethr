import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../core/app_export.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/relationship_service.dart';

class SharedProfileSetupScreen extends StatefulWidget {
  const SharedProfileSetupScreen({super.key});

  @override
  State<SharedProfileSetupScreen> createState() => _SharedProfileSetupScreenState();
}

class _SharedProfileSetupScreenState extends State<SharedProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  File? _coverPhoto;
  DateTime? _anniversaryDate;
  String? _relationshipStatus;
  String? _relationshipType;
  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _relationshipStatuses = [
    'Dating',
    'Engaged',
    'Married',
    'In a Relationship',
    'It\'s Complicated',
    'Prefer not to say'
  ];

  final List<String> _relationshipTypes = [
    'Romantic',
    'Long Distance',
    'Same City',
    'Friends to Lovers',
    'High School Sweethearts',
    'College Sweethearts',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadExistingRelationship();
  }

  Future<void> _loadExistingRelationship() async {
    try {
      final currentUser = AuthService().currentUser;
      if (currentUser?.partnerId != null) {
        final coupleId = _generateCoupleId(currentUser!.id, currentUser.partnerId!);
        final relationship = await RelationshipService().getRelationship(coupleId);

        if (relationship != null) {
          setState(() {
            _anniversaryDate = relationship.anniversaryDate;
            _relationshipStatus = relationship.relationshipStatus;
            _relationshipType = relationship.relationshipType;
            _bioController.text = relationship.bio ?? '';
          });
        }
      }
    } catch (e) {
      // Handle error silently for now
    }
  }

  String _generateCoupleId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<void> _pickCoverPhoto() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 800,
      );

      if (pickedFile != null) {
        setState(() {
          _coverPhoto = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  Future<void> _selectAnniversaryDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _anniversaryDate ?? DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _anniversaryDate = pickedDate;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final currentUser = AuthService().currentUser;
      if (currentUser?.partnerId == null) {
        throw Exception('No partner found');
      }

      final coupleId = _generateCoupleId(currentUser!.id, currentUser.partnerId!);

      // Upload cover photo if selected
      String? coverPhotoUrl;
      if (_coverPhoto != null) {
        final fileName = '${currentUser.id}_cover_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final storageRef = FirebaseStorage.instance.ref().child('cover_photos/$fileName');

        final uploadTask = storageRef.putFile(_coverPhoto!);
        final snapshot = await uploadTask.whenComplete(() => {});
        coverPhotoUrl = await snapshot.ref.getDownloadURL();
      }

      await RelationshipService().createOrUpdateRelationship(
        coupleId: coupleId,
        anniversaryDate: _anniversaryDate,
        relationshipStatus: _relationshipStatus,
        relationshipType: _relationshipType,
        coverPhotoUrl: coverPhotoUrl,
        bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
      );

      // Mark onboarding as completed
      await AuthService().markOnboardingCompleted(currentUser.id);

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home-dashboard',
          (route) => false,
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Setup Your Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: Text(
              'Skip',
              style: TextStyle(color: AppTheme.lightTheme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Create your shared profile',
                  style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Tell your story and celebrate your journey together',
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 4.h),

                // Cover Photo Section
                Text(
                  'Cover Photo',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                GestureDetector(
                  onTap: _pickCoverPhoto,
                  child: Container(
                    height: 25.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
                        width: 2,
                      ),
                    ),
                    child: _coverPhoto != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              _coverPhoto!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomIconWidget(
                                iconName: 'add_photo_alternate',
                                size: 48,
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Tap to add a cover photo',
                                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 4.h),

                // Anniversary Date
                Text(
                  'Anniversary Date',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                InkWell(
                  onTap: _selectAnniversaryDate,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.outline.withAlpha(77),
                      ),
                    ),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'calendar_today',
                          size: 24,
                          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Text(
                            _anniversaryDate != null
                                ? '${_anniversaryDate!.month}/${_anniversaryDate!.day}/${_anniversaryDate!.year}'
                                : 'Select your anniversary date',
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              color: _anniversaryDate != null
                                  ? AppTheme.lightTheme.colorScheme.onSurface
                                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        CustomIconWidget(
                          iconName: 'arrow_drop_down',
                          size: 24,
                          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 4.h),

                // Relationship Status
                Text(
                  'Relationship Status',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                DropdownButtonFormField<String>(
                  value: _relationshipStatus,
                  decoration: const InputDecoration(
                    hintText: 'How would you describe your relationship?',
                  ),
                  items: _relationshipStatuses.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _relationshipStatus = value),
                ),
                SizedBox(height: 4.h),

                // Relationship Type
                Text(
                  'Relationship Type',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                DropdownButtonFormField<String>(
                  value: _relationshipType,
                  decoration: const InputDecoration(
                    hintText: 'What kind of relationship do you have?',
                  ),
                  items: _relationshipTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _relationshipType = value),
                ),
                SizedBox(height: 4.h),

                // Bio
                Text(
                  'Bio',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                TextFormField(
                  controller: _bioController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Tell your story... How did you meet? What makes your relationship special?',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => null, // Optional field
                ),
                SizedBox(height: 4.h),

                // Error message
                if (_errorMessage != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 2.h),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 3.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Complete Setup'),
                  ),
                ),
                SizedBox(height: 4.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}