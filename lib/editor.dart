import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'imza.dart';
import 'state.dart';
import 'view.dart';

/// Şablon düzenleyici: fotoğraf seç, görünüm seç, yazıyı değiştir, paylaş.
class EditorPage extends StatefulWidget {
  final Design design;
  const EditorPage({super.key, required this.design});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  static const textColors = <Color>[
    Colors.white, krem, Color(0xFFFFE08A), mercan, lacivert, mor, turkuaz, bordo, Colors.black,
  ];
  static const tabs = ['Fotoğraf', 'Görünüm', 'Müzik', 'Renk', 'Yazı', 'Boyut'];

  final _key = GlobalKey();
  int? sel;
  int tab = 0;
  bool busy = false;
  final _player = AudioPlayer();
  bool playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _preview() async {
    try {
      if (playing || d.music == null) {
        await _player.stop();
        setState(() => playing = false);
        return;
      }
      await _player.play(AssetSource('music/${d.music}.m4a'));
      setState(() => playing = true);
    } catch (e) {
      _say('Müzik çalınamadı: $e');
    }
  }

  Future<void> _setMusic(String? key) async {
    await _player.stop();
    setState(() {
      d.music = key;
      playing = false;
    });
    if (key != null) await _preview();
  }

  Design get d => widget.design;

