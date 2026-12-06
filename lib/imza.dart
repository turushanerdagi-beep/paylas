import 'package:flutter/material.dart';

import 'state.dart';

/// İmzam: ad soyad, unvan/grup ve Instagram bilgisi.
/// Hepsi isteğe bağlıdır; bir kez yazılır, paylaşımda tek dokunuşla eklenir.
class ImzaPage extends StatefulWidget {
  const ImzaPage({super.key});

  @override
  State<ImzaPage> createState() => _ImzaPageState();
}

class _ImzaPageState extends State<ImzaPage> {
  late final _ad = TextEditingController(text: app.imzaAd);
  late final _unvan = TextEditingController(text: app.imzaUnvan);
  late final _ig = TextEditingController(text: app.imzaInstagram);

  @override
  void dispose() {
    _ad.dispose();
    _unvan.dispose();
    _ig.dispose();
    super.dispose();
  }

  void _kaydet() {
    app.update(() {
      app.imzaAd = _ad.text.trim();
      app.imzaUnvan = _unvan.text.trim();
      app.imzaInstagram = _ig.text.trim().replaceFirst(RegExp(r'^@+'), '');
    });
    Navigator.pop(context, true);
  }

  Widget _alan(TextEditingController c, String etiket, String ornek,
          IconData ikon) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: etiket,
            hintText: ornek,
            prefixIcon: Icon(ikon),
            border: const OutlineInputBorder(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    var ig = _ig.text.trim().replaceFirst(RegExp(r'^@+'), '');
    final onizleme = [
      _ad.text.trim(),
      _unvan.text.trim(),
      if (ig.isNotEmpty) '@$ig',
    ].where((e) => e.isNotEmpty).join('\n');
    return Scaffold(
      appBar: AppBar(title: const Text('İmzam')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Bir kez yazın, her paylaşımda "İmzamı ekle" düğmesiyle '
            'hazır gelsin. Hiçbiri zorunlu değil.',
          ),
          const SizedBox(height: 18),
          _alan(_ad, 'Ad soyad', 'Örn. Vedat Erdağı', Icons.person_outline),
          _alan(_unvan, 'Unvan, grup veya kurum',
              'Örn. Cumhur İttifakı Meclis Üyeleri', Icons.groups_outlined),
          _alan(_ig, 'Instagram hesabı', 'Örn. kullaniciadi',
              Icons.alternate_email),
          if (onizleme.isNotEmpty) ...[
            const Text('Paylaşımda böyle görünecek:',
                style: TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: lacivert,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(onizleme,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 18),
          ],
          FilledButton.icon(
            onPressed: _kaydet,
            icon: const Icon(Icons.check),
            label: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}
