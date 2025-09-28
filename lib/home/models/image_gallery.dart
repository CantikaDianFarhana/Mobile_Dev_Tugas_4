class ImageGallery {
  final int id;
  final String path;
  final bool isOnLongPress;

  const ImageGallery({
    required this.id,
    required this.path,
    this.isOnLongPress = false,
  });

  ImageGallery copyWith({
    int? id,
    String? path,
    bool? isOnLongPress,
  }) {
    return ImageGallery(
      id: id ?? this.id,
      path: path ?? this.path,
      isOnLongPress: isOnLongPress ?? this.isOnLongPress,
    );
  }
}
