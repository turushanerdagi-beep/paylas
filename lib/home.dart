import 'package:flutter/material.dart';

import 'imza.dart';
import 'manage.dart';
import 'state.dart';
import 'templates.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, WidgetBuilder b) =>
      Navigator.push(context, MaterialPageRoute(builder: b));

  @override
  Widget build(BuildContext context) {
    final next = upcomingDays(count: 1).first;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 20),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: mor, borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                const Text('PAYLAŞ',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Text('Bugün ne paylaşalım?',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Şablonu seç, fotoğrafını koy, paylaş.'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Material(
              color: lacivert,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _open(context, (_) => DaySuggestionsPage(day: next)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.event_available, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${dayLabel(next.date)} · ${next.name}\nPaylaşımınızı şimdiden hazırlayın.',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
            child: ListenableBuilder(
              listenable: app,
              builder: (context, _) => Material(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _open(context, (_) => const ImzaPage()),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(Icons.draw_outlined, color: mor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            app.imzaVar
                                ? 'İmzam: ${app.imzaYazisi.replaceAll('\n', ' · ')}'
                                : 'İmzanı ekle (isteğe bağlı)\nAd soyad, unvan, Instagram — paylaşımda tek dokunuşla gelsin.',
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          for (final c in templateCategories) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(c,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  TextButton(
                    onPressed: () =>
                        _open(context, (_) => TemplatesPage(initial: c)),
                    child: const Text('Tümü'),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 300,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final t in allTemplates.where((t) => t.category == c))
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: SizedBox(
                        width: 140,
                        child: DesignCard(
                            design: t, onTap: () => openTemplate(context, t)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
