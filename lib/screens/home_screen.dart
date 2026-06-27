import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/screens/job_list_screen.dart';
import 'package:capstone_flutter/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onSeeAllPressed;

  const HomeScreen({
    super.key,
    required this.onSeeAllPressed,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> _popularServices = [];

  final List<Map<String, String>> _fallbackServices = [
    {
      'title': 'LOGO',
      'imageUrl': 'https://fiverrnew.cybersoft.edu.vn/images/lcv1.jpg',
    },
    {
      'title': 'Social',
      'imageUrl': 'https://fiverrnew.cybersoft.edu.vn/images/lcv3.jpg',
    },
    {
      'title': 'Web Design',
      'imageUrl': 'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=350',
    },
    {
      'title': 'Video Editing',
      'imageUrl': 'https://images.unsplash.com/photo-1536240478700-b869070f9279?w=350',
    },
  ];

  @override
  void initState() {
    super.initState();
    
    _popularServices = List.from(_fallbackServices);
    _fetchPopularServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPopularServices() async {
    try {
      final response = await ApiService().dio.get('cong-viec/lay-menu-loai-cong-viec');
      if (response.statusCode == 200) {
        final List<dynamic> content = response.data['content'] ?? [];
        final List<Map<String, String>> parsedGroups = [];
        
        for (var category in content) {
          final list = category['dsNhomChiTietLoai'] as List<dynamic>? ?? [];
          for (var group in list) {
            final String imgUrl = group['hinhAnh']?.toString() ?? '';
            final String title = group['tenNhom']?.toString() ?? '';
            if (imgUrl.isNotEmpty && title.isNotEmpty) {
              final formattedUrl = imgUrl.startsWith('http') 
                  ? imgUrl 
                  : 'https://fiverrnew.cybersoft.edu.vn/$imgUrl';
              parsedGroups.add({
                'title': title,
                'imageUrl': formattedUrl,
              });
            }
          }
        }
        
        if (parsedGroups.isNotEmpty) {
          
          final List<Map<String, String>> reordered = [];
          Map<String, String>? logoItem;
          Map<String, String>? socialItem;

          for (var item in parsedGroups) {
            final titleLower = item['title']!.toLowerCase().trim();
            if (titleLower == 'logo') {
              logoItem = item;
            } else if (titleLower == 'social') {
              socialItem = item;
            }
          }

          if (logoItem == null) {
            for (var item in parsedGroups) {
              if (item['title']!.toLowerCase().contains('logo')) {
                logoItem = item;
                break;
              }
            }
          }
          if (socialItem == null) {
            for (var item in parsedGroups) {
              if (item['title']!.toLowerCase().contains('social')) {
                socialItem = item;
                break;
              }
            }
          }

          if (logoItem != null) {
            reordered.add(logoItem);
          }
          if (socialItem != null) {
            reordered.add(socialItem);
          }

          for (var item in parsedGroups) {
            if (item != logoItem && item != socialItem) {
              reordered.add(item);
            }
          }

          print('FIVERR_POPULAR_SERVICES_ORDER: ${reordered.map((e) => e['title']).toList()}');

          if (mounted) {
            setState(() {
              _popularServices = reordered;
            });
          }
        }
      }
    } catch (e) {
      
    }
  }

  void _navigateToSearch(String query) {
    if (query.trim().isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JobListScreen(searchQuery: query),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = ApiService().userName;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A4E35),
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'fiverr',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -1.2,
              ),
            ),
            const Text(
              '.',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined, color: Colors.white, size: 24),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  height: 160,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF0A4E35),
                        Color(0xFF147A53),
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName != null ? 'Welcome back,' : 'Find the perfect',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userName != null ? userName : 'freelance services',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                Positioned(
                  bottom: -25,
                  left: 16,
                  right: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _navigateToSearch,
                      decoration: InputDecoration(
                        hintText: 'Search services...',
                        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 15),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF147A53), size: 24),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: CircleAvatar(
                            backgroundColor: AppColors.primary,
                            radius: 20,
                            child: IconButton(
                              icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                              onPressed: () => _navigateToSearch(_searchController.text),
                            ),
                          ),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 45),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCategoryCircle(Icons.brush_outlined, 'Design', 'logo'),
                  _buildCategoryCircle(Icons.code, 'Coding', 'website'),
                  _buildCategoryCircle(Icons.edit_note, 'Writing', 'writing'),
                  _buildCategoryCircle(Icons.play_circle_outline, 'Video', 'video'),
                  _buildCategoryCircle(Icons.trending_up, 'SEO', 'seo'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Services',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onSeeAllPressed,
                    child: const Row(
                      children: [
                        Text(
                          'See All',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(Icons.chevron_right, color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                itemCount: _popularServices.length,
                itemBuilder: (context, index) {
                  final item = _popularServices[index];
                  return _buildPopularServiceCard(
                    title: item['title']!,
                    imageUrl: item['imageUrl']!,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Image.network(
                      'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?w=600',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomRight,
                          end: Alignment.topLeft,
                          colors: [
                            Colors.black.withOpacity(0.85),
                            Colors.black.withOpacity(0.2),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'MADE ON FIVERR',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Explore beautiful work, made by Fiverr freelancers',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Inspiring Work & Projects',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                children: [
                  _buildShowcaseCard(
                    title: 'UI/UX Mobile Design',
                    designer: 'Alex Rivers',
                    imageUrl: 'https://images.unsplash.com/photo-1586717791821-3f44a563fa4c?w=350',
                    avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
                  ),
                  _buildShowcaseCard(
                    title: 'Branding Identity Package',
                    designer: 'Sofia Patel',
                    imageUrl: 'https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?w=350',
                    avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
                  ),
                  _buildShowcaseCard(
                    title: 'Flat Vector Illustration',
                    designer: 'Lukas K.',
                    imageUrl: 'https://images.unsplash.com/photo-1579783900882-c0d3dad7b119?w=350',
                    avatarUrl: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCircle(IconData icon, String label, String query) {
    return GestureDetector(
      onTap: () => _navigateToSearch(query),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: AppColors.border, width: 0.8),
            ),
            child: Icon(icon, color: const Color(0xFF147A53), size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularServiceCard({required String title, required String imageUrl}) {
    return GestureDetector(
      onTap: () => _navigateToSearch(title),
      child: Container(
        width: 140,
        margin: const EdgeInsets.symmetric(horizontal: 6.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  imageUrl,
                  height: double.infinity,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.border,
                      child: const Icon(Icons.image, color: AppColors.textLight),
                    );
                  },
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowcaseCard({
    required String title,
    required String designer,
    required String imageUrl,
    required String avatarUrl,
  }) {
    return Container(
      width: 220,
      margin: const EdgeInsets.symmetric(horizontal: 6.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              imageUrl,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 120,
                  color: AppColors.border,
                  child: const Icon(Icons.image, color: AppColors.textLight),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundImage: NetworkImage(avatarUrl),
                  backgroundColor: AppColors.border,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'by $designer',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
