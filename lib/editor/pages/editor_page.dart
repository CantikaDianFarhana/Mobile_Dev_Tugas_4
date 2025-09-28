import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../../home/models/image_gallery.dart';
import '../painter.dart';
import '../views/toolbar.dart';

class EditorPage extends StatefulWidget {
  final ImageGallery image;

  const EditorPage({super.key, required this.image});

  static const routeName = '/editor';

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  // toolbar hider
  bool _isToolbarShow = true;

  // decoding image
  ui.Image? _baseImage;
  late final ImageProvider _provider = FileImage(File(widget.image.path));

  // transform
  double _scale = 1.0, _baseScale = 1.0;
  double _rotation = 0.0, _baseRotation = 0.0;
  Offset _offset = Offset.zero, _baseOffset = Offset.zero;
  static const _minScale = .5, _maxScale = 6.0;
  Size _viewport = Size.zero;

  // repaint/save
  final _boundaryKey = GlobalKey();
  final _paintKey = GlobalKey();

  // annotate
  AnnotMode _mode = AnnotMode.view;
  final List<Stroke> _strokes = [];
  Stroke? _currentStroke;
  final List<Offset> _markers = [];

  Color _penColor = Colors.red;
  double _penWidth = 4.0;

  Offset? _lastDoubleTapLocal;

  @override
  void initState() {
    super.initState();
    _resolveImage();
  }

  void _hideToolbar() {
    setState(() {
      _isToolbarShow = !_isToolbarShow;
    });
  }

  void _resolveImage() {
    final stream = _provider.resolve(const ImageConfiguration());
    ImageStreamListener? listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        setState(() => _baseImage = info.image);
        stream.removeListener(listener!);
      },
      onError: (e, s) {
        stream.removeListener(listener!);
      },
    );
    stream.addListener(listener);
  }

  // ===== gestures =====
  void _onScaleStart(ScaleStartDetails d) {
    _baseScale = _scale;
    _baseRotation = _rotation;
    _baseOffset = _offset;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final newScale = (_baseScale * d.scale).clamp(_minScale, _maxScale);
    setState(() {
      _scale = newScale;
      _rotation = _baseRotation + d.rotation;
      _offset = _baseOffset + d.focalPointDelta;
    });

    if (_mode == AnnotMode.draw || _mode == AnnotMode.erase) {
      final local = _toLocalInPaint(d.focalPoint);
      final canvasP = _localToCanvas(local);
      setState(() {
        _currentStroke ??= Stroke(
          points: [],
          color: _penColor,
          width: _penWidth,
          isEraser: _mode == AnnotMode.erase,
        );
        _currentStroke!.points.add(canvasP);
      });
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    if (_currentStroke != null) {
      setState(() {
        _strokes.add(_currentStroke!);
        _currentStroke = null;
      });
    }
  }

  void _onDoubleTapDown(TapDownDetails d) {
    _lastDoubleTapLocal = _toLocalInPaint(d.globalPosition);
  }

  void _onDoubleTap() {
    if (_lastDoubleTapLocal == null) return;
    final pLocal = _lastDoubleTapLocal!;
    final pCanvas = _localToCanvas(pLocal);

    final target = _scale < 2 ? 2.0 : 1.0;
    final center = Offset(_viewport.width / 2, _viewport.height / 2);

    final r = _rotation;
    final rx = math.cos(r) * pCanvas.dx - math.sin(r) * pCanvas.dy;
    final ry = math.sin(r) * pCanvas.dx + math.cos(r) * pCanvas.dy;
    final newOffset = pLocal - center - Offset(rx * target, ry * target);

    setState(() {
      _scale = target;
      _offset = newOffset;
    });
  }

  Offset _toLocalInPaint(Offset global) {
    final box = _paintKey.currentContext!.findRenderObject() as RenderBox;
    return box.globalToLocal(global);
  }

  vm.Matrix4 _matrix() {
    final tx = _viewport.width / 2 + _offset.dx;
    final ty = _viewport.height / 2 + _offset.dy;

    return vm.Matrix4.translationValues(tx, ty, 0)
      ..multiply(vm.Matrix4.rotationZ(_rotation))
      ..multiply(vm.Matrix4.diagonal3Values(_scale, _scale, 1.0));
  }

  Offset _localToCanvas(Offset local) {
    final inv = vm.Matrix4.inverted(_matrix());
    final v = vm.Vector3(local.dx, local.dy, 0);
    inv.transform3(v);
    return Offset(v.x, v.y);
  }

  // ===== save png =====
  Future<void> _saveToPng() async {
    try {
      // 1) minta izin (Add-only di iOS, MediaStore di Android)
      final perm = await PhotoManager.requestPermissionExtend();
      if (!perm.hasAccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin galeri ditolak')),
          );
        }
        PhotoManager.openSetting();
        return;
      }

      // 2) pastikan frame selesai digambar (hindari blank)
      await Future.delayed(const Duration(milliseconds: 16));

      // 3) capture boundary → bytes PNG
      final boundary =
      _boundaryKey.currentContext!.findRenderObject()
      as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List bytes = byteData!.buffer.asUint8List();

      // 4) simpan ke Galeri
      final title = 'annotated_${DateTime.now().millisecondsSinceEpoch}.png';
      await PhotoManager.editor.saveImage(bytes, filename: title);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tersimpan ke Galeri ✅')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fail to Save: $e')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurpleAccent,
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
          IconButton(
            tooltip: (_isToolbarShow) ? 'Hide Toolbar' : 'Show Toolbar',
            onPressed: _hideToolbar,
            icon: Icon(
              (_isToolbarShow) ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
              color: Colors.white,
            ),
          ),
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
      body: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              key: _boundaryKey,
              child: LayoutBuilder(
                builder: (_, c) {
                  _viewport = Size(c.maxWidth, c.maxHeight);
                  return GestureDetector(
                    key: _paintKey,
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: _onScaleStart,
                    onScaleUpdate: _onScaleUpdate,
                    onScaleEnd: _onScaleEnd,
                    onDoubleTapDown: _onDoubleTapDown,
                    onDoubleTap: _onDoubleTap,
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
                      size: Size.infinite,
                    ),
                  );
                },
              ),
            ),
          ),
          Align(
            alignment: AlignmentGeometry.bottomCenter,
            child: Visibility(
              visible: _isToolbarShow,
              child: EditorToolbar(
                mode: _mode,
                penColor: _penColor,
                penWidth: _penWidth,
                canUndo: _strokes.isNotEmpty,
                onModeChange: (m) => setState(() => _mode = m),
                onUndo: () => setState(() {
                  if (_strokes.isNotEmpty) _strokes.removeLast();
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
