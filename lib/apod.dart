import 'package:nasa_explorer/html_to_text.dart'; // NEW

class Apod {
  const Apod({
    required this.date,
    required this.title,
    required this.explanation,
    required this.mediaType,
    this.imageUrl,
    this.credit,
  });

  factory Apod.fromJson(Map<String, dynamic> json) {
    // NEW: everything down to its closing }
    final mediaType = json['media_type'] as String;
    final hdurl = json['hdurl'] as String?;

    final explanation = htmlToText(json['explanation'] as String)
        .replaceFirst(RegExp(r'^Explanation:\s*'), '');

    final credit = htmlToText(json['credit'] as String? ?? '');

    final imageUrl = mediaType == 'image' && hdurl != null && hdurl.isNotEmpty
        ? '${hdurl.replaceFirst('content/dam/', 'dynamicimage/assets/')}?w=1200&fit=clip'
        : null;

    return Apod(
      date: json['date'] as String,
      title: json['title'] as String,
      explanation: explanation,
      mediaType: mediaType,
      imageUrl: imageUrl,
      credit: credit.isEmpty ? null : credit,
    );
  }

  final String date;
  final String title;
  final String explanation;
  final String mediaType;
  final String? imageUrl;
  final String? credit;
}
