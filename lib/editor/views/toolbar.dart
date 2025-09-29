import 'package:flutter/material.dart';

import '../painter.dart';
import '../widgets/color_dot.dart';
import '../widgets/editor_mode_button.dart';

// Membuat kelas EditorToolbar sebagai widget yang tidak berubah (StatelessWidget)
class EditorToolbar extends StatelessWidget {
  // Konstruktor dengan parameter yang dibutuhkan
  const EditorToolbar({
    super.key, // Kunci untuk identifikasi widget
    required this.mode,
    required this.penColor,
    required this.penWidth,
    required this.canUndo,
    required this.onModeChange,
    required this.onUndo,
    required this.onResetView,
    required this.onColorSelected,
    required this.onWidthChanged,
  });
  // Mendefinisikan variabel untuk menyimpan mode saat ini
  final AnnotMode mode;
  final Color penColor;
  final double penWidth;
  final bool canUndo;

  // Mendefinisikan fungsi untuk mengubah mode
  final ValueChanged<AnnotMode> onModeChange;
  final VoidCallback onUndo;
  final VoidCallback onResetView;
  final ValueChanged<Color> onColorSelected;
  final ValueChanged<double> onWidthChanged;

  // Fungsi untuk membangun tampilan widget
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black54,
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 12,
            children: [
              // Tombol untuk mode View
              EditorModeButton(
                icon: Icons.pan_tool_alt_rounded,
                label: 'View',
                selected: mode == AnnotMode.view, // Status apakah tombol dipilih
                onTap: () => onModeChange(AnnotMode.view), // Fungsi saat tombol ditekan
              ),
              // Tombol untuk mode Draw
              EditorModeButton(
                icon: Icons.edit_rounded,
                label: 'Draw',
                selected: mode == AnnotMode.draw,
                onTap: () => onModeChange(AnnotMode.draw),
              ),
              // Tombol untuk mode Erase
              EditorModeButton(
                icon: Icons.auto_fix_normal_rounded,
                label: 'Erase',
                selected: mode == AnnotMode.erase,
                onTap: () => onModeChange(AnnotMode.erase),
              ),
            ],
          ),
          // Baris untuk tombol Undo dan Reset View
          Row(
            spacing: 12,
            children: [
              Expanded(
                // Membuat tombol memenuhi ruang yang tersedia
                child: InkWell(
                  //Fungsi saat tombol ditekan, hanya aktif jika canUndo true
                  onTap: canUndo ? onUndo : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    // Mengatur border tombol
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        // Warna border berdasarkan status canUndo
                        color: canUndo ? Colors.white : Colors.grey,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      // Menata elemen supaya merata
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(
                          // Ikon untuk tombol Undo
                          Icons.undo_rounded,
                          size: 18,
                          // Warna ikon berdasarkan status canUndo
                          color: canUndo ? Colors.white : Colors.grey,
                        ),
                        Text(
                          'Undo',
                          // Warna teks berdasarkan status canUndo
                          style: TextStyle(
                            color: canUndo ? Colors.white : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Tombol Reset View
              Expanded(
              //Membuat tombol memenuhi ruang yang ada
                child: InkWell(
                  onTap: onResetView,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white),
                    ),
                    // Baris untuk ikon dan teks di dalam tombol
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Ikon untuk tombol Reset View
                        Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        Text(
                          'Reset View', // Label teks
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Kolom untuk pemilihan warna
          Column(
            spacing: 16,
            children: [
              // Teks untuk label bagian warna
              const Text(
                'Colors:',
                style: TextStyle(color: Colors.white),
              ),
              // Baris untuk menampilkan pilihan warna
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                // Daftar elemen warna
                children: [
                  // Loop untuk membuat tombol warna
                  for (final c in [
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                    Colors.yellow,
                    Colors.white,
                    Colors.black,
                  ])
                  // Padding untuk setiap tombol warna
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      // Widget untuk menampilkan titik warna
                      child: ColorDot(
                        color: c, // Warna yang ditampilkan
                        selected: penColor == c,
                        onTap: () => onColorSelected(c),
                      ),
                    ),
                ],
              ),
            ],
          ),
          // Kolom untuk pengaturan ketebalan pena
          Column(
            children: [
              // Teks untuk label bagian ketebalan
              const Text(
                'Thickness:', // Label teks
                style: TextStyle(color: Colors.white), // Warna teks
              ),
              // Slider untuk atur ketebalan pena
              Slider(
                value: penWidth, // Nilai ketebalan saat ini
                min: 1, // Nilai minimum ketebalan
                max: 25, // Nilai maksimum ketebalan
                label: penWidth.toStringAsFixed(0), // Menampilkan nilai ketebalan
                activeColor: Colors.deepPurpleAccent,
                onChanged: onWidthChanged, // Fungsi saat ketebalan diubah
              ),
            ],
          ),
        ],
      ),
    );
  }
}
