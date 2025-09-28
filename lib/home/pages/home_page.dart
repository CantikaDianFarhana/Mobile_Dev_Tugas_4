import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../editor/pages/editor_page.dart';
import '../models/image_gallery.dart';
import '../widgets/image_item.dart';
import '../widgets/image_source_button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _picker = ImagePicker();

  List<ImageGallery> _images = [];
  List<ImageGallery> _selectedImages = [];

  Future<void> _addingImageToAppGallery(ImageGallery newImage) async {
    try {
      setState(() {
        _images.insert(0, newImage);
      });
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  Future<bool?> _takeImage(int source) async {
    try {
      final image = await _picker.pickImage(
        source: (source == 0) ? ImageSource.gallery : ImageSource.camera,
      );

      if (image == null) {
        return null;
      }

      final resultImage = ImageGallery(
        id: _images.length + 1,
        path: image.path,
      );

      await _addingImageToAppGallery(resultImage);

      return true;
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  Future<void> _selectImages(int id) async {
    try {
      final imageIndex = _images.indexWhere((image) => image.id == id);
      if (imageIndex == -1) return;

      if (_images[imageIndex].isOnLongPress) return;

      final updated = _images[imageIndex].copyWith(isOnLongPress: true);

      setState(() {
        _images[imageIndex] = updated;
        final alreadyInList = _selectedImages.any((e) => e.id == id);
        if (!alreadyInList) {
          _selectedImages.insert(0, updated);
        }
      });
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  Future<void> _unselectImages() async {
    try {
      setState(() {
        _images = _images
            .map(
              (image) => image.isOnLongPress
                  ? image.copyWith(isOnLongPress: false)
                  : image,
            )
            .toList();
        _selectedImages.clear();
      });
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  Future<void> _clearSelectedImages() async {
    try {
      if (_selectedImages.isEmpty) return;

      setState(() {
        final ids = _selectedImages.map((e) => e.id).toSet();
        _images.removeWhere((img) => ids.contains(img.id));
        _selectedImages.clear();
      });
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: (_selectedImages.isEmpty)
          ? Colors.white
          : Colors.grey.shade800,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.deepPurpleAccent,
        title: Text(
          'Gallery App',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: (_images.isNotEmpty)
                ? GridView.builder(
                    padding: EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                    itemCount: _images.length,
                    itemBuilder: (_, index) => GestureDetector(
                      onLongPress: () async {
                        await _selectImages(_images[index].id);
                      },
                      onTap: () async {
                        if (_selectedImages.isNotEmpty) {
                          await _selectImages(_images[index].id);
                        } else {
                          Navigator.pushNamed(
                            context,
                            EditorPage.routeName,
                            arguments: _images[index],
                          );
                        }
                      },
                      child: ImageItem(
                        image: _images[index],
                      ),
                    ),
                  )
                : Padding(
                    padding: EdgeInsetsGeometry.only(bottom: 64),
                    child: Center(
                      child: Text(
                        'Gallery is Empty.\nPlease Take photo from your gallery or camera.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.blueGrey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
          ),
          Positioned(
            bottom: 48,
            right: 16,
            child: (_selectedImages.isEmpty)
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      ImageSourceButton(
                        iconData: Icons.photo_library,
                        onTap: () async {
                          await _takeImage(0);
                        },
                      ),
                      ImageSourceButton(
                        iconData: Icons.camera,
                        onTap: () async {
                          await _takeImage(1);
                        },
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      ImageSourceButton(
                        iconData: Icons.delete_forever,
                        backgroundColor: Colors.red,
                        onTap: () async {
                          await _clearSelectedImages();
                        },
                      ),
                      ImageSourceButton(
                        iconData: Icons.close_rounded,
                        onTap: () async {
                          await _unselectImages();
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
