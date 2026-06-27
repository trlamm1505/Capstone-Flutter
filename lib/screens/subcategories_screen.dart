import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';
import 'package:capstone_flutter/screens/job_list_screen.dart';

class SubcategoriesScreen extends StatelessWidget {
  final String categoryName;
  final List<dynamic> subcategoryGroups;

  const SubcategoriesScreen({
    super.key,
    required this.categoryName,
    required this.subcategoryGroups,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          categoryName,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: subcategoryGroups.length,
        itemBuilder: (context, index) {
          final group = subcategoryGroups[index];
          final String groupName = group['tenNhom']?.toString() ?? '';
          final String imgUrl = group['hinhAnh']?.toString() ?? '';
          final List<dynamic> details = group['dsChiTietLoai'] as List<dynamic>? ?? [];

          final formattedImgUrl = imgUrl.startsWith('http')
              ? imgUrl
              : 'https://fiverrnew.cybersoft.edu.vn/$imgUrl';

          return Container(
            margin: const EdgeInsets.only(bottom: 20),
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
                  child: Stack(
                    children: [
                      Image.network(
                        formattedImgUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 120,
                            color: AppColors.border,
                            child: const Icon(Icons.image_outlined, color: AppColors.textLight, size: 40),
                          );
                        },
                      ),
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 12,
                        child: Text(
                          groupName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: details.map((detail) {
                      final String detailName = detail['tenChiTiet']?.toString() ?? '';
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        title: Text(
                          detailName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 16, color: AppColors.textLight),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => JobListScreen(searchQuery: detailName),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
