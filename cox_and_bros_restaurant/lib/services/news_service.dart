import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class NewsItem {
  final String title;
  final String description;
  final String link;
  final String pubDate;

  const NewsItem({
    required this.title,
    required this.description,
    required this.link,
    required this.pubDate,
  });
}

class NewsService {
  static const _rssUrl = 'https://www.rfi.fr/fr/afrique/rss';

  static Future<List<NewsItem>> fetchWorldNews() async {
    try {
      final res = await http
          .get(Uri.parse(_rssUrl))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];

      final xml = XmlDocument.parse(res.body);
      final items = xml.findAllElements('item');

      return items.map((item) {
        String getText(String tag) =>
            item.getElement(tag)?.innerText.trim() ?? '';

        return NewsItem(
          title: getText('title'),
          description: getText('description'),
          link: getText('link'),
          pubDate: getText('pubDate'),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
