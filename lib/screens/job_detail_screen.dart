import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/models/job.dart';
import 'package:capstone_flutter/services/api_service.dart';
import 'package:capstone_flutter/screens/login_screen.dart';
import 'package:capstone_flutter/screens/main_layout.dart';
import 'package:dio/dio.dart';

class JobDetailScreen extends StatefulWidget {
  final Job job;

  const JobDetailScreen({
    super.key,
    required this.job,
  });

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  int _currentImageIndex = 0;
  int _selectedPackageIndex = 2; 
  final PageController _pageController = PageController();
  final TextEditingController _commentController = TextEditingController();
  
  late Job _currentJob;
  List<Review> _reviewsList = [];
  bool _isLoadingReviews = true;

  @override
  void initState() {
    super.initState();
    _currentJob = widget.job;
    _selectedPackageIndex = _currentJob.packages.length > 2 ? 2 : 0;
    _fetchJobDetails();
    _fetchReviews();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _fetchJobDetails() async {
    try {
      final response = await ApiService().dio.get('cong-viec/lay-cong-viec-chi-tiet/${widget.job.id}');
      if (response.statusCode == 200) {
        dynamic data = response.data['content'];
        Map<String, dynamic>? detailJson;
        if (data is List && data.isNotEmpty) {
          detailJson = data[0];
        } else if (data is Map<String, dynamic>) {
          detailJson = data;
        }

        if (detailJson != null && mounted) {
          setState(() {
            _currentJob = Job.fromApiJson(detailJson!);
          });
        }
      }
    } catch (e) {
      
    }
  }

  Future<void> _fetchReviews() async {
    try {
      final response = await ApiService().dio.get('binh-luan/lay-binh-luan-theo-cong-viec/${widget.job.id}');
      if (response.statusCode == 200) {
        final List<dynamic> content = response.data['content'] ?? [];
        if (mounted) {
          setState(() {
            _reviewsList = content.map((json) => Review.fromApiJson(json)).toList();
            _isLoadingReviews = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingReviews = false;
        });
      }
    }
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final dayStr = now.day.toString().padLeft(2, '0');
    final monthStr = now.month.toString().padLeft(2, '0');
    final yearStr = now.year.toString();
    final dateStr = '$dayStr/$monthStr/$yearStr';

    final userId = ApiService().userId ?? 0;

    try {
      final response = await ApiService().dio.post(
        'binh-luan',
        data: {
          'maCongViec': int.tryParse(_currentJob.id) ?? 0,
          'maNguoiBinhLuan': userId,
          'ngayBinhLuan': dateStr,
          'noiDung': text,
          'saoBinhLuan': 5,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          setState(() {
            _reviewsList.insert(
              0,
              Review(
                author: ApiService().userName ?? 'You',
                avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
                country: 'Vietnam',
                rating: 5.0,
                content: text,
                date: 'Just now',
              ),
            );
            _commentController.clear();
          });
          FocusScope.of(context).unfocus();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bình luận của bạn đã được gửi thành công!'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      } else {
        _showErrorSnackBar();
      }
    } catch (e) {
      _showErrorSnackBar();
    }
  }

  void _showErrorSnackBar() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể gửi bình luận. Vui lòng kiểm tra lại kết nối hoặc đăng nhập!'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _bookJob(PricePackage package) async {
    final token = ApiService().userToken;
    final userId = ApiService().userId;

    if (token == null || token.isEmpty || userId == null || userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng đăng nhập tài khoản để thuê công việc!'),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'ĐĂNG NHẬP',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final response = await ApiService().dio.post(
        'thue-cong-viec',
        data: {
          'maCongViec': int.tryParse(_currentJob.id) ?? 0,
          'maNguoiThue': userId,
          'ngayThue': DateTime.now().toIso8601String(),
          'hoanThanh': false,
        },
      );

      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('Thành Công', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Text(
                'Đặt thuê dịch vụ "${_currentJob.title}" (${package.type} Package) với giá \$${package.price.toStringAsFixed(0)} thành công!',
                style: const TextStyle(color: AppColors.textDark, height: 1.4),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đóng', style: TextStyle(color: AppColors.textLight)),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const MainLayout(initialTab: 3)),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Xem đơn hàng', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        }
      } else {
        _showBookingErrorSnackBar('Đặt thuê thất bại từ máy chủ.');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      String errorMsg = 'Đặt thuê thất bại. Vui lòng thử lại sau.';
      if (e is DioException && e.response != null) {
        errorMsg = e.response?.data['content']?.toString() ?? e.response?.data['message']?.toString() ?? errorMsg;
      }
      _showBookingErrorSnackBar(errorMsg);
    }
  }

  void _showBookingErrorSnackBar(String message) {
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
    final job = _currentJob;
    final package = job.packages.length > _selectedPackageIndex
        ? job.packages[_selectedPackageIndex]
        : job.packages[0];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Service Details',
          style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.textDark),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border, color: AppColors.textDark),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      SizedBox(
                        height: 220,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: job.imageUrls.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentImageIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            return Image.network(
                              job.imageUrls[index],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: const Color(0xFFF0F2F0),
                                  child: const Icon(Icons.image_outlined, size: 48, color: AppColors.textLight),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      
                      if (job.imageUrls.length > 1)
                        Positioned(
                          bottom: 12,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              job.imageUrls.length,
                              (index) => Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentImageIndex == index
                                      ? AppColors.primary
                                      : Colors.white.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: NetworkImage(job.sellerAvatarUrl),
                          backgroundColor: const Color(0xFFF0F2F0),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.sellerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              job.sellerLevel,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(Icons.star, color: AppColors.starRating, size: 16),
                        const SizedBox(width: 2),
                        Text(
                          job.rating.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          ' (${job.reviewCount})',
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Text(
                      job.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        height: 1.3,
                      ),
                    ),
                  ),
                  
                  const Divider(color: AppColors.border, thickness: 1, height: 24),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: List.generate(
                        job.packages.length,
                        (index) => Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPackageIndex = index;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: _selectedPackageIndex == index
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: _selectedPackageIndex == index ? 2.5 : 1,
                                  ),
                                ),
                              ),
                              child: Text(
                                '${job.packages[index].type} (\$${job.packages[index].price.toStringAsFixed(0)})',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedPackageIndex == index
                                      ? AppColors.primary
                                      : AppColors.textLight,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          package.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          package.description,
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 16, color: AppColors.textLight),
                            const SizedBox(width: 4),
                            Text(
                              '${package.deliveryDays} Days Delivery',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark),
                            ),
                            const SizedBox(width: 16),
                            const Icon(Icons.autorenew, size: 16, color: AppColors.textLight),
                            const SizedBox(width: 4),
                            Text(
                              package.revisions == -1
                                  ? 'Unlimited Revisions'
                                  : '${package.revisions} Revisions',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        ...package.features.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              children: [
                                Icon(
                                  entry.value ? Icons.check : Icons.close,
                                  size: 16,
                                  color: entry.value ? AppColors.primary : Colors.grey.shade300,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  entry.key,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: entry.value ? AppColors.textDark : AppColors.textLight.withOpacity(0.6),
                                    decoration: entry.value ? TextDecoration.none : TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        
                        const SizedBox(height: 20),
                        
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _bookJob(package),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              'Continue (\$${package.price.toStringAsFixed(0)})',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const Divider(color: AppColors.border, thickness: 1, height: 24),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'About This Gig',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          job.description.isNotEmpty ? job.description : 'No detailed description available.',
                          style: const TextStyle(color: AppColors.textLight, fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  
                  const Divider(color: AppColors.border, thickness: 1, height: 24),
                  
                  if (job.faqs.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: const Text(
                        'Frequently Asked Questions',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...job.faqs.map((faq) => ExpansionTile(
                          title: Text(
                            faq.question,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          expandedAlignment: Alignment.topLeft,
                          children: [
                            Text(
                              faq.answer,
                              style: const TextStyle(color: AppColors.textLight, fontSize: 13, height: 1.4),
                            ),
                          ],
                        )),
                    const Divider(color: AppColors.border, thickness: 1, height: 24),
                  ],
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Reviews',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                            ),
                            Text(
                              '${job.rating} ★ (${_reviewsList.length} reviews)',
                              style: const TextStyle(color: AppColors.starRating, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        _buildRatingRow('Seller communication level', 4.9),
                        _buildRatingRow('Quality of delivery', 4.9),
                        _buildRatingRow('Value of delivery', 4.8),
                      ],
                    ),
                  ),
                  
                  _isLoadingReviews
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CircularProgressIndicator(color: AppColors.primary),
                          ),
                        )
                      : ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: _reviewsList.length,
                          itemBuilder: (context, index) {
                            final review = _reviewsList[index];
                            return _buildReviewCard(review);
                          },
                        ),
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _commentController,
                        decoration: const InputDecoration(
                          hintText: 'Thêm một bình luận cho công việc',
                          hintStyle: TextStyle(color: AppColors.textLight, fontSize: 13),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _addComment,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Send',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingRow(String label, double rating) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
          ),
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: rating / 5.0,
                color: AppColors.starRating,
                backgroundColor: Colors.grey.shade200,
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            rating.toString(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundImage: NetworkImage(review.avatarUrl),
                  backgroundColor: const Color(0xFFF0F2F0),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.author,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark),
                    ),
                    Text(
                      review.country,
                      style: const TextStyle(color: AppColors.textLight, fontSize: 11),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.star, color: AppColors.starRating, size: 14),
                const SizedBox(width: 2),
                Text(
                  review.rating.toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textDark),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              review.content,
              style: const TextStyle(color: AppColors.textDark, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 6),
            Text(
              review.date,
              style: const TextStyle(color: AppColors.textLight, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
