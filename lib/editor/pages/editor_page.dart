import 'dart:io';
// Mengimpor library matematika untuk perhitungan
import 'dart:math' as math;
// Mengimpor library untuk data biner
import 'dart:typed_data';
// Mengimpor library untuk menggambar di Flutter
import 'dart:ui' as ui;

// Mengimpor package Flutter untuk membangun UI
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../../home/models/image_gallery.dart';
import '../painter.dart';
import '../views/toolbar.dart';

// Membuat kelas EditorPage sebagai widget yang bisa berubah (StatefulWidget)
class EditorPage extends StatefulWidget {
  // Variabel untuk menyimpan data gambar
  final ImageGallery image;

  // Konstruktor dengan parameter gambar
  const EditorPage({super.key, required this.image});
  // Nama rute untuk navigasi
  static const routeName = '/editor';

  // Buat state untuk widget ini
  @override
  State<EditorPage> createState() => _EditorPageState();
}

// Kelas state untuk EditorPage
class _EditorPageState extends State<EditorPage> {
  // Variabel untuk menentukan apakah toolbar ditampilkan (toolbar hider_
  bool _isToolbarShow = true;

  // Variabel untuk menyimpan gambar yang di-decode
  ui.Image? _baseImage;
  // Membuat provider untuk membaca gambar dari file
  late final ImageProvider _provider = FileImage(File(widget.image.path));

  // Variabel untuk transformasi (skala, rotasi, offset)
  double _scale = 1.0, _baseScale = 1.0;
  double _rotation = 0.0, _baseRotation = 0.0;
  Offset _offset = Offset.zero, _baseOffset = Offset.zero;
  static const _minScale = .5, _maxScale = 6.0;
  Size _viewport = Size.zero;

  // Kunci untuk repaint dan save gambar
  final _boundaryKey = GlobalKey(); // menangkap gambar
  final _paintKey = GlobalKey();

  // Variabel untuk anotasi (menggambar)
  AnnotMode _mode = AnnotMode.view;
  final List<Stroke> _strokes = [];
  Stroke? _currentStroke;
  final List<Offset> _markers = [];

  // Variabel untuk pengaturan pena
  Color _penColor = Colors.red;
  double _penWidth = 4.0;

  // Variabel untuk menyimpan posisi double tap
  Offset? _lastDoubleTapLocal;

  // Fungsi yang dijalankan saat widget pertama kali dibuat
  @override
  void initState() {
    super.initState();
    _resolveImage(); // Memuat gambar
  }

  // Fungsi untuk menyembunyikan atau menampilkan toolbar
  void _hideToolbar() {
    setState(() {
      _isToolbarShow = !_isToolbarShow; // Toggle status toolbar
    });
  }
  // Fungsi untuk memuat dan decode gambar
  void _resolveImage() {
    final stream = _provider.resolve(const ImageConfiguration());
    ImageStreamListener? listener;
    listener = ImageStreamListener(
      (info, _) {
        // Jika widget masih ada, simpan gambar
        if (!mounted) return;
        setState(() => _baseImage = info.image);
        stream.removeListener(listener!); // Hapus listener setelah selesai
      },
      onError: (e, s) {
        stream.removeListener(listener!); // Hapus listener jika error
      },
    );
    stream.addListener(listener); // Tambah listener ke stream
  }

  // ===== gestures =====
  // Fungsi saat pengguna mulai menyentuh layar
  void _onScaleStart(ScaleStartDetails d) {
    _baseScale = _scale;
    _baseRotation = _rotation;
    _baseOffset = _offset;
  }

