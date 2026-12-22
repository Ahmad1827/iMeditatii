import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_link.dart';
import 'home_kit.dart';

/// The top of the home page: the greeting straight on the sky, and how far the
/// visitor has come, on a small card. The rest is left to the landscape.
class HomeHero extends StatelessWidget {
  final String? name; // null: not logged in, '': logged in, without a name
  final int solved;
  final bool loading;
  final String dailyPath;
  final bool narrow;

  const HomeHero({
    super.key,
    required this.name,
    required this.solved,
    required this.loading,
    required this.dailyPath,
    required this.narrow,
  });

  @override
  Widget build(BuildContext context) {
    final greeting = name == null
        ? 'Bun venit pe iMeditații'
        : (name!.isEmpty ? 'Bine ai revenit' : 'Bine ai revenit, $name');

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          greeting,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: narrow ? 34 : 54,
            fontWeight: FontWeight.w700,
            letterSpacing: narrow ? -0.9 : -1.8,
            height: 1.08,
            color: HomeInk.skyText,
          ),
        ),
        SizedBox(height: narrow ? 12 : 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            'Probleme cu evaluare automată și lecții de informatică și matematică, pentru clasele IX–XII.',
            style: TextStyle(fontSize: narrow ? 16 : 18, color: HomeInk.skyMuted, height: 1.5),
          ),
        ),
        SizedBox(height: narrow ? 22 : 28),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            AppLink(
              to: dailyPath,
              child: HomeButton(text: 'Problema zilei', icon: Icons.play_arrow_rounded, onTap: () => context.go(dailyPath)),
            ),
            AppLink(
              to: '/resurse',
              child: HomeButton(text: 'Toate lecțiile', primary: false, onTap: () => context.go('/resurse')),
            ),
          ],
        ),
      ],
    );

    final progress = _Progress(solved: solved, loading: loading);

    return narrow
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [words, const SizedBox(height: 28), progress])
        : Row(
            children: [
              Expanded(child: words),
              const SizedBox(width: 40),
              SizedBox(width: 340, child: progress),
            ],
          );
  }
}

/// A level is five problems, so the bar has five parts: one per problem.
class _Progress extends StatelessWidget {
  final int solved;
  final bool loading;

  const _Progress({required this.solved, required this.loading});

  @override
  Widget build(BuildContext context) {
    final level = solved ~/ 5 + 1;
    final done = solved % 5;
    final left = 5 - done;
    final rank = solved > 10 ? 'Avansat' : (solved > 3 ? 'Intermediar' : 'Începător');

    return HomeCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Nivelul $level', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: HomeInk.text)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: HomeInk.green.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(rank, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: HomeInk.green)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                loading ? '–' : '$solved',
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -2,
                  height: 1,
                  color: HomeInk.text,
                  fontFeatures: homeDigits,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  solved == 1 ? 'problemă rezolvată' : 'probleme rezolvate',
                  style: TextStyle(fontSize: 15, color: HomeInk.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: i < done ? HomeInk.green : HomeInk.inset,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${left == 1 ? 'Încă o problemă' : 'Încă $left probleme'} până la nivelul ${level + 1}',
            style: TextStyle(fontSize: 14, color: HomeInk.muted),
          ),
        ],
      ),
    );
  }
}
