import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'data.dart';
import 'main.dart';
import 'wiki.dart';

class Photo extends StatelessWidget {
  final Player p;
  const Photo(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    // پس‌زمینه وقتی عکس نیست: شماره پیراهن بزرگ
    final shirt = Container(
      color: grass,
      alignment: Alignment.center,
      child: Text('${p.number}',
          style: const TextStyle(fontSize: 90, fontWeight: FontWeight.w900, color: Colors.white38)),
    );
    return FutureBuilder<Wiki>(
      future: Wiki.get(p.wiki),
      builder: (_, s) => s.data?.photo == null
          ? shirt
          : CachedNetworkImage(
              imageUrl: s.data!.photo!,
              httpHeaders: wikiHeaders,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              placeholder: (_, __) => shirt,
              errorWidget: (_, __, ___) => shirt,
            ),
    );
  }
}

/// آلبوم کارت بازیکنان
class PlayersGrid extends StatelessWidget {
  const PlayersGrid({super.key});
  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220, childAspectRatio: .68, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: players.length,
        itemBuilder: (context, i) {
          final p = players[i];
          return GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(p))),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(16)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(fit: StackFit.expand, children: [
                  Hero(tag: p.wiki, child: Photo(p)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, night]),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    left: 10,
                    bottom: 10,
                    child: Text('${p.name}\n${p.country}',
                        style: const TextStyle(color: ivory, fontWeight: FontWeight.w800, height: 1.6)),
                  ),
                ]),
              ),
            ),
          );
        },
      );
}

class PlayerPage extends StatefulWidget {
  final Player p;
  const PlayerPage(this.p, {super.key});
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late Future<Wiki> wiki = Wiki.get(widget.p.wiki);

  List<Widget> _bio(String text) {
    final out = <Widget>[];
    for (final line in text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty)) {
      final heading = line.startsWith('==');
      final t = line.replaceAll('=', '').trim();
      if (heading && ['منابع', 'پانویس', 'پیوند', 'جستارهای'].any(t.startsWith)) break;
      out.add(Padding(
        padding: EdgeInsets.only(top: heading ? 18 : 0, bottom: 10),
        child: Text(t,
            textAlign: heading ? TextAlign.start : TextAlign.justify,
            style: TextStyle(
                height: 2,
                fontSize: heading ? 19 : 15,
                fontWeight: heading ? FontWeight.w800 : FontWeight.w400,
                color: heading ? gold : ivory)),
      ));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 420,
          pinned: true,
          backgroundColor: night,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(p.name,
                style: const TextStyle(fontWeight: FontWeight.w900, shadows: [Shadow(blurRadius: 12)])),
            background: Hero(tag: p.wiki, child: Photo(p)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList.list(children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final h in p.honors)
                Chip(
                  avatar: const Icon(Icons.emoji_events, color: night, size: 18),
                  label: Text(h, style: const TextStyle(color: night, fontWeight: FontWeight.w700)),
                  backgroundColor: gold,
                ),
            ]),
            const SizedBox(height: 20),
            FutureBuilder<Wiki>(
              future: wiki,
              builder: (_, s) {
                if (s.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (s.hasError) {
                  return FilledButton(
                    onPressed: () => setState(() {
                      wiki = Wiki.get(p.wiki);
                    }),
                    child: const Text('اینترنت را بررسی کنید و دوباره تلاش کنید'),
                  );
                }
                if (s.data!.bio.isEmpty) return const Text('زندگی‌نامه فارسی پیدا نشد.');
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  ..._bio(s.data!.bio),
                  const Text('متن و عکس: ویکی‌پدیا', style: TextStyle(color: Colors.white54)),
                ]);
              },
            ),
          ]),
        ),
      ]),
    );
  }
}

/// بازی‌ها به شکل تابلوی نتایج
class MatchList extends StatelessWidget {
  const MatchList({super.key});

  Widget _team(String name) => Expanded(
      child: Text(name,
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)));

  Widget _score(String s) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: night, borderRadius: BorderRadius.circular(8)),
      child: Text(s, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: gold)));

  @override
  Widget build(BuildContext context) => ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: matches.length,
        itemBuilder: (context, i) {
          final m = matches[i];
          return Card(
            color: panel,
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              shape: const Border(),
              tilePadding: const EdgeInsets.all(14),
              title: Column(children: [
                Text('${m.title}، ${m.date}', style: const TextStyle(color: gold, fontSize: 14)),
                const SizedBox(height: 12),
                Row(children: [_team(m.home), _score(m.hs), _score(m.as_), _team(m.away)]),
                const SizedBox(height: 8),
                Text(m.note, style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ]),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  child: Text(m.story, style: const TextStyle(height: 2)),
                ),
              ],
            ),
          );
        },
      );
}
