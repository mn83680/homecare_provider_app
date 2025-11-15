class Review {
  final int id;
  final int customerId;
  final int rating; // 1..5
  final String reviewText;
  final int providerId;
  final int requestId;
  final double? sentimentScore;
  final String? sentiment;
  final bool isVisible;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.customerId,
    required this.rating,
    required this.reviewText,
    required this.providerId,
    required this.requestId,
    this.sentimentScore,
    this.sentiment,
    required this.isVisible,
    required this.createdAt,
  });
}
