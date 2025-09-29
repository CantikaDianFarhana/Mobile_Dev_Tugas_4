import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../editor/pages/editor_page.dart';
import '../models/image_gallery.dart';
import '../widgets/image_item.dart';
import '../widgets/image_source_button.dart';

// Membuat kelas HomePage sebagai widget yang bisa berubah (StatefulWidget)
class HomePage extends StatefulWidget {
  const HomePage({super.key}); // Konstruktor untuk HomePage

  // Nama rute untuk navigasi
  static const routeName = '/home';

  // Membuat state untuk widget ini
  @override
  State<HomePage> createState() => _HomePageState();
}

// Kelas state untuk HomePage
class _HomePageState extends State<HomePage> {
  final _picker = ImagePicker();

  List<ImageGallery> _images = [];
  List<ImageGallery> _selectedImages = [];

  // Fungsi untuk menambahkan gambar baru ke galeri
  Future<void> _addingImageToAppGallery(ImageGallery newImage) async {
    try {
      setState(() {
        _images.insert(0, newImage); // Menambahkan gambar baru di urutan pertama
      });
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  // Fungsi untuk mengambil gambar dari galeri atau kamera
  Future<bool?> _takeImage(int source) async {
    try {
      // Pilih gambar berdasarkan sumber (0 untuk galeri, 1 untuk kamera)
      final image = await _picker.pickImage(
        source: (source == 0) ? ImageSource.gallery : ImageSource.camera,
      );

      // Jika tidak ada gambar yang dipilih, mengembalikan null
      if (image == null) {
        return null;
      }

      // Buat objek ImageGallery untuk gambar baru
      final resultImage = ImageGallery(
        id: _images.length + 1,
        path: image.path,
      );

      // Tambahkan gambar ke galeri
      await _addingImageToAppGallery(resultImage);

      return true; // Jika berhasil
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  // Fungsi untuk memilih gambar (saat tekan lama)
  Future<void> _selectImages(int id) async {
    try {
      final imageIndex = _images.indexWhere((image) => image.id == id);
      if (imageIndex == -1) return;

      if (_images[imageIndex].isOnLongPress) return;

      // Buat salinan gambar dengan status tekan lama diubah
      final updated = _images[imageIndex].copyWith(isOnLongPress: true);

      setState(() {
        _images[imageIndex] = updated; // Perbarui gambar di daftar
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

  // Fungsi untuk membatalkan pilihan semua gambar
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
        // Kosongkan daftar gambar yang dipilih
        _selectedImages.clear();
      });
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
      throw Exception(e.toString());
    }
  }

  // Fungsi untuk menghapus gambar yang dipilih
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

  // Fungsi untuk membangun tampilan halaman
  @override
  Widget build(BuildContext context) {
    // Membuat scaffold sebagai struktur utama halaman
    return Scaffold(
      backgroundColor: (_selectedImages.isEmpty) // Warna latar belakang: putih jika tidak ada pilihan, abu-abu jika ada
          ? Colors.white
          : Colors.grey.shade800,
      // Membuat AppBar di atas
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.deepPurpleAccent,
        // Judul halaman
        title: Text(
          'Gallery App',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      // Body halaman menggunakan Stack untuk lapisan widget
      body: Stack(
        children: [
          // Area utama untuk menampilkan gambar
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
                          // Jika ada gambar yang dipilih, tambah ke pilihan
                          await _selectImages(_images[index].id);
                        } else {
                          // Jika tidak ada pilihan, buka halaman editor
                          Navigator.pushNamed(
                            context,
                            EditorPage.routeName,
                            arguments: _images[index],
                          );
                        }
                      },
                      // Widget untuk menampilkan gambar
                      child: ImageItem(
                        image: _images[index],
                      ),
                    ),
                  )
                // Jika galeri kosong, tampilkan pesan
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
          // Tombol di kanan bawah
          Positioned(
            bottom: 48,
            right: 16,
            child: (_selectedImages.isEmpty)
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      // Tombol untuk memilih dari galeri
                      ImageSourceButton(
                        iconData: Icons.photo_library,
                        onTap: () async {
                          await _takeImage(0);
                        },
                      ),
                      // Tombol untuk mengambil foto
                      ImageSourceButton(
                        iconData: Icons.camera,
                        onTap: () async {
                          await _takeImage(1);
                        },
                      ),
                    ],
                  )
                // Jika ada gambar yang dipilih, tampilkan tombol hapus dan batal
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      // Tombol untuk menghapus gambar yang dipilih
                      ImageSourceButton(
                        iconData: Icons.delete_forever,
                        backgroundColor: Colors.red,
                        onTap: () async {
                          await _clearSelectedImages();
                        },
                      ),
                      // Tombol untuk membatalkan pilihan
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