  void _say(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m)));

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await ImagePicker()
          .pickImage(source: source, maxWidth: 2160, imageQuality: 92);
      if (x != null) setState(() => d.photo = x.path);
    } catch (e) {
      _say('Fotoğraf alınamadı: $e');
    }
  }

  Future<void> _editText(TextLayer l) async {
    final c = TextEditingController(text: l.text);
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yazıyı değiştir'),
        content: TextField(controller: c, autofocus: true, maxLines: 3),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('Tamam')),
        ],
      ),
    );
    if (r != null && r.trim().isNotEmpty) setState(() => l.text = r);
  }

  /// Kayıtlı imzayı (ad, unvan, Instagram) alt yazı olarak ekler.
  Future<void> _imzaEkle() async {
    if (!app.imzaVar) {
      final ok = await Navigator.push<bool>(
          context, MaterialPageRoute(builder: (_) => const ImzaPage()));
      if (ok != true || !app.imzaVar || !mounted) return;
    }
    final yazi = app.imzaYazisi;
    setState(() {
      final eski = d.layers.indexWhere((l) => l.imza);
      final renk = d.layers.isEmpty ? Colors.white : d.layers.first.color;
      final katman = TextLayer(yazi, size: 13, color: renk)..imza = true;
      if (eski >= 0) {
        d.layers[eski] = katman;
        sel = eski;
      } else {
        d.layers.add(katman);
        sel = d.layers.length - 1;
      }
      tab = 4;
    });
  }

  void _save() {
    app.update(() {
      if (!app.designs.contains(d)) app.designs.insert(0, d);
    });
    _say('Tasarım kaydedildi');
  }

  Future<void> _share() async {
    if (busy) return;
    setState(() {
      busy = true;
      sel = null;
    });
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image =
          await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/paylas_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(data!.buffer.asUint8List());
      var out = file.path;
      if (d.music != null) {
        await _player.stop();
        playing = false;
        out = await _makeVideo(dir.path, file.path);
      }
      await SharePlus.instance.share(ShareParams(files: [XFile(out)]));
    } catch (e) {
      _say('Paylaşılamadı: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Görseli ve seçilen müziği tek bir MP4 videoda birleştirir.
  Future<String> _makeVideo(String dir, String png) async {
    final audio = File('$dir/${d.music}.m4a');
    if (!await audio.exists()) {
      final bytes = await rootBundle.load('assets/music/${d.music}.m4a');
      await audio.writeAsBytes(bytes.buffer.asUint8List());
    }
    final out = '$dir/paylas_${DateTime.now().millisecondsSinceEpoch}.mp4';
    final fade = (d.seconds - 1.5).toStringAsFixed(1);
    List<String> args(List<String> codec) => [
          '-y', '-loop', '1', '-framerate', '30', '-i', png, '-i', audio.path,
          '-t', '${d.seconds}',
          '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2,format=yuv420p',
          ...codec,
          '-c:a', 'aac', '-b:a', '128k',
          '-af', 'afade=t=out:st=$fade:d=1.5',
          '-movflags', '+faststart', out,
        ];
    var session = await FFmpegKit.executeWithArguments(
        args(['-c:v', 'h264_mediacodec', '-b:v', '4M']));
    if (!ReturnCode.isSuccess(await session.getReturnCode())) {
      session = await FFmpegKit.executeWithArguments(
          args(['-c:v', 'mpeg4', '-q:v', '4']));
      if (!ReturnCode.isSuccess(await session.getReturnCode())) {
        throw 'video oluşturulamadı';
      }
    }
    return out;
  }

  Widget _musicTab() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row([
            ChoiceChip(
              label: const Text('Müzik yok'),
              selected: d.music == null,
              onSelected: (_) => _setMusic(null),
            ),
            for (final t in tracks.entries)
              ChoiceChip(
                label: Text(t.key),
                selected: d.music == t.value,
                onSelected: (_) => _setMusic(t.value),
              ),
          ]),
          const SizedBox(height: 6),
          _row([
            FilledButton.tonalIcon(
              onPressed: d.music == null ? null : _preview,
              icon: Icon(playing ? Icons.stop : Icons.play_arrow),
              label: Text(playing ? 'Durdur' : 'Dinle'),
            ),
            for (final sec in const [15, 30])
              ChoiceChip(
                label: Text('$sec saniye'),
                selected: d.seconds == sec,
                onSelected: (_) => setState(() => d.seconds = sec),
              ),
          ]),
          const SizedBox(height: 6),
          const Text(
              'Müzik seçilirse paylaşım video olarak hazırlanır. Parçalar bu uygulama için üretildi, telifsizdir.',
              style: TextStyle(fontSize: 12)),
        ],
      );

  Widget _row(List<Widget> children) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final c in children)
            Padding(padding: const EdgeInsets.only(right: 8), child: c),
        ]),
      );

  Widget _dot(Widget fill, bool on, VoidCallback onTap) => InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border:
                Border.all(color: on ? mor : Colors.transparent, width: 3),
          ),
          child: ClipOval(child: fill),
        ),
      );

  Widget _photoTab() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row([
            FilledButton.icon(
              onPressed: () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Galeriden seç'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _pick(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Fotoğraf çek'),
            ),
            if (d.photo != null || d.asset != null)
              TextButton(
                onPressed: () => setState(() {
                  d.photo = null;
                  d.asset = null;
                }),
                child: const Text('Kaldır'),
              ),
          ]),
          const SizedBox(height: 8),
          _row([
            for (final b in backgrounds.entries)
              InkWell(
                onTap: () => setState(() {
                  d.photo = null;
                  d.asset = b.value;
                }),
                child: Container(
                  width: 54,
                  height: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: d.asset == b.value && d.photo == null
                            ? mor
                            : Colors.transparent,
                        width: 3),
                    image: DecorationImage(
                      image: ResizeImage(
                          AssetImage('assets/arka/${b.value}.jpg'),
                          width: 162),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
          ]),
          Row(
            children: [
              const Text('Karartma'),
              Expanded(
                child: Slider(
                  value: d.dim,
                  min: 0,
                  max: 0.9,
                  onChanged: (v) => setState(() => d.dim = v),
                ),
              ),
            ],
          ),
        ],
      );

  Widget _lookTab() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Hazır görünüm seçin', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          _row([
            for (final l in looks)
              ActionChip(
                label: Text(l.name),
                onPressed: () => setState(() => d.applyLook(l)),
              ),
          ]),
          const SizedBox(height: 6),
          _row([
            for (final a in const [
              [TextAlign.left, Icons.format_align_left, 'Sola yasla'],
              [TextAlign.center, Icons.format_align_center, 'Ortala'],
              [TextAlign.right, Icons.format_align_right, 'Sağa yasla'],
            ])
              IconButton.filledTonal(
                tooltip: a[2] as String,
                isSelected: d.align == a[0],
                onPressed: () => setState(() => d.align = a[0] as TextAlign),
                icon: Icon(a[1] as IconData),
              ),
            FilterChip(
              label: const Text('Şerit'),
              selected: d.band,
              onSelected: (v) => setState(() => d.band = v),
            ),
            FilterChip(
              label: const Text('BÜYÜK HARF'),
              selected: d.upper,
              onSelected: (v) => setState(() => d.upper = v),
            ),
            FilterChip(
              label: const Text('Çerçeve'),
              selected: d.frame,
              onSelected: (v) => setState(() => d.frame = v),
            ),
            FilterChip(
              label: const Text('Çizgi'),
              selected: d.rule,
              onSelected: (v) => setState(() => d.rule = v),
            ),
          ]),
        ],
      );

  Widget _colorTab() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Zemin rengi ve deseni (fotoğraf yokken görünür)',
              style: TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          _row([
            for (final g in gradients)
              _dot(
                DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [g[0], g[1]])),
                ),
                d.bgA == g[0] && d.bgB == g[1],
                () => setState(() {
                  d.bgA = g[0];
                  d.bgB = g[1];
                }),
              ),
          ]),
          const SizedBox(height: 6),
          _row([
            for (final e in arts.entries)
              ChoiceChip(
                label: Text(e.key),
                selected: d.art == e.value,
                onSelected: (_) => setState(() => d.art = e.value),
              ),
          ]),
        ],
      );

  Widget _textTab() {
    final i = sel;
    final l = (i != null && i < d.layers.length) ? d.layers[i] : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (l == null)
          _row([
            const Text('Değiştirmek için bir yazıya dokunun.'),
            FilledButton.icon(
              onPressed: _imzaEkle,
              icon: const Icon(Icons.draw_outlined),
              label: const Text('İmzamı ekle'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => setState(() {
                d.layers.add(TextLayer('Yeni yazı',
                    size: 15,
                    color: d.layers.isEmpty
                        ? Colors.white
                        : d.layers.first.color));
                sel = d.layers.length - 1;
              }),
              icon: const Icon(Icons.add),
              label: const Text('Yazı ekle'),
            ),
          ])
        else ...[
          _row([
            FilledButton.icon(
              onPressed: () => _editText(l),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Yazıyı değiştir'),
            ),
            IconButton.filledTonal(
              tooltip: 'Yazıyı küçült',
              onPressed: () => setState(
                  () => l.size = (l.size - 2).clamp(10, 80).toDouble()),
              icon: const Icon(Icons.remove),
            ),
            Text('${l.size.round()}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            IconButton.filledTonal(
              tooltip: 'Yazıyı büyüt',
              onPressed: () => setState(
                  () => l.size = (l.size + 2).clamp(10, 80).toDouble()),
              icon: const Icon(Icons.add),
            ),
            IconButton(
              tooltip: 'Yazıyı sil',
              onPressed: () => setState(() {
                d.layers.remove(l);
                sel = null;
              }),
              icon: const Icon(Icons.delete_outline),
            ),
          ]),
          _row([
            for (final c in textColors)
              _dot(
                DecoratedBox(
                  decoration: BoxDecoration(
                      color: c, border: Border.all(color: Colors.black26)),
                ),
                l.color == c,
                () => setState(() => l.color = c),
              ),
          ]),
        ],
        const SizedBox(height: 4),
        _row([
          for (final f in titleFonts)
            ChoiceChip(
              label: Text(f, style: GoogleFonts.getFont(f)),
              selected: d.titleFont == f,
              onSelected: (_) => setState(() => d.titleFont = f),
            ),
        ]),
      ],
    );
  }

  Widget _sizeTab() => _row([
        for (final f in formats.entries)
          ChoiceChip(
            label: Text(f.key),
            selected: d.ratio == f.value,
            onSelected: (_) => setState(() => d.ratio = f.value),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final panel = [_photoTab, _lookTab, _musicTab, _colorTab, _textTab, _sizeTab][tab]();
    return Scaffold(
      backgroundColor: lacivert,
      appBar: AppBar(
        backgroundColor: lacivert,
        foregroundColor: Colors.white,
        title: Text(d.name),
        actions: [
          IconButton(
            tooltip: 'İmzamı ekle',
            onPressed: _imzaEkle,
            icon: const Icon(Icons.draw_outlined),
          ),
          IconButton(
            tooltip: 'Kaydet',
            onPressed: _save,
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: busy ? null : _share,
              icon: const Icon(Icons.ios_share),
              label: Text(busy ? 'Hazırlanıyor' : 'Paylaş'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: AspectRatio(
                  aspectRatio: d.ratio,
                  child: RepaintBoundary(
                    key: _key,
                    child: ClipRect(
                      child: DesignView(
                        design: d,
                        selected: sel,
                        onTapLayer: (i) => setState(() {
                          sel = i;
                          tab = 4;
                        }),
                        onTapEmpty: () => setState(() => sel = null),
                        onDragY: (dy) => setState(() => d.posY =
                            (d.posY + dy).clamp(-1.0, 1.0).toDouble()),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row([
                    for (var i = 0; i < tabs.length; i++)
                      ChoiceChip(
                        label: Text(tabs[i]),
                        selected: tab == i,
                        onSelected: (_) => setState(() => tab = i),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  SizedBox(height: 170, child: SingleChildScrollView(child: panel)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
