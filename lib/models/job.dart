class Review {
  final String author;
  final String avatarUrl;
  final String country;
  final double rating;
  final String content;
  final String date;

  const Review({
    required this.author,
    required this.avatarUrl,
    required this.country,
    required this.rating,
    required this.content,
    required this.date,
  });

  factory Review.fromApiJson(Map<String, dynamic> json) {
    final defaultAvatar = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';
    final avatar = json['avatar']?.toString() ?? '';
    return Review(
      author: json['tenNguoiBinhLuan']?.toString() ?? 'User',
      avatarUrl: avatar.isNotEmpty ? avatar : defaultAvatar,
      country: 'Vietnam',
      rating: (json['saoBinhLuan'] ?? 5).toDouble(),
      content: json['noiDung']?.toString() ?? '',
      date: json['ngayBinhLuan']?.toString() ?? 'Just now',
    );
  }
}

class PricePackage {
  final String type; 
  final double price;
  final String title;
  final String description;
  final int deliveryDays;
  final int revisions; 
  final int concepts;
  final Map<String, bool> features;

  const PricePackage({
    required this.type,
    required this.price,
    required this.title,
    required this.description,
    required this.deliveryDays,
    required this.revisions,
    required this.concepts,
    required this.features,
  });
}

class FAQ {
  final String question;
  final String answer;

  const FAQ({
    required this.question,
    required this.answer,
  });
}

class Job {
  final String id;
  final String title;
  final String sellerName;
  final String sellerLevel;
  final String sellerAvatarUrl;
  final double rating;
  final int reviewCount;
  final double startingPrice;
  final List<String> imageUrls;
  final String description;
  final List<PricePackage> packages;
  final List<FAQ> faqs;
  final List<Review> reviews;

  const Job({
    required this.id,
    required this.title,
    required this.sellerName,
    required this.sellerLevel,
    required this.sellerAvatarUrl,
    required this.rating,
    required this.reviewCount,
    required this.startingPrice,
    required this.imageUrls,
    required this.description,
    required this.packages,
    required this.faqs,
    required this.reviews,
  });

  factory Job.fromApiJson(Map<String, dynamic> json) {
    final congViec = json['congViec'] as Map<String, dynamic>? ?? {};
    final avatarUrl = json['avatar']?.toString() ?? '';
    final defaultAvatar = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';
    
    final shortDesc = congViec['moTaNgan']?.toString() ?? '';
    final price = (congViec['giaTien'] ?? 10).toDouble();

    return Job(
      id: congViec['id']?.toString() ?? json['id']?.toString() ?? '',
      title: congViec['tenCongViec']?.toString() ?? '',
      sellerName: json['tenNguoiTao']?.toString() ?? 'Seller',
      sellerLevel: 'Top Rated',
      sellerAvatarUrl: avatarUrl.isNotEmpty ? avatarUrl : defaultAvatar,
      rating: (congViec['saoCongViec'] ?? 5).toDouble(),
      reviewCount: congViec['danhGia'] as int? ?? 0,
      startingPrice: price,
      imageUrls: [congViec['hinhAnh']?.toString() ?? ''],
      description: congViec['moTa']?.toString() ?? '',
      packages: [
        PricePackage(
          type: 'Basic',
          price: price,
          title: 'Basic Package',
          description: shortDesc.isNotEmpty ? shortDesc : 'Basic job delivery and service.',
          deliveryDays: 3,
          revisions: -1,
          concepts: 1,
          features: const {
            'Logo transparency': true,
            'Vector file': false,
            'Printable file': true,
            '3D mockup': false,
            'Source file': false,
            'Social media kit': false,
          },
        ),
        PricePackage(
          type: 'Standard',
          price: price * 2,
          title: 'Standard Package',
          description: 'Standard version of the service with extra revisions and source files.',
          deliveryDays: 5,
          revisions: 5,
          concepts: 2,
          features: const {
            'Logo transparency': true,
            'Vector file': true,
            'Printable file': true,
            '3D mockup': true,
            'Source file': true,
            'Social media kit': false,
          },
        ),
        PricePackage(
          type: 'Premium',
          price: price * 4,
          title: 'Premium Package',
          description: 'Full professional service suite including all source files and VIP priority support.',
          deliveryDays: 7,
          revisions: -1,
          concepts: 3,
          features: const {
            'Logo transparency': true,
            'Vector file': true,
            'Printable file': true,
            '3D mockup': true,
            'Source file': true,
            'Social media kit': true,
          },
        ),
      ],
      faqs: const [
        FAQ(
          question: 'What do I need to get started?',
          answer: 'Please provide details about your business, target audience, color preferences, and any branding materials you currently have.',
        ),
        FAQ(
          question: 'What is a vector/source file?',
          answer: 'Vector/source files (.ai or .eps) are the original files that allow you to resize and scale the logo to any dimension without losing quality.',
        ),
      ],
      reviews: const [],
    );
  }
}

