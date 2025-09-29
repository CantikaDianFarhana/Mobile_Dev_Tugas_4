import 'package:flutter/material.dart';

// Membuat kelas ImageSourceButton
class ImageSourceButton extends StatelessWidget {
  final IconData iconData;
  final VoidCallback onTap;
  final Color backgroundColor;

  // Konstruktor dengan parameter yang dibutuhkan
  const ImageSourceButton({
    super.key,
    required this.iconData,
    required this.onTap,
    this.backgroundColor = Colors.deepPurpleAccent,
  });

  // Fungsi untuk membangun tampilan tombol
  @override
  Widget build(BuildContext context) {
    // Membuat tombol dengan gaya elevated
    return ElevatedButton(
      onPressed: onTap,
      // Mengatur gaya tombol
      style: ElevatedButton.styleFrom(
        shape: CircleBorder(),
        minimumSize: Size(52, 52),
        backgroundColor: backgroundColor,
      ),
      // Ikon di dalam tombol
      child: Icon(
        iconData,
        color: Colors.white,
        size: 24,
      ),
    );
  }
}
