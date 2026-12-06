import 'package:flutter/material.dart';

import 'editor.dart';
import 'imza.dart';
import 'state.dart';
import 'templates.dart';

/// Henüz yapılmamış bölümler: ne geleceğini açıkça söyler, sahte düğme yok.
class SoonPage extends StatelessWidget {
  final String title;
  final String phase;
  final List<String> items;
  const SoonPage(
      {super.key, required this.title, required this.phase, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: lavanta, borderRadius: BorderRadius.circular(18)),
            child: Text(
              'Bu bölüm henüz hazır değil. $phase ile eklenecek.',
              style: const TextStyle(
                  color: Color(0xFF4F2A94), fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Planlanan özellikler',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          for (final it in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(it),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const TemplatesPage())),
            icon: const Icon(Icons.grid_view_outlined),
            label: const Text('Şimdilik şablonlardan başla'),
          ),
        ],
      ),
    );
  }
}

class AssistantPage extends StatelessWidget {
  final String prompt;
  const AssistantPage({super.key, required this.prompt});

  Widget _bubble(BuildContext context, String text, bool mine) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? mor : scheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 15, color: mine ? Colors.white : scheme.onSurface)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Sosyal medya uzmanım'),
          backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (prompt.isNotEmpty) _bubble(context, prompt, true),
          _bubble(
            context,
            'Yapay zekâ bağlantısı 3. aşamada eklenecek; şu an isteğinizi kendim hazırlayamıyorum. '
            'Şimdilik hazır bir şablon seçip metnini düzenleyebilirsiniz.',
            false,
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const TemplatesPage())),
            icon: const Icon(Icons.grid_view_outlined),
            label: const Text('Şablonları aç'),
          ),
        ],
      ),
    );
  }
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final count = DateTime(now.year, now.month + 1, 0).day;
    final offset = first.weekday - 1; // Pazartesi = 0
    final days = upcomingDays(count: 6);
    final marked = {
      for (final d in days)
        if (d.date.year == now.year && d.date.month == now.month) d.date.day
    };
    const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return Scaffold(
      appBar: AppBar(
          title: const Text('Paylaşım takvimim',
              style: TextStyle(fontWeight: FontWeight.w800)),
          backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: scheme.surface, borderRadius: BorderRadius.circular(22)),
            child: Column(
              children: [
                Text('${aylar[now.month - 1]} ${now.year}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final n in names)
                      Center(
                          child: Text(n,
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700))),
                    for (var i = 0; i < offset; i++) const SizedBox.shrink(),
                    for (var d = 1; d <= count; d++)
                      Container(
                        margin: const EdgeInsets.all(3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: d == now.day
                              ? mor
                              : (marked.contains(d)
                                  ? scheme.primaryContainer
                                  : Colors.transparent),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('$d',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: d == now.day
                                    ? Colors.white
                                    : (marked.contains(d)
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurface))),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Yaklaşan günler',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          for (final d in days)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: lacivert,
                  foregroundColor: Colors.white,
                  child: Text('${d.date.day}'),
                ),
                title: Text(d.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${dayLabel(d.date)} ${d.date.year}'),
                trailing: FilledButton.tonal(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => DaySuggestionsPage(day: d))),
                  child: const Text('Hazırla'),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Dinî günler ve değişken tarihli etkinlikler, güvenilir resmî kaynak bağlandığında eklenecek.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class ProfilesPage extends StatelessWidget {
  const ProfilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final active = brands[app.brand];
        return Scaffold(
          appBar: AppBar(
              title: const Text('Marka profillerim',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              backgroundColor: Colors.transparent),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (var i = 0; i < brands.length; i++)
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                        color: i == app.brand ? mor : Colors.transparent,
                        width: 2),
                  ),
                  child: ListTile(
                    onTap: () => app.update(() => app.brand = i),
                    leading: CircleAvatar(
                      backgroundColor: brands[i].colors.first,
                      foregroundColor: Colors.white,
                      child: Text(brands[i].name.substring(0, 1)),
                    ),
                    title: Text(brands[i].name,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(brands[i].tone),
                    trailing: i == app.brand
                        ? const Chip(label: Text('Etkin'))
                        : null,
                  ),
                ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(22)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(active.name,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Expanded(child: Text('Kurumsal renkler')),
                        for (final c in active.colors)
                          Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Logo, slogan ve iletişim bilgisi ekleme sonraki adımda gelecek.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Paketler ve krediler'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SubscriptionPage())),
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Sosyal medya hesapları'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SoonPage(
                      title: 'Sosyal medya yönetimi',
                      phase: '5. aşama',
                      items: [
                        'Instagram, Facebook, YouTube, TikTok, X, LinkedIn bağlantısı',
                        'Zamanlanmış paylaşım',
                        'Erişim ve takipçi istatistikleri',
                        'Onayınız olmadan hiçbir içerik yayımlanmaz',
                      ],
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Ayarlar'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsPage())),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DesignsPage extends StatelessWidget {
  const DesignsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
            title: const Text('Tasarımlarım',
                style: TextStyle(fontWeight: FontWeight.w800)),
            backgroundColor: Colors.transparent),
        body: app.designs.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Henüz kayıtlı tasarım yok.\nBir şablon açıp Kaydet düğmesine basın.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.49,
                      ),
                      itemCount: app.designs.length,
                      itemBuilder: (context, i) => DesignCard(
                        design: app.designs[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EditorPage(design: app.designs[i])),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Tasarımlarınız bu telefonda saklanır.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  static const plans = <String, List<String>>{
    'Ücretsiz': [
      'Temel görsel düzenleme',
      'Hazır şablonlar',
      'Temel video düzenleme',
      'Sınırlı yapay zekâ kredisi',
    ],
    'PRO': [
      'Premium şablonlar',
      'Gelişmiş video araçları',
      'Yapay zekâ ile görsel ve müzik üretimi',
      'Profesyonel seslendirme',
      'Çoklu marka profili',
      'Bulut depolama ve paylaşım planlama',
    ],
    'Kurumsal': [
      'Çoklu kullanıcı ve ekip çalışması',
      'İçerik onay sistemi',
      'Kurumsal marka yönetimi',
      'Gelişmiş raporlama',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Paketler ve krediler'),
          backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final e in plans.entries)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e.key} paket',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    for (final f in e.value)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            const Icon(Icons.check, size: 18, color: turkuaz),
                            const SizedBox(width: 8),
                            Expanded(child: Text(f)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Fiyatlar ve satın alma 6. aşamada, gerçek üretim maliyeti hesaplandıktan sonra eklenecek. Şu an her şey ücretsiz.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
            title: const Text('Ayarlar'), backgroundColor: Colors.transparent),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.draw_outlined),
              title: const Text('İmzam'),
              subtitle: Text(app.imzaVar
                  ? app.imzaYazisi.replaceAll('\n', ' · ')
                  : 'Ad soyad, unvan, Instagram (isteğe bağlı)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ImzaPage())),
            ),
            SwitchListTile(
              title: const Text('Koyu tema'),
              value: app.dark,
              onChanged: (v) => app.update(() => app.dark = v),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text('Yazı boyutu'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final s in const [
                    ['Normal', 1.0],
                    ['Büyük', 1.15],
                    ['Çok büyük', 1.3],
                  ])
                    ChoiceChip(
                      label: Text(s[0] as String),
                      selected: app.scale == s[1],
                      onSelected: (_) =>
                          app.update(() => app.scale = s[1] as double),
                    ),
                ],
              ),
            ),
            const ListTile(title: Text('Dil'), trailing: Text('Türkçe')),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'PAYLAŞ hesap açmanızı istemez. Fotoğraflarınız ve tasarımlarınız yalnızca telefonunuzda kalır. '
                'Uygulama ücretsizdir; Google AdMob reklamları gösterir ve reklamlar için cihazın reklam kimliği kullanılabilir. '
                'Müzikler bu uygulama için üretilmiştir, telifsizdir.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
