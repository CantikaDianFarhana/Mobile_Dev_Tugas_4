import 'dart:io';

import 'package:flutter/material.dart';

import '../models/image_gallery.dart';

// Membuat kelas ImageItem sebagai widget yang tidak berubah (StatelessWidget)
class ImageItem extends StatelessWidget {
  final ImageGallery image;

  // Konstruktor dengan parameter data gambar
  const ImageItem({
    super.key,
    required this.image,
  });

  // Fungsi untuk membangun tampilan widget
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size; // Menyesuaikan ukuran layar perangkat
    return SizedBox(
      width: size.width / 4 - 16, // Lebar: 1/4 layar dikurangi padding
      height: size.width / 4 - 16, // Tinggi: 1/4 layar dikurangi padding
      child: (image.isOnLongPress)
          ? Stack(
              children: [
                // Elemen 1: Gambar dengan sudut membulat
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(4),
                    child: Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Elemen 2: Border transparan untuk menandai pilihan
                Positioned.fill(
                  child: Container(
                    width: size.width / 4 - 16,
                    height: size.width / 4 - 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadiusGeometry.circular(4),
                      border: Border.all(
                        color: Colors.deepPurpleAccent,
                        width: 2,
                      ),
                      color: Colors.transparent,
                    ),
                  ),
                ),
                // Elemen 3: Ikon centang untuk menandai gambar dipilih
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepPurpleAccent,
                    ),
                    child: Icon(
                      Icons.check, // Ikon centang
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            )
          // Jika tidak dipilih, hanya tampilkan gambar
          : ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(4),
              child: Image.file(
                File(image.path), // Memuat gambar dari file
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}
