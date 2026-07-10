import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../services/business_service.dart';

class BusinessLogoScreen extends StatefulWidget {
  final Business business;

  const BusinessLogoScreen({super.key, required this.business});

  @override
  State<BusinessLogoScreen> createState() => _BusinessLogoScreenState();
}

class _BusinessLogoScreenState extends State<BusinessLogoScreen> {
  bool isUploading = false;

  Future<void> pickAndUploadLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result == null || result.files.single.bytes == null) return;

    final Uint8List bytes = result.files.single.bytes!;
    final fileName = result.files.single.name;

    setState(() => isUploading = true);

    try {
      final ref = FirebaseStorage.instance.ref(
        'business_logos/${widget.business.id}/$fileName',
      );

      await ref.putData(bytes);
      final url = await ref.getDownloadURL();

      final updated = widget.business.copyWith(logoUrl: url);
      await BusinessService.updateBusiness(updated);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Logo yüklendi')));

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logo yüklenemedi: $e')));
    }

    if (!mounted) return;
    setState(() => isUploading = false);
  }

  @override
  Widget build(BuildContext context) {
    final hasLogo = widget.business.logoUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('İşletme Logosu'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasLogo)
                CircleAvatar(
                  radius: 70,
                  backgroundImage: NetworkImage(widget.business.logoUrl),
                )
              else
                const CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.deepPurple,
                  child: Icon(Icons.store, color: Colors.white, size: 70),
                ),
              const SizedBox(height: 24),
              Text(
                widget.business.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: isUploading ? null : pickAndUploadLogo,
                  icon: const Icon(Icons.upload),
                  label: Text(isUploading ? 'Yükleniyor...' : 'Logo Yükle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
