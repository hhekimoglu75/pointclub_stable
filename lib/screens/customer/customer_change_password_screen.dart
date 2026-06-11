import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CustomerChangePasswordScreen extends StatefulWidget {
  const CustomerChangePasswordScreen({super.key});

  @override
  State<CustomerChangePasswordScreen> createState() =>
      _CustomerChangePasswordScreenState();
}

class _CustomerChangePasswordScreenState
    extends State<CustomerChangePasswordScreen> {
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final newPasswordAgainController = TextEditingController();

  bool isSaving = false;
  bool showCurrentPassword = false;
  bool showNewPassword = false;
  bool showNewPasswordAgain = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    newPasswordAgainController.dispose();
    super.dispose();
  }

  Future<void> changePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';

    final currentPassword = currentPasswordController.text.trim();
    final newPassword = newPasswordController.text.trim();
    final newPasswordAgain = newPasswordAgainController.text.trim();

    if (user == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Oturum bulunamadı')),
      );
      return;
    }

    if (currentPassword.isEmpty || newPassword.isEmpty || newPasswordAgain.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tüm alanları doldurun')),
      );
      return;
    }

    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yeni şifre en az 6 karakter olmalı')),
      );
      return;
    }

    if (newPassword != newPasswordAgain) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yeni şifreler eşleşmiyor')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şifre başarıyla değiştirildi')),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Şifre değiştirilemedi';

      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        message = 'Mevcut şifre hatalı';
      } else if (e.code == 'weak-password') {
        message = 'Yeni şifre çok zayıf';
      } else if (e.code == 'requires-recent-login') {
        message = 'Güvenlik için tekrar giriş yapmanız gerekiyor';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });
  }

  InputDecoration passwordDecoration({
    required String label,
    required IconData icon,
    required bool visible,
    required VoidCallback onPressed,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: IconButton(
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
        onPressed: onPressed,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Şifre Değiştir'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(
            Icons.lock_reset,
            color: Colors.deepPurple,
            size: 72,
          ),
          const SizedBox(height: 18),
          const Text(
            'Şifrenizi Güncelleyin',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 28),

          TextField(
            controller: currentPasswordController,
            obscureText: !showCurrentPassword,
            decoration: passwordDecoration(
              label: 'Mevcut Şifre',
              icon: Icons.lock,
              visible: showCurrentPassword,
              onPressed: () {
                setState(() {
                  showCurrentPassword = !showCurrentPassword;
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: newPasswordController,
            obscureText: !showNewPassword,
            decoration: passwordDecoration(
              label: 'Yeni Şifre',
              icon: Icons.lock_outline,
              visible: showNewPassword,
              onPressed: () {
                setState(() {
                  showNewPassword = !showNewPassword;
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: newPasswordAgainController,
            obscureText: !showNewPasswordAgain,
            decoration: passwordDecoration(
              label: 'Yeni Şifre Tekrar',
              icon: Icons.lock_outline,
              visible: showNewPasswordAgain,
              onPressed: () {
                setState(() {
                  showNewPasswordAgain = !showNewPasswordAgain;
                });
              },
            ),
          ),

          const SizedBox(height: 26),

          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : changePassword,
              icon: const Icon(Icons.save),
              label: Text(isSaving ? 'Güncelleniyor...' : 'Şifreyi Güncelle'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
