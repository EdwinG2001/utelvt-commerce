import 'package:flutter/material.dart';

class UTLVTELogo extends StatelessWidget {
  final double? width;
  final double? height;
  
  const UTLVTELogo({
    super.key,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 120,
      height: height ?? 120,
      child: Image.asset(
        'assets/images/utelvtlogo.png', // Tu nueva imagen PNG sin fondo
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Widget de respaldo si la imagen no se encuentra
          return Container(
            width: width ?? 120,
            height: height ?? 120,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported,
                  size: 40,
                  color: Colors.grey[600],
                ),
                const SizedBox(height: 8),
                Text(
                  'UTELVT\nLogo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
