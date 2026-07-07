import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/services/api_service.dart';
import 'package:capstone_flutter/screens/login_screen.dart';
import 'package:capstone_flutter/models/job.dart';
import 'package:capstone_flutter/screens/job_detail_screen.dart';
import 'package:dio/dio.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  List<dynamic> _realBookings = [];

  final List<Map<String, dynamic>> _mockOrders = [
    {
      'id': '#12450',
      'title': 'Xây dựng Website E-Commerce bằng React & Node.js',
      'category': 'Web Development',
      'price': '\$450',
      'date': '24-06-2026',
      'status': 'Đang thực hiện',
      'statusColor': Colors.orange,
      'progress': 0.65,
      'freelancer': 'Alexander Wright',
    },
    {
      'id': '#12431',
      'title': 'Thiết kế Bộ nhận diện thương hiệu & Logo Figma',
      'category': 'Graphics & Design',
      'price': '\$180',
      'date': '20-06-2026',
      'status': 'Hoàn thành',
      'statusColor': AppColors.primary,
      'progress': 1.0,
      'freelancer': 'Sophia Martinez',
    },
    {
      'id': '#12398',
      'title': 'Tối ưu SEO tổng thể website WordPress',
      'category': 'Digital Marketing',
      'price': '\$95',
      'date': '15-06-2026',
      'status': 'Đã hủy',
      'statusColor': AppColors.error,
      'progress': 0.0,
      'freelancer': 'David Miller',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    if (ApiService().userToken != null) {
      _fetchBookings();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService().dio.get('thue-cong-viec/lay-danh-sach-da-thue');
      if (response.statusCode == 200) {
        setState(() {
          _realBookings = response.data['content'] ?? [];
        });
      }
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        
        _realBookings = [];
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không thể kết nối máy chủ để tải đơn hàng.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _navigateToJobDetail(int jobId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final response = await ApiService().dio.get('cong-viec/lay-cong-viec-chi-tiet/$jobId');
      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200) {
        dynamic data = response.data['content'];
        Map<String, dynamic>? detailJson;
        if (data is List && data.isNotEmpty) {
          detailJson = data[0];
        } else if (data is Map<String, dynamic>) {
          detailJson = data;
        }

        if (detailJson != null && mounted) {
          final job = Job.fromApiJson(detailJson);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailScreen(job: job),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể tải chi tiết công việc.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _completeJob(dynamic bookingId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final response = await ApiService().dio.post(
        'thue-cong-viec/hoan-thanh-cong-viec/$bookingId',
      );

      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã cập nhật trạng thái hoàn thành công việc thành công!'),
              backgroundColor: AppColors.primary,
            ),
          );
          _fetchBookings();
        }
      } else {
        _showErrorSnackBar('Cập nhật hoàn thành thất bại.');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      String errorMsg = 'Cập nhật thất bại. Vui lòng thử lại sau.';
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

  Future<void> _cancelJob(dynamic bookingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hủy đơn hàng', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
        content: const Text('Bạn có chắc chắn muốn hủy đơn hàng này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Quay lại', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Xác nhận hủy', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final response = await ApiService().dio.delete(
        'thue-cong-viec/$bookingId',
      );

      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã hủy đơn hàng thành công!'),
              backgroundColor: AppColors.primary,
            ),
          );
          _fetchBookings();
        }
      } else {
        _showErrorSnackBar('Hủy đơn hàng thất bại.');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      String errorMsg = 'Hủy đơn hàng thất bại. Vui lòng thử lại sau.';
      if (e is DioException && e.response != null) {
        errorMsg = e.response?.data['content']?.toString() ?? e.response?.data['message']?.toString() ?? errorMsg;
      }
      _showErrorSnackBar(errorMsg);
    }
  }

  List<dynamic> _getItemsByTab(int tabIndex) {
    final List<dynamic> combinedList = [];
    
    final sortedBookings = List<dynamic>.from(_realBookings);
    sortedBookings.sort((a, b) {
      final idA = a['id'] is int ? a['id'] : int.tryParse(a['id']?.toString() ?? '') ?? 0;
      final idB = b['id'] is int ? b['id'] : int.tryParse(b['id']?.toString() ?? '') ?? 0;
      return idB.compareTo(idA);
    });

    for (var b in sortedBookings) {
      final isCompleted = b['hoanThanh'] == true;
      final job = b['congViec'] ?? {};
      final String title = job['tenCongViec'] ?? 'Thuê công việc #${b['id']}';
      final String price = job['giaTien'] != null ? '\$${job['giaTien']}' : 'Liên hệ';
      final String date = b['ngayThue'] != null ? b['ngayThue'].toString().split('T')[0] : 'Gần đây';

      combinedList.add({
        'id': '#${b['id']}',
        'title': title,
        'category': 'Công việc đã thuê',
        'price': price,
        'date': date,
        'status': isCompleted ? 'Hoàn thành' : 'Đang thực hiện',
        'statusColor': isCompleted ? AppColors.primary : Colors.orange,
        'progress': isCompleted ? 1.0 : 0.4,
        'freelancer': 'Freelancer #${b['maNguoiThue'] ?? 'Hệ thống'}',
        'isReal': true,
        'rawBooking': b,
      });
    }

    if (_realBookings.isEmpty) {
      combinedList.addAll(_mockOrders);
    }

    if (tabIndex == 1) {
      return combinedList.where((item) => item['status'] == 'Đang thực hiện').toList();
    } else if (tabIndex == 2) {
      return combinedList.where((item) => item['status'] == 'Hoàn thành').toList();
    }
    return combinedList;
  }

  Widget _buildLoggedOutView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 80,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Quản lý đơn hàng',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 10),
            const Text(
              'Vui lòng đăng nhập tài khoản của bạn để kiểm tra danh sách và tiến độ các công việc đã đặt thuê.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B), height: 1.5),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  ).then((_) {
                    if (ApiService().userToken != null) {
                      _fetchBookings();
                      setState(() {});
                    }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'ĐĂNG NHẬP NGAY',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return GestureDetector(
      onTap: () {
        if (order['isReal'] == true) {
          final booking = order['rawBooking'];
          final jobId = booking['maCongViec'] ?? (booking['congViec'] != null ? booking['congViec']['id'] : null);
          if (jobId != null) {
            _navigateToJobDetail(jobId);
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order['id'],
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF64748B), fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (order['statusColor'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order['status'],
                  style: TextStyle(
                    color: order['statusColor'],
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Text(
            order['title'],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order['category'],
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
              Text(
                order['price'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          
          const Divider(height: 24, color: Color(0xFFF1F5F9)),

          if (order['status'] != 'Đã hủy') ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tiến độ dự án',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                Text(
                  '${(order['progress'] * 100).toInt()}%',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: order['progress'],
                backgroundColor: const Color(0xFFE2E8F0),
                color: order['statusColor'],
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 16),
          ],

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    order['freelancer'],
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 12, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text(
                    order['date'],
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ],
          ),
          if (order['status'] == 'Đang thực hiện' && order['isReal'] == true) ...[
            const Divider(height: 24, color: Color(0xFFF1F5F9)),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _cancelJob(order['rawBooking']['id']),
                  icon: const Icon(Icons.cancel_outlined, size: 16, color: AppColors.error),
                  label: const Text('Hủy đơn', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.error)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _completeJob(order['rawBooking']['id']),
                  icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.white),
                  label: const Text('Hoàn thành', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
    );
  }

  Widget _buildOrdersList(int tabIndex) {
    final list = _getItemsByTab(tabIndex);
    
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text(
              'Không có đơn hàng nào',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) => _buildOrderCard(list[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ApiService().userToken != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Đơn hàng đã thuê',
          style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        actions: isLoggedIn
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.textDark),
                  onPressed: _fetchBookings,
                )
              ]
            : null,
        bottom: isLoggedIn
            ? TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: const Color(0xFF64748B),
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: const [
                  Tab(text: 'Tất cả'),
                  Tab(text: 'Đang làm'),
                  Tab(text: 'Hoàn thành'),
                ],
              )
            : null,
      ),
      body: isLoggedIn
          ? TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersList(0),
                _buildOrdersList(1),
                _buildOrdersList(2),
              ],
            )
          : _buildLoggedOutView(),
    );
  }
}
