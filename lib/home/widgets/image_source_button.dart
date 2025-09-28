import 'package:flutter/material.dart';

class ImageSourceButton extends StatelessWidget {
  final IconData iconData;
  final VoidCallback onTap;
  final Color backgroundColor;

  const ImageSourceButton({
    super.key,
    required this.iconData,
    required this.onTap,
    this.backgroundColor = Colors.deepPurpleAccent,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        shape: CircleBorder(),
        minimumSize: Size(52, 52),
        backgroundColor: backgroundColor,
      ),
      child: Icon(
        iconData,
        color: Colors.white,
        size: 24,
      ),
    );
  }
}
