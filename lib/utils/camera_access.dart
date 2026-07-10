import 'package:flutter/material.dart';

Future<bool> confirmCameraAccess(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Kamera izni'),
      content: const Text(
        'PointClub, işletme ve müşteri QR kodlarını okutmak için kamerayı kullanır. '
        'Devam ettiğinizde cihazınız kamera erişimi isteyebilir.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Devam Et'),
        ),
      ],
    ),
  );

  return result == true;
}
