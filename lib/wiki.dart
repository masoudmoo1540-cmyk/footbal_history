import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ویکی‌مدیا درخواست بدون User-Agent را رد می‌کند
const wikiHeaders = {'User-Agent': 'FootballHistoryApp/1.0 (Flutter student project)'};

class Wiki {
  final String? photo;
  final String bio;
  Wiki(this.photo, this.bio);

  static final _memory = <String, Future<Wiki>>{};

  static Future<Wiki> get(String title) => _memory[title] ??= _load(title).catchError((Object e) {
        _memory.remove(title); // تا دفعه بعد دوباره تلاش شود
        throw e;
      });

  static Future<Map<String, dynamic>> _query(String lang, Map<String, String> params) async {
    final uri = Uri.https('$lang.wikipedia.org', '/w/api.php',
        {'action': 'query', 'format': 'json', 'formatversion': '2', 'redirects': '1', ...params});
    final res = await http.get(uri, headers: wikiHeaders).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    return jsonDecode(utf8.decode(res.bodyBytes))['query']['pages'][0];
  }

  static Future<Wiki> _load(String title) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('wiki:$title');
    if (saved != null) {
      final j = jsonDecode(saved);
      return Wiki(j['photo'], j['bio']);
    }
    final en = await _query('en', {
      'titles': title,
      'prop': 'pageimages|langlinks',
      'piprop': 'thumbnail',
      'pithumbsize': '700',
      'lllang': 'fa',
    });
    final links = en['langlinks'] as List?;
    var bio = '';
    if (links != null && links.isNotEmpty) {
      final fa = await _query('fa', {'titles': links[0]['title'], 'prop': 'extracts', 'explaintext': '1'});
      bio = fa['extract'] ?? '';
    }
    final photo = en['thumbnail']?['source'] as String?;
    if (bio.isNotEmpty) {
      await prefs.setString('wiki:$title', jsonEncode({'photo': photo, 'bio': bio}));
    }
    return Wiki(photo, bio);
  }
}
