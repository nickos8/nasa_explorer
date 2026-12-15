String htmlToText(String html) {
  var text = html.replaceAll(RegExp(r'<[^>]*>'), '');

  text = text.replaceAllMapped(
    RegExp(r'&#(\d+);'),
    (match) => String.fromCharCode(int.parse(match.group(1)!)),
  );

  text = text
      .replaceAll('&quot;', '"')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&');

  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}
