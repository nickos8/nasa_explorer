class Apod {
  const Apod({
    required this.date,
    required this.title,
    required this.explanation,
    required this.mediaType,
    this.imageUrl,
    this.credit,
  });

  final String date;
  final String title;
  final String explanation;
  final String mediaType;
  final String? imageUrl;
  final String? credit;
}