  // Fungsi saat pengguna menggerakkan sentuhan (zoom, rotasi, geser)
  void _onScaleUpdate(ScaleUpdateDetails d) {
    // Hitung skala baru dengan batas minimum dan maksimum
    final newScale = (_baseScale * d.scale).clamp(_minScale, _maxScale);
    setState(() {
      _scale = newScale;
      _rotation = _baseRotation + d.rotation;
      _offset = _baseOffset + d.focalPointDelta;
    });

    // Jika dalam mode menggambar atau menghapus
    if (_mode == AnnotMode.draw || _mode == AnnotMode.erase) {
      final local = _toLocalInPaint(d.focalPoint);
      final canvasP = _localToCanvas(local);
      setState(() {
        // Buat goresan baru jika belum ada
        _currentStroke ??= Stroke(
          points: [], // Daftar titik goresan
          color: _penColor,
          width: _penWidth,
          isEraser: _mode == AnnotMode.erase, // Apakah mode hapus
        );
        _currentStroke!.points.add(canvasP); // Tambah titik ke goresan
      });
    }
  }

  // Fungsi saat pengguna selesai menyentuh layar
  void _onScaleEnd(ScaleEndDetails d) {
    // Jika ada goresan saat ini, simpan ke daftar
    if (_currentStroke != null) {
      setState(() {
        _strokes.add(_currentStroke!); // Tambah goresan ke daftar
        _currentStroke = null; // Reset goresan saat ini
      });
    }
  }

  // Fungsi saat pengguna melakukan double tap (menyimpan posisi)
  void _onDoubleTapDown(TapDownDetails d) {
    _lastDoubleTapLocal = _toLocalInPaint(d.globalPosition);
  }

  // Fungsi saat pengguna melakukan double tap
  void _onDoubleTap() {
    if (_lastDoubleTapLocal == null) return;
    final pLocal = _lastDoubleTapLocal!;
    final pCanvas = _localToCanvas(pLocal);

    // Tentukan skala target (zoom in ke 2x atau kembali ke 1x)
    final target = _scale < 2 ? 2.0 : 1.0;
    final center = Offset(_viewport.width / 2, _viewport.height / 2);

    // Hitung rotasi untuk menyesuaikan posisi
    final r = _rotation;
    final rx = math.cos(r) * pCanvas.dx - math.sin(r) * pCanvas.dy;
    final ry = math.sin(r) * pCanvas.dx + math.cos(r) * pCanvas.dy;
    // Hitung offset baru untuk menjaga titik tap di tengah
    final newOffset = pLocal - center - Offset(rx * target, ry * target);

    setState(() {
      _scale = target; // Perbarui skala
      _offset = newOffset; // Perbarui offset
    });
  }

  // Fungsi untuk mengubah posisi global ke posisi lokal di area menggambar
  Offset _toLocalInPaint(Offset global) {
    final box = _paintKey.currentContext!.findRenderObject() as RenderBox;
    return box.globalToLocal(global);
  }

  // Fungsi untuk membuat matriks transformasi
  vm.Matrix4 _matrix() {
    //Posisi X dan Ysetelah offset
    final tx = _viewport.width / 2 + _offset.dx;
    final ty = _viewport.height / 2 + _offset.dy;

    // Buat matriks untuk translasi, rotasi, dan skala
    return vm.Matrix4.translationValues(tx, ty, 0)
      ..multiply(vm.Matrix4.rotationZ(_rotation))
      ..multiply(vm.Matrix4.diagonal3Values(_scale, _scale, 1.0));
  }

  // Fungsi untuk mengubah posisi lokal ke koordinat kanvas
  Offset _localToCanvas(Offset local) {
    final inv = vm.Matrix4.inverted(_matrix());
    final v = vm.Vector3(local.dx, local.dy, 0);
    inv.transform3(v); // Terapkan transformasi
    return Offset(v.x, v.y);
  }

  // ===== fungsi save png =====
  Future<void> _saveToPng() async {
    try {
      // 1) minta izin (Add-only di iOS, MediaStore di Android)
      final perm = await PhotoManager.requestPermissionExtend();
      // Jika izin ditolak, tampilkan pesan dan buka pengaturan
      if (!perm.hasAccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin galeri ditolak')),
          );
        }
        PhotoManager.openSetting(); // Buka pengaturan perangkat
        return;
      }

