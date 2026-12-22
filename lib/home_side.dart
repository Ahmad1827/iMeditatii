import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_colors.dart';
import 'app_link.dart';
import 'home_kit.dart';
import 'ui_components.dart' show PbLink;

// ----------------------------------------------------------------- POSTS
class HomePosts extends StatefulWidget {
  final List<Map<String, dynamic>>? posts; // null while loading

  const HomePosts({super.key, required this.posts});

  @override
  State<HomePosts> createState() => _HomePostsState();
}

class _HomePostsState extends State<HomePosts> {
  int _open = -1;

  @override
  Widget build(BuildContext context) {
    final posts = widget.posts;
    return HomeCard(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              'Postări',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: HomeInk.text),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('Anunțuri și articole de la echipa iMeditații', style: TextStyle(fontSize: 14, color: HomeInk.muted)),
          ),
          const SizedBox(height: 10),
          if (posts == null)
            for (var i = 0; i < 3; i++) const _PostGhost()
          else
            for (var i = 0; i < posts.length; i++) ...[
              if (i > 0) _rule(),
              _post(i, posts[i]),
            ],
        ],
      ),
    );
  }

  Widget _rule() => Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 14), color: HomeInk.line);

  Widget _post(int i, Map<String, dynamic> p) {
    final open = _open == i;
    final link = p['link'] as String?;
    final date = '${p['date'] ?? ''}';
    final author = '${p['author'] ?? ''}';

    return HomeTap(
      onTap: () => setState(() => _open = open ? -1 : i),
      builder: (h) => Container(
        decoration: BoxDecoration(color: h ? HomeInk.hover : null, borderRadius: BorderRadius.circular(13)),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${p['title']}',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: HomeInk.text, height: 1.35),
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: homeEase,
                  child: Icon(Icons.expand_more, size: 20, color: HomeInk.muted),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(date.isEmpty ? author : '$author, $date', style: TextStyle(fontSize: 13, color: HomeInk.muted)),
            const SizedBox(height: 7),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: homeEase,
              alignment: Alignment.topLeft,
              child: Text(
                '${p['body']}',
                maxLines: open ? null : 2,
                overflow: open ? null : TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.5, color: HomeInk.text.withOpacity(0.86), height: 1.55),
              ),
            ),
            if (open && link != null && link.isNotEmpty) ...[
              const SizedBox(height: 10),
              AppLink(to: link, child: PbLink(text: 'Deschide', fontSize: 14.5, weight: FontWeight.w600, onTap: () => context.go(link))),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostGhost extends StatelessWidget {
  const _PostGhost();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [HomeBar(210, height: 13), SizedBox(height: 12), HomeBar(130), SizedBox(height: 14), HomeBar(double.infinity), SizedBox(height: 11), HomeBar(240)],
        ),
      );
}

// ----------------------------------------------------------------- FACT
/// "Știai că?": the one coloured card, green like the hills. It changes by
/// itself every 15 seconds, and nothing else on the page is built again then.
class HomeFact extends StatefulWidget {
  const HomeFact({super.key});

  @override
  State<HomeFact> createState() => _HomeFactState();
}

class _HomeFactState extends State<HomeFact> {
  int _i = DateTime.now().difference(DateTime(DateTime.now().year)).inDays % homeFacts.length;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _next());
  }

  void _next() => setState(() => _i = (_i + 1) % homeFacts.length);

  @override
  Widget build(BuildContext context) {
    const soft = Color(0xFFC5E8D3);
    return HomeCard(
      color: AppColors.isDark ? const Color(0xFF1B4540) : const Color(0xFF17573A),
      padding: const EdgeInsets.fromLTRB(22, 14, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Știai că?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: soft)),
              ),
              Text(
                '${_i + 1} din ${homeFacts.length}',
                style: const TextStyle(fontSize: 13, color: soft, fontFeatures: homeDigits),
              ),
              const SizedBox(width: 6),
              HomeTap(
                label: 'Alt fapt',
                press: 0.94,
                onTap: () {
                  _next();
                  _wait();
                },
                builder: (h) => Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(h ? 0.18 : 0), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // room for the longest of them: the card keeps its height
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 102),
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: const Interval(0.35, 1, curve: Curves.easeOut),
                switchOutCurve: const Interval(0.65, 1, curve: Curves.easeOut),
                layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topLeft, children: [...prev, if (cur != null) cur]),
                child: Text(
                  homeFacts[_i],
                  key: ValueKey(_i),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: Colors.white, height: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<String> homeFacts = [
  'Cuvântul „algoritm” vine de la numele matematicianului persan al-Khwarizmi, care a trăit în secolul al IX-lea.',
  'Primul „bug” documentat a fost o molie reală, găsită în 1947 într-un releu al calculatorului Harvard Mark II.',
  'Algoritmul lui Euclid pentru cmmdc are peste 2.000 de ani și e folosit și azi, de exemplu în criptografie.',
  'Există exact 5 poliedre regulate: tetraedrul, cubul, octaedrul, dodecaedrul și icosaedrul.',
  'Numărul 1 nu este prim: un număr prim are exact doi divizori, pe 1 și pe el însuși.',
  'C++ a fost creat de Bjarne Stroustrup și s-a numit la început „C with Classes”.',
  'Python își ia numele de la grupul de comedie Monty Python, nu de la șarpe.',
  'Suma primelor n numere impare este n²: 1\u00A0+\u00A03\u00A0+\u00A05\u00A0+\u00A07\u00A0=\u00A016.',
  'Într-un grup de doar 23 de persoane, șansa ca două să aibă aceeași zi de naștere depășește 50%.',
  'Căutarea binară găsește un element într-un vector sortat de un milion de elemente în cel mult 20 de pași.',
];
