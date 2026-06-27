import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/models/category.dart';
import 'package:capstone_flutter/models/job.dart';
import 'package:capstone_flutter/screens/job_detail_screen.dart';
import 'package:capstone_flutter/services/api_service.dart';

class JobListScreen extends StatefulWidget {
  final String searchQuery;
  final Category? category;
  final List<dynamic>? subcategoryGroups;

  const JobListScreen({
    super.key,
    required this.searchQuery,
    this.category,
    this.subcategoryGroups,
  });

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Job> _jobs = [];
  List<String> _tags = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _favoritedJobIds = {};
  
  String _activeSort = 'Relevance';
  final List<String> _sortOptions = ['Relevance', 'Price: Low to High', 'Price: High to Low', 'Top Rated'];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.searchQuery;
    _buildTagsList();
    _fetchJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _buildTagsList() {
    if (widget.subcategoryGroups != null && widget.subcategoryGroups!.isNotEmpty) {
      final List<String> extracted = [];
      for (var group in widget.subcategoryGroups!) {
        
        final List<dynamic> details = group['dsChiTietLoai'] as List<dynamic>? ?? [];
        for (var detail in details) {
          final String detailName = detail['tenChiTiet']?.toString() ?? '';
          if (detailName.isNotEmpty && !extracted.contains(detailName)) {
            extracted.add(detailName);
          }
        }
        
        if (details.isEmpty) {
          final String groupName = group['tenNhom']?.toString() ?? '';
          if (groupName.isNotEmpty && !extracted.contains(groupName)) {
            extracted.add(groupName);
          }
        }
      }
      setState(() {
        _tags = extracted;
      });
    } else {
      _fetchCategoryMenuAsTags();
    }
  }

