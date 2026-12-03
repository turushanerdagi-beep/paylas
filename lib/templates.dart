import 'package:flutter/material.dart';

import 'editor.dart';
import 'state.dart';
import 'view.dart';

void openTemplate(BuildContext context, Design template) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => EditorPage(design: template.copy())),
  );
}

/// Küçük, dokunulamaz tasarım önizlemesi.
class DesignThumb extends StatelessWidget {
  final Design design;
  const DesignThumb({super.key, required this.design});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: IgnorePointer(child: DesignView(design: design)),
      ),
    );
  }
}

class DesignCard extends StatelessWidget {
  final Design design;
  final VoidCallback onTap;
  const DesignCard({super.key, required this.design, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DesignThumb(design: design),
          const SizedBox(height: 6),
          Text(design.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(design.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class TemplatesPage extends StatefulWidget {
  final String initial;
  const TemplatesPage({super.key, this.initial = 'Tümü'});

  @override
  State<TemplatesPage> createState() => _TemplatesPageState();
}

class _TemplatesPageState extends State<TemplatesPage> {
  late String cat = widget.initial;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase();
    final list = allTemplates
        .where((t) =>
            (cat == 'Tümü' || t.category == cat) &&
            (q.isEmpty || t.name.toLowerCase().contains(q)))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Şablonlar',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Günaydın, bayram, kampanya...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final c in ['Tümü', ...templateCategories])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: cat == c,
                      onSelected: (_) => setState(() => cat = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('Bu aramaya uygun şablon yok.'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.49,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, i) => DesignCard(
                      design: list[i],
                      onTap: () => openTemplate(context, list[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Hazırla": seçilen özel gün için birkaç hazır öneri.
class DaySuggestionsPage extends StatelessWidget {
  final SpecialDay day;
  const DaySuggestionsPage({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final list = daySuggestions(day);
    return Scaffold(
      appBar: AppBar(
        title: Text(day.name,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.49,
        ),
        itemCount: list.length,
        itemBuilder: (context, i) => DesignCard(
          design: list[i],
          onTap: () => openTemplate(context, list[i]),
        ),
      ),
    );
  }
}
