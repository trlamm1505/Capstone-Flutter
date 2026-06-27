import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/models/user_profile.dart';
import 'package:capstone_flutter/services/api_service.dart';
import 'package:capstone_flutter/screens/login_screen.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final userId = ApiService().userId;
    if (userId == null || userId == 0) {
      if (mounted) {
        setState(() {
          _profile = null;
          _isLoading = false;
          _errorMessage = null;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await ApiService().dio.get('users/$userId');
      if (response.statusCode == 200) {
        final data = response.data['content'];
        if (data != null && mounted) {
          setState(() {
            _profile = UserProfile.fromApiJson(data);
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Không thể tải thông tin cá nhân.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Đã có lỗi xảy ra khi tải thông tin: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _updateProfileOnServer(UserProfile updatedProfile) async {
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final response = await ApiService().dio.put(
        'users/${updatedProfile.id}',
        data: updatedProfile.toApiJson(),
      );

      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _profile = updatedProfile;
            
            ApiService().userName = updatedProfile.name;
          });
        }
        return true;
      } else {
        _showErrorSnackBar('Cập nhật thất bại từ máy chủ.');
        return false;
      }
    } catch (e) {
      
      if (mounted) Navigator.pop(context);
      
      String errorMsg = 'Lỗi kết nối khi cập nhật.';
      if (e is DioException && e.response != null) {
        errorMsg = e.response?.data['content']?.toString() ?? e.response?.data['message']?.toString() ?? errorMsg;
      }
      _showErrorSnackBar(errorMsg);
      return false;
    }
  }

  Future<void> _showAvatarPicker() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                'Cập nhật ảnh đại diện',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text('Chọn từ Thư viện'),
              onTap: () {
                Navigator.pop(context);
                _uploadAvatar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Chụp ảnh mới'),
              onTap: () {
                Navigator.pop(context);
                _uploadAvatar(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadAvatar(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 85,
    );

    if (pickedFile == null) return;
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final formData = FormData.fromMap({
        'formFile': await MultipartFile.fromFile(
          pickedFile.path,
          filename: pickedFile.name,
        ),
      });

      final response = await ApiService().dio.post(
        'users/upload-avatar',
        data: formData,
      );

      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200) {
        _showSuccessSnackBar('Tải ảnh đại diện lên thành công!');
        _fetchProfile(); 
      } else {
        _showErrorSnackBar('Tải ảnh lên thất bại từ máy chủ.');
      }
    } catch (e) {
      
      if (mounted) Navigator.pop(context);

      String errorMsg = 'Lỗi kết nối khi tải ảnh đại diện.';
      if (e is DioException && e.response != null) {
        errorMsg = e.response?.data['content']?.toString() ?? e.response?.data['message']?.toString() ?? errorMsg;
      }
      _showErrorSnackBar(errorMsg);
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18));
    if (controller.text.isNotEmpty) {
      try {
        final parts = controller.text.split('-');
        if (parts.length == 3) {
          int day = int.parse(parts[0]);
          int month = int.parse(parts[1]);
          int year = int.parse(parts[2]);
          initialDate = DateTime(year, month, day);
        }
      } catch (_) {}
    }

    DateTime tempDate = initialDate;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Hủy', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                    ),
                    const Text(
                      'Chọn ngày sinh',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    TextButton(
                      onPressed: () {
                        final day = tempDate.day.toString().padLeft(2, '0');
                        final month = tempDate.month.toString().padLeft(2, '0');
                        final year = tempDate.year.toString();
                        controller.text = '$day-$month-$year';
                        Navigator.pop(context);
                      },
                      child: const Text('Xong', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoTheme(
                  data: const CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(
                        fontSize: 18,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: initialDate,
                    minimumYear: 1900,
                    maximumDate: DateTime.now(),
                    onDateTimeChanged: (DateTime newDate) {
                      tempDate = newDate;
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isFullNameValid(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.length < 2) return false;
    return RegExp(r"^[a-zA-ZàáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđĐÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ ]+$").hasMatch(trimmed);
  }

  bool _isPhoneValid(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) return false;
    return trimmed.length >= 9 && trimmed.length <= 11;
  }

  void _editDescription() {
    if (_profile == null) return;

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: _profile!.name);
    final phoneController = TextEditingController(text: _profile!.phone);
    final String initialBirthday = (_profile!.birthday == '01/01/2000' || _profile!.birthday == '01-01-2000')
        ? ''
        : _profile!.birthday;
    final birthdayController = TextEditingController(text: initialBirthday);

    bool tempGender = _profile!.gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Description',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: nameController,
                  decoration: _buildInputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icons.person_outline,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Tên không được để trống';
                    if (!_isFullNameValid(val)) {
                      return 'Tên phải từ 2 ký tự và chỉ chứa chữ cái';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _buildInputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icons.phone_outlined,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Số điện thoại không được để trống';
                    if (!_isPhoneValid(val)) {
                      return 'Số điện thoại chỉ được chứa số, độ dài 9 - 11 số';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: birthdayController,
                  readOnly: true,
                  onTap: () => _selectDate(context, birthdayController),
                  decoration: _buildInputDecoration(
                    labelText: 'Birthday',
                    prefixIcon: Icons.calendar_today_outlined,
                    suffixIcon: const Icon(Icons.arrow_drop_down, color: Color(0xFF94A3B8)),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Vui lòng chọn ngày sinh';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<bool>(
                  value: tempGender,
                  decoration: _buildInputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icons.wc_outlined,
                  ),
                  dropdownColor: Colors.white,
                  icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF94A3B8)),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('Nam', style: TextStyle(fontSize: 14, color: AppColors.textDark))),
                    DropdownMenuItem(value: false, child: Text('Nữ', style: TextStyle(fontSize: 14, color: AppColors.textDark))),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() {
                        tempGender = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    
                    final updated = _profile!.copyWith(
                      name: nameController.text.trim(),
                      phone: phoneController.text.trim(),
                      birthday: birthdayController.text.trim(),
                      gender: tempGender,
                    );

                    final success = await _updateProfileOnServer(updated);
                    if (success) {
                      if (mounted) Navigator.pop(context);
                      _showSuccessSnackBar('Cập nhật thông tin thành công!');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Save Changes', 
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 15,
                      letterSpacing: 0.3,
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

  void _editSkills() {
    if (_profile == null) return;

    final skillController = TextEditingController();
    List<String> tempSkills = List.from(_profile!.skills);
    
    List<String> allServerSkills = [];
    List<String> filteredSuggestions = [];
    bool isLoadingSkills = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          if (allServerSkills.isEmpty && isLoadingSkills) {
            ApiService().dio.get('skill').then((res) {
              final list = res.data['content'] as List?;
              if (list != null) {
                if (mounted) {
                  setModalState(() {
                    allServerSkills = list
                        .map((e) => e['tenSkill']?.toString() ?? '')
                        .where((s) => s.isNotEmpty)
                        .toList();
                    isLoadingSkills = false;
                    filteredSuggestions = allServerSkills.where((s) => !tempSkills.contains(s)).take(5).toList();
                  });
                }
              }
            }).catchError((err) {
              if (mounted) {
                setModalState(() {
                  isLoadingSkills = false;
                });
              }
            });
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Skills',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                if (tempSkills.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Text('Chưa có kỹ năng nào. Hãy thêm ở dưới.', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: tempSkills.map((skill) {
                      return Chip(
                        label: Text(skill),
                        backgroundColor: AppColors.primary.withOpacity(0.08),
                        labelStyle: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.primary, width: 0.5),
                        ),
                        deleteIcon: const Icon(Icons.cancel, size: 16, color: AppColors.primary),
                        onDeleted: () {
                          setModalState(() {
                            tempSkills.remove(skill);
                            if (skillController.text.trim().isEmpty) {
                              filteredSuggestions = allServerSkills.where((s) => !tempSkills.contains(s)).take(5).toList();
                            } else {
                              filteredSuggestions = allServerSkills
                                  .where((s) => s.toLowerCase().contains(skillController.text.trim().toLowerCase()) && !tempSkills.contains(s))
                                  .take(8)
                                  .toList();
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: skillController,
                        onChanged: (val) {
                          setModalState(() {
                            if (val.trim().isEmpty) {
                              filteredSuggestions = allServerSkills.where((s) => !tempSkills.contains(s)).take(5).toList();
                            } else {
                              filteredSuggestions = allServerSkills
                                  .where((s) => s.toLowerCase().contains(val.trim().toLowerCase()) && !tempSkills.contains(s))
                                  .take(8)
                                  .toList();
                            }
                          });
                        },
                        decoration: _buildInputDecoration(
                          hintText: 'Add new skill...',
                          prefixIcon: Icons.star_border,
                          suffixIcon: isLoadingSkills
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final newSkill = skillController.text.trim();
                        if (newSkill.isNotEmpty && !tempSkills.contains(newSkill)) {
                          setModalState(() {
                            tempSkills.add(newSkill);
                            skillController.clear();
                            filteredSuggestions = allServerSkills.where((s) => !tempSkills.contains(s)).take(5).toList();
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.add),
                    ),
                  ],
                ),
                
                if (filteredSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Gợi ý từ hệ thống:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: filteredSuggestions.map((suggestion) {
                      return ActionChip(
                        label: Text(suggestion),
                        backgroundColor: Colors.white,
                        labelStyle: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w500),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        onPressed: () {
                          setModalState(() {
                            if (!tempSkills.contains(suggestion)) {
                              tempSkills.add(suggestion);
                            }
                            skillController.clear();
                            filteredSuggestions = allServerSkills.where((s) => !tempSkills.contains(s)).take(5).toList();
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                
                const SizedBox(height: 24),
                
                ElevatedButton(
                  onPressed: () async {
                    final updated = _profile!.copyWith(skills: tempSkills);
                    final success = await _updateProfileOnServer(updated);
                    if (success) {
                      if (mounted) Navigator.pop(context);
                      _showSuccessSnackBar('Cập nhật kỹ năng thành công!');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Save Changes', 
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 15,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _editCertifications() {
    if (_profile == null) return;

    final certController = TextEditingController();
    List<String> tempCerts = List.from(_profile!.certifications);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Edit Certifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              ...tempCerts.map((cert) {
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(cert, style: const TextStyle(fontSize: 13, color: AppColors.textDark)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      onPressed: () {
                        setModalState(() {
                          tempCerts.remove(cert);
                        });
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: certController,
                      decoration: _buildInputDecoration(
                        hintText: 'Add certification...',
                        prefixIcon: Icons.verified_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final newCert = certController.text.trim();
                      if (newCert.isNotEmpty && !tempCerts.contains(newCert)) {
                        setModalState(() {
                          tempCerts.add(newCert);
                        });
                        certController.clear();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: () async {
                  final updated = _profile!.copyWith(certifications: tempCerts);
                  final success = await _updateProfileOnServer(updated);
                  if (success) {
                    if (mounted) Navigator.pop(context);
                    _showSuccessSnackBar('Cập nhật chứng chỉ thành công!');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Changes', 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 15,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleLogout() {
    
    ApiService().userToken = null;
    ApiService().userName = null;
    ApiService().userEmail = null;
    ApiService().userId = null;
    
    _fetchProfile();
    _showSuccessSnackBar('Đăng xuất thành công!');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    ).then((_) {
      _fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _fetchProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_profile == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            key: const ValueKey('unauth_profile_view'),
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Icon(
                  Icons.account_circle_outlined,
                  size: 100,
                  color: AppColors.primary.withOpacity(0.4),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Xem Trang Cá Nhân',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Vui lòng đăng nhập tài khoản của bạn để xem, chỉnh sửa thông tin cá nhân và quản lý dịch vụ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                    height: 1.5,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    ).then((_) {
                      _fetchProfile();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'ĐĂNG NHẬP NGAY',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      );
    }

    final profile = _profile!;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      body: Column(
        children: [
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F623F), 
                  Color(0xFF07482D), 
                ],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white, size: 22),
                      tooltip: 'Đăng xuất',
                      onPressed: _handleLogout,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    
                    GestureDetector(
                      onTap: _showAvatarPicker,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 38,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundImage: profile.avatarUrl.isNotEmpty
                                  ? NetworkImage(profile.avatarUrl)
                                  : null,
                              backgroundColor: Colors.grey.shade200,
                              child: profile.avatarUrl.isEmpty
                                  ? const Icon(Icons.person, size: 35, color: Colors.grey)
                                  : null,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              profile.role.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Skills', profile.skills.length.toString()),
                Container(width: 1, height: 24, color: AppColors.border),
                _buildStatItem('Certificates', profile.certifications.length.toString()),
                Container(width: 1, height: 24, color: AppColors.border),
                _buildStatItem('Booked Jobs', profile.safeBookingJob.length.toString()),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              children: [
                
                _buildCardSection(
                  title: 'Description',
                  onEdit: _editDescription,
                  child: Column(
                    children: [
                      _buildInfoRow(Icons.person_outline, 'Full Name', profile.name),
                      const Divider(color: Color(0xFFF1F3F5), height: 16),
                      _buildInfoRow(Icons.phone_outlined, 'Phone', profile.phone),
                      const Divider(color: Color(0xFFF1F3F5), height: 16),
                      _buildInfoRow(
                        Icons.calendar_today_outlined,
                        'Birthday',
                        (profile.birthday == '01/01/2000' || profile.birthday == '01-01-2000')
                            ? ''
                            : profile.birthday,
                      ),
                      const Divider(color: Color(0xFFF1F3F5), height: 16),
                      _buildInfoRow(Icons.wc_outlined, 'Gender', profile.gender ? 'Nam' : 'Nữ'),
                    ],
                  ),
                ),
                
                _buildCardSection(
                  title: 'Skills',
                  onEdit: _editSkills,
                  child: profile.skills.isEmpty
                      ? const SizedBox.shrink()
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile.skills.map((skill) {
                            return Chip(
                              label: Text(skill),
                              backgroundColor: const Color(0xFFF3F5F7),
                              labelStyle: const TextStyle(color: AppColors.textDark, fontSize: 12, fontWeight: FontWeight.w500),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                                side: const BorderSide(color: Color(0xFFE9ECEF)),
                              ),
                            );
                          }).toList(),
                        ),
                ),
                
                _buildCardSection(
                  title: 'Certifications',
                  onEdit: _editCertifications,
                  child: profile.certifications.isEmpty
                      ? const SizedBox.shrink()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: profile.certifications.map((cert) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.verified_outlined, size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      cert,
                                      style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),

                _buildCardSection(
                  title: 'Booking Jobs',
                  onEdit: null,
                  child: profile.safeBookingJob.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            'Chưa thuê công việc nào',
                            style: TextStyle(
                              color: AppColors.textLight,
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      : Column(
                          children: profile.safeBookingJob.map((job) {
                            final String title = job is Map
                                ? (job['tenCongViec'] ?? job['name'] ?? job.toString())
                                : job.toString();
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.work_outline, color: AppColors.primary),
                              title: Text(
                                title,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildCardSection({
    required String title,
    VoidCallback? onEdit,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: const Text(
                    'edit',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textLight),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.textLight),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration({
    String? labelText,
    String? hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
      prefixIcon: Icon(prefixIcon, size: 20, color: const Color(0xFF94A3B8)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
    );
  }
}
