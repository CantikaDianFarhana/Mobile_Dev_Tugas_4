// Membuat kelas untuk menyimpan data gambar di galeri
class ImageGallery {
  final int id;
  final String path;
  final bool isOnLongPress;

  // Konstruktor dengan parameter yang dibutuhkan seperti ID dan path
  const ImageGallery({
    required this.id,
    required this.path,
    this.isOnLongPress = false,
  });

  // Fungsi untuk buat salinan objek dengan opsi mengubah nilai
  ImageGallery copyWith({
    int? id,
    String? path,
    bool? isOnLongPress,
  }) {
    // Mengembalikan objek ImageGallery baru dengan nilai yang diperbarui
    return ImageGallery(
      id: id ?? this.id,
      path: path ?? this.path,
      isOnLongPress: isOnLongPress ?? this.isOnLongPress,
    );
  }
}
