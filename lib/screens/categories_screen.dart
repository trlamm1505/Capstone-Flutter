import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/screens/job_list_screen.dart';
import 'package:capstone_flutter/screens/subcategories_screen.dart';
import 'package:capstone_flutter/services/api_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<dynamic> _categories = [];

  final List<dynamic> _fallbackCategories = [
    {
      'tenLoaiCongViec': 'Graphics & Design',
      'dsNhomChiTietLoai': [
        {
          'tenNhom': 'Logo & Brand Identity',
          'hinhAnh': 'https://fiverrnew.cybersoft.edu.vn/images/lcv1.jpg',
          'dsChiTietLoai': [
            {'tenChiTiet': 'Logo Design'},
            {'tenChiTiet': 'Brand Style Guides'},
          ]
        },
        {
          'tenNhom': 'Web & App Design',
          'hinhAnh': 'https://fiverrnew.cybersoft.edu.vn/images/lcv2.jpg',
          'dsChiTietLoai': [
            {'tenChiTiet': 'Website Design'},
            {'tenChiTiet': 'App Design'},
          ]
        }
      ]
    },
    {
      'tenLoaiCongViec': 'Digital Marketing',
      'dsNhomChiTietLoai': [
        {
          'tenNhom': 'Social Media Marketing',
          'hinhAnh': 'https://fiverrnew.cybersoft.edu.vn/images/lcv3.jpg',
          'dsChiTietLoai': [
            {'tenChiTiet': 'Social Media Advertising'},
          ]
        }
      ]
    },
    {
      'tenLoaiCongViec': 'Writing & Translation',
      'dsNhomChiTietLoai': [
        {
          'tenNhom': 'Articles & Blog Posts',
          'hinhAnh': 'https://fiverrnew.cybersoft.edu.vn/images/lcv4.jpg',
          'dsChiTietLoai': [
            {'tenChiTiet': 'Article Writing'},
          ]
        }
      ]
    },
    {
      'tenLoaiCongViec': 'Video & Animation',
      'dsNhomChiTietLoai': [
        {
          'tenNhom': 'Video Editing',
          'hinhAnh': 'https://fiverrnew.cybersoft.edu.vn/images/lcv5.jpg',
          'dsChiTietLoai': [
            {'tenChiTiet': 'Video Editing'},
          ]
        }
      ]
    },
    {
      'tenLoaiCongViec': 'Programming & Tech',
      'dsNhomChiTietLoai': [
        {
          'tenNhom': 'Website Development',
          'hinhAnh': 'https://fiverrnew.cybersoft.edu.vn/images/lcv6.jpg',
          'dsChiTietLoai': [
            {'tenChiTiet': 'WordPress'},
          ]
        }
      ]
    }
  ];

  @override
  void initState() {
    super.initState();
    _categories = List.from(_fallbackCategories);
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final response = await ApiService().dio.get('cong-viec/lay-menu-loai-cong-viec');
      if (response.statusCode == 200) {
        final List<dynamic> content = response.data['content'] ?? [];
        if (content.isNotEmpty && mounted) {
          setState(() {
            _categories = content;
          });
        }
      }
    } catch (e) {
      
    }
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('graphic') || name.contains('design')) {
      return Icons.brush_outlined;
    } else if (name.contains('marketing') || name.contains('digital')) {
      return Icons.campaign_outlined;
    } else if (name.contains('writing') || name.contains('translation')) {
      return Icons.article_outlined;
    } else if (name.contains('video') || name.contains('animation')) {
      return Icons.movie_outlined;
    } else if (name.contains('music') || name.contains('audio')) {
      return Icons.audiotrack_outlined;
    } else if (name.contains('programming') || name.contains('tech') || name.contains('code')) {
      return Icons.code_outlined;
    } else if (name.contains('data')) {
      return Icons.storage_outlined;
    } else if (name.contains('business')) {
      return Icons.business_center_outlined;
    }
    return Icons.category_outlined;
  }

  String _getSubcategoriesPreview(List<dynamic> groups) {
    if (groups.isEmpty) return 'Explore services';
    final List<String> previews = [];
    for (var i = 0; i < groups.length && i < 2; i++) {
      final String name = groups[i]['tenNhom']?.toString() ?? '';
      if (name.isNotEmpty) {
        previews.add(name);
      }
    }
    return previews.join(', ');
  }

  void _showSearchDialog() {
    final TextEditingController searchDialogController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Search Fiverr', style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: searchDialogController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'What service are you looking for?',
              prefixIcon: Icon(Icons.search, color: AppColors.primary),
            ),
            onSubmitted: (query) {
              Navigator.pop(context);
              if (query.trim().isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => JobListScreen(searchQuery: query),
                  ),
                );
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final query = searchDialogController.text;
                Navigator.pop(context);
                if (query.trim().isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JobListScreen(searchQuery: query),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Search', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FBF9),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          title: const Text(
            'Categories',
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: AppColors.textDark),
              onPressed: _showSearchDialog,
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textLight,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: [
              Tab(text: 'Categories'),
              Tab(text: 'Interests'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            
            _buildCategoriesList(context),
            
            _buildInterestsList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesList(BuildContext context) {
    return ListView.separated(
      itemCount: _categories.length,
      padding: const EdgeInsets.symmetric(vertical: 8),
      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, index) {
        final category = _categories[index];
        final String name = category['tenLoaiCongViec']?.toString() ?? '';
        final groups = category['dsNhomChiTietLoai'] as List<dynamic>? ?? [];
        
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getCategoryIcon(name),
              color: const Color(0xFF147A53),
              size: 24,
            ),
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
              fontSize: 15,
            ),
          ),
          subtitle: Text(
            _getSubcategoriesPreview(groups),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 12,
            ),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppColors.textLight, size: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => JobListScreen(
                  searchQuery: name,
                  subcategoryGroups: groups,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInterestsList(BuildContext context) {
    final list = [
      'Logo & Brand Identity',
      'WordPress Development',
      'Illustration & Vector Drawing',
      'Social Media Design',
      'UI/UX Design',
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          child: ListTile(
            title: Text(
              list[index],
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark, fontSize: 14),
            ),
            trailing: const Icon(Icons.arrow_forward, color: AppColors.primary, size: 18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => JobListScreen(searchQuery: list[index]),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