final List<Job> mockJobs = [
  Job(
    id: '1',
    title: 'Do trendy minimalist business logo design',
    sellerName: 'Margaret',
    sellerLevel: 'Level 1',
    sellerAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
    rating: 4.9,
    reviewCount: 44,
    startingPrice: 20.00,
    imageUrls: [
      'https://images.unsplash.com/photo-1626785774573-4b799315345d?w=600',
      'https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?w=600',
      'https://images.unsplash.com/photo-1626785774625-ddcddc3445e9?w=600',
    ],
    description: 'Are you in search of a sleek, stylish, and impactful logo that captures your brand\'s core essence? You have come to the right place! I specialize in modern and minimalist business logo design that helps your company stand out.',
    packages: [
      const PricePackage(
        type: 'Basic',
        price: 20.00,
        title: '1 Logo design concepts',
        description: '1 High-quality design concepts. Files Formats: JPEG, PNG + Unlimited revisions',
        deliveryDays: 3,
        revisions: -1,
        concepts: 1,
        features: {
          'Logo transparency': true,
          'Vector file': false,
          'Printable file': true,
          '3D mockup': false,
          'Source file': false,
          'Social media kit': false,
        },
      ),
      const PricePackage(
        type: 'Standard',
        price: 40.00,
        title: '2 Logo design concepts',
        description: '2 High-quality design concepts. Files Formats: JPEG, PNG, Vector, Source files + Unlimited revisions',
        deliveryDays: 3,
        revisions: -1,
        concepts: 2,
        features: {
          'Logo transparency': true,
          'Vector file': true,
          'Printable file': true,
          '3D mockup': true,
          'Source file': true,
          'Social media kit': false,
        },
      ),
      const PricePackage(
        type: 'Premium',
        price: 80.00,
        title: '3 Logo design concepts',
        description: '3 Premium design concepts. Full branding package including Source, Vector files & Social Media Kit',
        deliveryDays: 5,
        revisions: -1,
        concepts: 3,
        features: {
          'Logo transparency': true,
          'Vector file': true,
          'Printable file': true,
          '3D mockup': true,
          'Source file': true,
          'Social media kit': true,
        },
      ),
    ],
    faqs: [
      const FAQ(
        question: 'What do I need to get started?',
        answer: 'I need your business name, tagline (if any), color preferences, and details about your target audience.',
      ),
      const FAQ(
        question: 'What is a vector/source file?',
        answer: 'Vector/source files (.ai or .eps) are the original files that let you scale your logo to any size without losing quality.',
      ),
    ],
    reviews: [
      const Review(
        author: 'andrewm',
        avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
        country: 'United States',
        rating: 5.0,
        content: 'The seller exceeded my expectations in every way. From start to finish, they showed great skill, communication, and speed.',
        date: 'May 12, 2026',
      ),
      const Review(
        author: 'johndoe',
        avatarUrl: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
        country: 'United Kingdom',
        rating: 4.8,
        content: 'Awesome work. Understood exactly what I wanted and revised it quickly. Highly recommend!',
        date: 'May 10, 2026',
      ),
    ],
  ),
  Job(
    id: '2',
    title: 'Do 3d modern minimalist business logo design',
    sellerName: 'David K.',
    sellerLevel: 'Level 2',
    sellerAvatarUrl: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150',
    rating: 4.9,
    reviewCount: 2718,
    startingPrice: 20.00,
    imageUrls: [
      'https://images.unsplash.com/photo-1626785774625-ddcddc3445e9?w=600',
      'https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?w=600',
    ],
    description: 'Get an outstanding 3D modern minimalist business logo design that commands attention. High-resolution renders and commercial use included.',
    packages: [
      const PricePackage(
        type: 'Basic',
        price: 20.00,
        title: '1 3D Concept',
        description: '1 Modern 3D design concept. HQ JPEG and PNG included.',
        deliveryDays: 2,
        revisions: 5,
        concepts: 1,
        features: {
          'Logo transparency': true,
          'Vector file': false,
          'Printable file': true,
          '3D mockup': true,
          'Source file': false,
          'Social media kit': false,
        },
      ),
    ],
    faqs: [],
    reviews: [],
  ),
  Job(
    id: '3',
    title: 'Do modern business logo design with corporate identity',
    sellerName: 'Sophia L.',
    sellerLevel: 'Top Rated',
    sellerAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    rating: 4.9,
    reviewCount: 22504,
    startingPrice: 45.00,
    imageUrls: [
      'https://images.unsplash.com/photo-1611162617213-7d7a39e9b1d7?w=600',
      'https://images.unsplash.com/photo-1626785774573-4b799315345d?w=600',
    ],
    description: 'Transform your brand with a complete corporate visual identity. Hundreds of successful brands launched!',
    packages: [
      const PricePackage(
        type: 'Basic',
        price: 45.00,
        title: 'Corporate Basic',
        description: '2 Logo concepts, Business Card and Letterhead layouts. Source files included.',
        deliveryDays: 4,
        revisions: -1,
        concepts: 2,
        features: {
          'Logo transparency': true,
          'Vector file': true,
          'Printable file': true,
          '3D mockup': true,
          'Source file': true,
          'Social media kit': true,
        },
      ),
    ],
    faqs: [],
    reviews: [],
  ),
];
