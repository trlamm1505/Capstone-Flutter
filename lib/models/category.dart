import 'package:flutter/material.dart';

class SubCategory {
  final String name;
  final String description;

  const SubCategory({
    required this.name,
    required this.description,
  });
}

class Category {
  final String name;
  final String description;
  final IconData icon;
  final List<SubCategory> subcategories;

  const Category({
    required this.name,
    required this.description,
    required this.icon,
    this.subcategories = const [],
  });
}

final List<Category> mockCategories = [
  const Category(
    name: 'Graphics & Design',
    description: 'Logo & Brand Identity, Gaming',
    icon: Icons.edit_note,
    subcategories: [
      SubCategory(name: 'Logo Design', description: 'Create brand identity'),
      SubCategory(name: 'Brand Style Guides', description: 'Define your brand voice'),
      SubCategory(name: 'Game Art', description: 'Assets for 2D/3D games'),
      SubCategory(name: 'Business Cards & Stationery', description: 'Professional stationery design'),
    ],
  ),
  const Category(
    name: 'Digital Marketing',
    description: 'Social Media Marketing, Search Engine Optimization (SEO)',
    icon: Icons.campaign,
    subcategories: [
      SubCategory(name: 'Social Media Marketing', description: 'Promote your brand'),
      SubCategory(name: 'Search Engine Optimization', description: 'Rank higher on Google'),
      SubCategory(name: 'Local SEO', description: 'Target nearby customers'),
      SubCategory(name: 'Video Marketing', description: 'Promotional video strategies'),
    ],
  ),
  const Category(
    name: 'Writing & Translation',
    description: 'Articles & Blog Posts, Translation',
    icon: Icons.article,
    subcategories: [
      SubCategory(name: 'Articles & Blog Posts', description: 'SEO optimized content'),
      SubCategory(name: 'Translation', description: 'Translate documents to any language'),
      SubCategory(name: 'Proofreading & Editing', description: 'Polishing your drafts'),
    ],
  ),
  const Category(
    name: 'Video & Animation',
    description: 'Video Editing, Video Ads & Commercials',
    icon: Icons.videocam,
    subcategories: [
      SubCategory(name: 'Video Editing', description: 'Professional post-production'),
      SubCategory(name: 'Video Ads & Commercials', description: 'High converting video ads'),
      SubCategory(name: 'Character Animation', description: '3D and 2D animation'),
    ],
  ),
  const Category(
    name: 'Music & Audio',
    description: 'Producers & Composers, Mixing & Mastering',
    icon: Icons.music_note,
    subcategories: [
      SubCategory(name: 'Voice Over', description: 'Professional voices for your videos'),
      SubCategory(name: 'Mixing & Mastering', description: 'Get radio-ready sound'),
      SubCategory(name: 'Producers & Composers', description: 'Original music tracks'),
    ],
  ),
  const Category(
    name: 'Programming & Tech',
    description: 'Website Development, Website Maintenance',
    icon: Icons.code,
    subcategories: [
      SubCategory(name: 'Website Development', description: 'WordPress, React, HTML/CSS'),
      SubCategory(name: 'Mobile Apps', description: 'Flutter, React Native, Swift'),
      SubCategory(name: 'Game Development', description: 'Unity, Unreal Engine'),
      SubCategory(name: 'Databases', description: 'SQL, NoSQL database setup'),
    ],
  ),
  const Category(
    name: 'Data',
    description: 'Databases, Data Processing',
    icon: Icons.bar_chart,
    subcategories: [
      SubCategory(name: 'Data Entry', description: 'Virtual typing and sorting'),
      SubCategory(name: 'Data Analysis', description: 'Extract insights from your data'),
      SubCategory(name: 'Databases', description: 'SQL/NoSQL solutions'),
    ],
  ),
  const Category(
    name: 'Business',
    description: 'Virtual Assistant, E-Commerce Management',
    icon: Icons.business,
    subcategories: [
      SubCategory(name: 'Virtual Assistant', description: 'Administrative support'),
      SubCategory(name: 'E-Commerce Management', description: 'Manage Shopify or Amazon store'),
      SubCategory(name: 'Market Research', description: 'Industry and competitor analysis'),
    ],
  ),
];
