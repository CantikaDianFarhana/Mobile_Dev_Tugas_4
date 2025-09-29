import 'package:flutter/material.dart';

// Membuat kelas EditorModeButton sebagai widget yang tidak berubah (StatelessWidget)
class EditorModeButton extends StatelessWidget {
  // Konstruktor dengan parameter yang dibutuhkan
  const EditorModeButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  // Variabel yang disimpan
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  // Fungsi untuk membangun tampilan widget
  @override
  Widget build(BuildContext context) {
    // Menentukan warna berdasarkan status tombol (dipilih/tidak)
    final c = selected ? Colors.white : Colors.grey;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      // Membuat container untuk tombol
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c),
        ),
        // Mengatur lebar minimum tombol berdasarkan lebar layar
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width * 0.275,
        ),
        // Baris untuk menata ikon dan teks
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Icon(icon, size: 18, color: c),
            // Teks label tombol
            Text(
              label,
              style: TextStyle(color: c),
            ),
          ],
        ),
      ),
    );
  }
}