  Future<void> _fetchCategoryMenuAsTags() async {
    try {
      final response = await ApiService().dio.get('cong-viec/lay-menu-loai-cong-viec');
      if (response.statusCode == 200) {
        final List<dynamic> content = response.data['content'] ?? [];
        final List<String> names = [];
        for (var cat in content) {
          final String name = cat['tenLoaiCongViec']?.toString() ?? '';
          if (name.isNotEmpty) {
            names.add(name);
          }
        }
        if (mounted) {
          setState(() {
            _tags = names;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _tags = ['Design', 'Coding', 'Writing', 'Video', 'SEO'];
        });
      }
    }
  }

  String _getSafeSearchQuery(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('graphic') || lower.contains('design')) {
      return 'design';
    } else if (lower.contains('marketing') || lower.contains('digital')) {
      return 'marketing';
    } else if (lower.contains('writing') || lower.contains('translation')) {
      return 'writing';
    } else if (lower.contains('video') || lower.contains('animation')) {
      return 'video';
    } else if (lower.contains('music') || lower.contains('audio')) {
      return 'music';
    } else if (lower.contains('programming') || lower.contains('tech') || lower.contains('code')) {
      return 'website';
    } else if (lower.contains('data')) {
      return 'data';
    } else if (lower.contains('business')) {
      return 'business';
    }
    
    return query.replaceAll('&', '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _fetchJobs() async {
    _fetchJobsWithQuery(_searchController.text);
  }

  Future<void> _fetchJobsWithQuery(String query) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final safeQuery = _getSafeSearchQuery(query);
      final encodedQuery = Uri.encodeComponent(safeQuery);
      final response = await ApiService().dio.get(
        'cong-viec/lay-danh-sach-cong-viec-theo-ten/$encodedQuery',
      );

      if (response.statusCode == 200) {
        final List<dynamic> content = response.data['content'] ?? [];
        if (mounted) {
          setState(() {
            _jobs = content.map((json) => Job.fromApiJson(json)).toList();
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'Failed to load services from server.';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error connecting to server: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  List<Job> get _filteredAndSortedJobs {
    List<Job> list = List.from(_jobs);
    
    if (_activeSort == 'Price: Low to High') {
      list.sort((a, b) => a.startingPrice.compareTo(b.startingPrice));
    } else if (_activeSort == 'Price: High to Low') {
      list.sort((a, b) => b.startingPrice.compareTo(a.startingPrice));
    } else if (_activeSort == 'Top Rated') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    
    return list;
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (_favoritedJobIds.contains(id)) {
        _favoritedJobIds.remove(id);
      } else {
        _favoritedJobIds.add(id);
      }
    });
  }

  void _onTagSelected(String tagName) {
    setState(() {
      _searchController.text = tagName;
    });
    _fetchJobsWithQuery(tagName);
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Sort By',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const Divider(height: 1),
              ..._sortOptions.map((option) {
                final isSelected = _activeSort == option;
                return ListTile(
                  title: Text(
                    option,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primary : AppColors.textDark,
                    ),
                  ),
                  trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
                  onTap: () {
                    setState(() {
                      _activeSort = option;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayJobs = _filteredAndSortedJobs;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F0),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (query) {
              if (query.trim().isNotEmpty) {
                _fetchJobsWithQuery(query);
              }
            },
            decoration: const InputDecoration(
              hintText: 'Search services...',
              hintStyle: TextStyle(color: AppColors.textLight, fontSize: 13),
              prefixIcon: Icon(Icons.search, color: AppColors.textLight, size: 18),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.textDark),
            onPressed: _showSortBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          
          Container(
            color: Colors.white,
            height: 48,
            child: _tags.isEmpty
                ? const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    itemCount: _tags.length,
                    itemBuilder: (context, index) {
                      final tagName = _tags[index];
                      final isSelected = _searchController.text.toLowerCase() == tagName.toLowerCase();
                      
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(tagName),
                          selected: isSelected,
                          selectedColor: const Color(0xFFE8F5E9),
                          backgroundColor: const Color(0xFFF0F2F0),
                          labelStyle: TextStyle(
                            color: isSelected ? const Color(0xFF147A53) : AppColors.textDark,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected ? const Color(0xFF147A53) : Colors.transparent,
                              width: 0.8,
                            ),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              _onTagSelected(tagName);
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
          
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                const Text(
                  'Shop by',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 28,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildFilterChip('All', false),
                        _buildFilterChip('Categories', true),
                        _buildFilterChip('Style', false),
                        _buildFilterChip('Service', false),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isLoading ? 'Searching...' : '${displayJobs.length} services available',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                InkWell(
                  onTap: _showSortBottomSheet,
                  child: Row(
                    children: [
                      Text(
                        _activeSort,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.primary, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _buildBody(displayJobs),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      child: Chip(
        label: Text(label),
        backgroundColor: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF147A53) : AppColors.textDark,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 10,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? const Color(0xFF147A53) : AppColors.border,
            width: 0.8,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Job> displayJobs) {
    if (_isLoading) {
      return _buildShimmerLoading();
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textLight),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchJobs,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (displayJobs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.search_off, size: 64, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              const Text(
                'No services found',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Text(
                'We couldn\'t find any services matching "${_searchController.text}". Try searching for something else.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textLight, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: displayJobs.length,
      itemBuilder: (context, index) {
        final job = displayJobs[index];
        final isFavorited = _favoritedJobIds.contains(job.id);
        return _buildJobCard(job, isFavorited);
      },
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 124,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F0),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 80, height: 12, color: const Color(0xFFF0F2F0)),
                    const SizedBox(height: 12),
                    Container(width: double.infinity, height: 16, color: const Color(0xFFF0F2F0)),
                    const SizedBox(height: 8),
                    Container(width: 150, height: 14, color: const Color(0xFFF0F2F0)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildJobCard(Job job, bool isFavorited) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => JobDetailScreen(job: job),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    job.imageUrls.isNotEmpty ? job.imageUrls[0] : '',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100,
                        height: 100,
                        color: const Color(0xFFF0F2F0),
                        child: const Icon(Icons.image_outlined, color: AppColors.textLight),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundImage: NetworkImage(job.sellerAvatarUrl),
                            backgroundColor: AppColors.border,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              job.sellerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _toggleFavorite(job.id),
                            child: Icon(
                              isFavorited ? Icons.favorite : Icons.favorite_border,
                              color: isFavorited ? Colors.red : AppColors.textLight,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      
                      Text(
                        job.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppColors.starRating, size: 14),
                              const SizedBox(width: 2),
                              Text(
                                job.rating.toString(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '(${job.reviewCount})',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ],
                          ),
                          
                          Text(
                            'From \$${job.startingPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
