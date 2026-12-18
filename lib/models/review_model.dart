class ReviewModel {
  final String id;
  final String listingId;
  final String reviewerId;
  final String? reviewerName;
  final double rating;
  final String? comment;
  final DateTime? createdAt;

  const ReviewModel({
    required this.id,
    required this.listingId,
    required this.reviewerId,
    this.reviewerName,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: (map['id'] ?? '').toString(),
      listingId: (map['listing_id'] ?? '').toString(),
      reviewerId: (map['reviewer_id'] ?? '').toString(),
      reviewerName: map['reviewer_name']?.toString(),
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      comment: map['comment']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listing_id': listingId,
      'reviewer_id': reviewerId,
      if (reviewerName != null) 'reviewer_name': reviewerName,
      'rating': rating,
      if (comment != null) 'comment': comment,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
