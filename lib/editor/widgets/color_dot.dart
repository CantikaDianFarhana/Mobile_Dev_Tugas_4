import 'package:flutter/material.dart';

// Membuat kelas ColorDot sebagai widget yang tidak berubah (StatelessWidget)
class ColorDot extends StatelessWidget {
  // Konstruktor dengan parameter yang dibutuhkan
  const ColorDot({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  // Variabel untuk menyimpan warna titik
  final Color color;
  // Variabel untuk menyimpan status apakah titik dipilih
  final bool selected;
  // Variabel untuk menyimpan fungsi saat titik disentuh
  final VoidCallback onTap;

  // Fungsi untuk membangun tampilan widget
  @override
  // Menentukan warna border berdasarkan kecerahan warna titik
  Widget build(BuildContext context) {
    final border = color.computeLuminance() < 0.2
        ? Colors.white
        : Colors.black54;
    // Membuat widget untuk mendeteksi sentuhan
    return GestureDetector(
      onTap: onTap,
      // Membuat container untuk menampilkan titik warna
      child: Container(
        width: 28,
        height: 28,
        // Mengatur dekorasi titik
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          // Mengatur border titik
          border: Border.all(
            // Warna border berdasarkan status selected
            color: selected ? Colors.deepPurpleAccent : border,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }
}