      // 2) pastikan frame selesai digambar (hindari blank)
      await Future.delayed(const Duration(milliseconds: 16));

      // 3) Tangkap gambar dari boundary → bytes PNG
      final boundary =
      _boundaryKey.currentContext!.findRenderObject()
      as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List bytes = byteData!.buffer.asUint8List();

      // 4) simpan ke Galeri
      final title = 'annotated_${DateTime.now().millisecondsSinceEpoch}.png';
      await PhotoManager.editor.saveImage(bytes, filename: title);

      // Tampilkan pesan sukses jika widget masih ada
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tersimpan ke Galeri ✅')),
      );
    } catch (e) {
      // Tampilkan pesan error jika gagal
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fail to Save: $e')),
      );
    }
  }
  // Fungsi untuk membangun tampilan widget
  @override
  Widget build(BuildContext context) {
    // Membuat scaffold sebagai struktur utama halaman
    return Scaffold(
      backgroundColor: Colors.deepPurpleAccent,
      // Membuat AppBar di atas
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // Judul halaman
        title: const Text(
          'Photo Editor',
          style: TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.deepPurpleAccent,
        actions: [
          // Tombol untuk menyembunyikan/menampilkan toolbar
          IconButton(
            tooltip: (_isToolbarShow) ? 'Hide Toolbar' : 'Show Toolbar',
            onPressed: _hideToolbar,
            icon: Icon(
              (_isToolbarShow) ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
              color: Colors.white,
            ),
          ),
          // Tombol untuk menyimpan gambar
          IconButton(
            tooltip: 'Save PNG',
            onPressed: _saveToPng,
            icon: const Icon(
              Icons.save_alt_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
      // Body halaman menggunakan Stack untuk lapisan widget
      body: Stack(
        children: [
          // Area utama untuk menggambar
          Positioned.fill(
            child: RepaintBoundary(
              key: _boundaryKey,
              child: LayoutBuilder(
                builder: (_, c) {
                  _viewport = Size(c.maxWidth, c.maxHeight); // Simpan ukuran layar
                  // Deteksi gerakan pengguna (zoom, rotasi, geser, double tap)
                  return GestureDetector(
                    key: _paintKey,
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: _onScaleStart,
                    onScaleUpdate: _onScaleUpdate,
                    onScaleEnd: _onScaleEnd,
                    onDoubleTapDown: _onDoubleTapDown,
                    onDoubleTap: _onDoubleTap,
                    // Widget untuk menggambar gambar dan goresan
                    child: CustomPaint(
                      painter: EditorPainter(
                        image: _baseImage,
                        strokes: _strokes,
                        currentStroke: _currentStroke,
                        markers: _markers,
                        offset: _offset,
                        scale: _scale,
                        rotation: _rotation,
                      ),
                      size: Size.infinite, // Ukuran tak terbatas
                    ),
                  );
                },
              ),
            ),
          ),
          // Toolbar di bagian bawah
          Align(
            alignment: AlignmentGeometry.bottomCenter,
            child: Visibility(
              visible: _isToolbarShow,
              // Widget toolbar
              child: EditorToolbar(
                mode: _mode,
                penColor: _penColor,
                penWidth: _penWidth,
                canUndo: _strokes.isNotEmpty, // Aktifkan undo jika ada goresan
                onModeChange: (m) => setState(() => _mode = m),
                onUndo: () => setState(() {
                  if (_strokes.isNotEmpty) _strokes.removeLast(); // Hapus goresan terakhir
                }),
                onResetView: () => setState(() {
                  _scale = 1.0;
                  _rotation = 0.0;
                  _offset = Offset.zero;
                }),
                onColorSelected: (c) => setState(() => _penColor = c),
                onWidthChanged: (w) => setState(() => _penWidth = w),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
