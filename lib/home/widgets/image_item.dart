import 'dart:io';

import 'package:flutter/material.dart';

import '../models/image_gallery.dart';

class ImageItem extends StatelessWidget {
  final ImageGallery image;

  const ImageItem({
    super.key,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width / 4 - 16,
      height: size.width / 4 - 16,
      child: (image.isOnLongPress)
          ? Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(4),
                    child: Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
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
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepPurpleAccent,
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            )
          : ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(4),
              child: Image.file(
                File(image.path),
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}
