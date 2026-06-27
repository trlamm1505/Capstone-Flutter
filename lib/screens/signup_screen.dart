import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/services/api_service.dart';
import 'package:dio/dio.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    _fullNameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);
    _confirmPasswordController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _fullNameController.removeListener(_onFieldChanged);
    _emailController.removeListener(_onFieldChanged);
    _passwordController.removeListener(_onFieldChanged);
    _confirmPasswordController.removeListener(_onFieldChanged);
    _phoneController.removeListener(_onFieldChanged);

    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _isFullNameValid(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.length < 2) return false;
    return RegExp(r"^[a-zA-ZàáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđĐÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ ]+$").hasMatch(trimmed);
  }

  bool _isEmailValid(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(trimmed);
  }

  bool _isPasswordValid(String value) {
    return value.length >= 6;
  }

  bool _isConfirmPasswordValid(String value) {
    return value == _passwordController.text && value.isNotEmpty;
  }

  bool _isPhoneValid(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) return false;
    return trimmed.length >= 9 && trimmed.length <= 11;
  }

  bool get _isFormValid {
    return _isFullNameValid(_fullNameController.text) &&
        _isEmailValid(_emailController.text) &&
        _isPasswordValid(_passwordController.text) &&
        _isConfirmPasswordValid(_confirmPasswordController.text) &&
        _isPhoneValid(_phoneController.text);
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService().dio.post(
        'auth/signup',
        data: {
          'id': 0,
          'name': _fullNameController.text.trim(),
          'email': _emailController.text.trim(),
          'password': _passwordController.text.trim(),
          'phone': _phoneController.text.trim(),
          'birthday': '',
          'gender': true,
          'role': '',
          'skill': <String>[],
          'certification': <String>[],
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đăng ký thành công! Hãy đăng nhập.'),
              backgroundColor: AppColors.primary,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        final content = response.data is Map ? response.data['content'] : null;
        _showError(content?.toString() ?? 'Đăng ký thất bại.');
      }
    } on DioException catch (e) {
      String errorMessage = 'Lỗi kết nối: ${e.message}';
      if (e.response != null) {
        final data = e.response!.data;
        final statusCode = e.response!.statusCode;
        if (data is Map) {
          final content = data['content'];
          final message = data['message'];
          errorMessage = 'Server ($statusCode): ${content?.toString() ?? message?.toString() ?? data.toString()}';
        } else {
          errorMessage = 'Server ($statusCode): ${data?.toString() ?? "Không có dữ liệu"}';
        }
      } else {
        errorMessage = 'Lỗi (${e.type}): ${e.error ?? e.message ?? "Không thể kết nối đến server"}';
      }
      _showError(errorMessage);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    
    final bool isNameOk = _isFullNameValid(_fullNameController.text);
    final bool isEmailOk = isNameOk && _isEmailValid(_emailController.text);
    final bool isPasswordOk = isEmailOk && _isPasswordValid(_passwordController.text);
    final bool isConfirmOk = isPasswordOk && _isConfirmPasswordValid(_confirmPasswordController.text);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9), 
      body: Stack(
        children: [
          
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              key: const ValueKey('signup_bg_blob_1'),
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.08),
              ),
            ),
          ),
          
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              key: const ValueKey('signup_bg_blob_2'),
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00E676).withOpacity(0.05),
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'fiverr',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textDark,
                            letterSpacing: -1.8,
                          ),
                        ),
                        Text(
                          '.',
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFFEBF2EC), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1DBF73).withOpacity(0.04),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_add_alt_1_outlined,
                                  color: AppColors.primary,
                                  size: 26,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Join Fiverr',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Create a profile to start buying and selling',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textLight,
                              ),
                            ),
                            const SizedBox(height: 24),

                            TextFormField(
                              controller: _fullNameController,
                              enabled: !_isLoading,
                              style: const TextStyle(color: AppColors.textDark, fontSize: 15),
                              decoration: _getInputDecoration(
                                hintText: 'Full name',
                                prefixIcon: Icons.person_outline,
                                enabled: !_isLoading,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập họ tên đầy đủ';
                                }
                                if (value.trim().length < 2) {
                                  return 'Họ tên phải từ 2 ký tự trở lên';
                                }
                                if (!RegExp(r"^[a-zA-ZàáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđĐÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ ]+$").hasMatch(value.trim())) {
                                  return 'Họ tên chỉ được chứa chữ cái và khoảng trắng';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _emailController,
                              enabled: !_isLoading && isNameOk,
                              keyboardType: TextInputType.emailAddress,
                              style: TextStyle(
                                color: isNameOk ? AppColors.textDark : AppColors.textLight.withOpacity(0.5),
                                fontSize: 15,
                              ),
                              decoration: _getInputDecoration(
                                hintText: 'Email address',
                                prefixIcon: Icons.email_outlined,
                                enabled: !_isLoading && isNameOk,
                              ),
                              validator: (value) {
                                if (!isNameOk) return null; 
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập email';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                                  return 'Email không hợp lệ (Ví dụ: abc@gmail.com)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _passwordController,
                              enabled: !_isLoading && isEmailOk,
                              obscureText: _obscurePassword,
                              style: TextStyle(
                                color: isEmailOk ? AppColors.textDark : AppColors.textLight.withOpacity(0.5),
                                fontSize: 15,
                              ),
                              decoration: _getInputDecoration(
                                hintText: 'Password',
                                prefixIcon: Icons.lock_outlined,
                                enabled: !_isLoading && isEmailOk,
                              ).copyWith(
                                suffixIcon: isEmailOk
                                    ? IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: AppColors.textLight,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword = !_obscurePassword;
                                          });
                                        },
                                      )
                                    : null,
                              ),
                              validator: (value) {
                                if (!isEmailOk) return null;
                                if (value == null || value.isEmpty) {
                                  return 'Vui lòng nhập password';
                                }
                                if (value.length < 6) {
                                  return 'Mật khẩu phải dài hơn 6 ký tự';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _confirmPasswordController,
                              enabled: !_isLoading && isPasswordOk,
                              obscureText: _obscureConfirmPassword,
                              style: TextStyle(
                                color: isPasswordOk ? AppColors.textDark : AppColors.textLight.withOpacity(0.5),
                                fontSize: 15,
                              ),
                              decoration: _getInputDecoration(
                                hintText: 'Confirm Password',
                                prefixIcon: Icons.lock_clock_outlined,
                                enabled: !_isLoading && isPasswordOk,
                              ).copyWith(
                                suffixIcon: isPasswordOk
                                    ? IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: AppColors.textLight,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscureConfirmPassword = !_obscureConfirmPassword;
                                          });
                                        },
                                      )
                                    : null,
                              ),
                              validator: (value) {
                                if (!isPasswordOk) return null;
                                if (value == null || value.isEmpty) {
                                  return 'Vui lòng xác nhận mật khẩu';
                                }
                                if (value != _passwordController.text) {
                                  return 'Mật khẩu xác nhận không khớp';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _phoneController,
                              enabled: !_isLoading && isConfirmOk,
                              keyboardType: TextInputType.phone,
                              style: TextStyle(
                                color: isConfirmOk ? AppColors.textDark : AppColors.textLight.withOpacity(0.5),
                                fontSize: 15,
                              ),
                              decoration: _getInputDecoration(
                                hintText: 'Phone number',
                                prefixIcon: Icons.phone_android_outlined,
                                enabled: !_isLoading && isConfirmOk,
                              ),
                              validator: (value) {
                                if (!isConfirmOk) return null;
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập số điện thoại';
                                }
                                if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
                                  return 'Số điện thoại chỉ chứa chữ số';
                                }
                                if (value.trim().length < 9 || value.trim().length > 11) {
                                  return 'Số điện thoại phải từ 9 đến 11 số';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            Container(
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: _isFormValid && !_isLoading
                                    ? const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          Color(0xFF109655),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      )
                                    : null,
                                color: !_isFormValid || _isLoading
                                    ? Colors.grey.shade300
                                    : null,
                                boxShadow: _isFormValid && !_isLoading
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withOpacity(0.25),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: ElevatedButton(
                                onPressed: _isFormValid && !_isLoading ? _handleSignUp : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shadowColor: Colors.transparent,
                                  disabledBackgroundColor: Colors.transparent,
                                  disabledForegroundColor: Colors.grey.shade500,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        'Sign Up',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: _isFormValid ? Colors.white : Colors.grey.shade600,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'By joining I agree to receive emails from Fiverr.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already a member? ',
                          style: TextStyle(color: AppColors.textLight, fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Sign In',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _getInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    bool enabled = true,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: enabled ? AppColors.textLight : AppColors.textLight.withOpacity(0.3),
        fontSize: 14,
      ),
      filled: true,
      fillColor: enabled ? const Color(0xFFF6F8F6) : const Color(0xFFEEEEEE),
      prefixIcon: Icon(
        prefixIcon,
        color: enabled ? AppColors.textLight : AppColors.textLight.withOpacity(0.3),
        size: 20,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }
}
