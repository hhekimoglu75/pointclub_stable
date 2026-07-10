import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import 'customer_main_screen.dart';

class CustomerLoginScreen extends StatefulWidget {
  final Business business;

  const CustomerLoginScreen({super.key, required this.business});

  @override
  State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool rememberMe = true;
  bool isLoading = false;
  bool isCheckingSavedLogin = true;

  @override
  void initState() {
    super.initState();
    checkSavedLogin();
  }

  Future<void> checkSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString('customer_email') ?? '';
    final savedBusinessId = prefs.getString('customer_business_id') ?? '';

    emailController.text = savedEmail;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null && savedBusinessId == widget.business.id) {
      final customer = await findCustomerByEmail(currentUser.email ?? '');

      if (!mounted) return;

      if (customer != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CustomerMainScreen(
              business: widget.business,
              customer: customer,
            ),
          ),
        );
        return;
      }
    }

    if (!mounted) return;

    setState(() {
      isCheckingSavedLogin = false;
    });
  }

  Future<Customer?> findCustomerByEmail(String email) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('customers')
        .where('businessId', isEqualTo: widget.business.id)
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return Customer.fromJson(snapshot.docs.first.data());
  }

  Future<void> login() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('E-posta ve şifre giriniz')));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final customer = await findCustomerByEmail(email);

      if (customer == null) {
        throw Exception('Bu işletmeye ait müşteri kaydı bulunamadı');
      }

      final prefs = await SharedPreferences.getInstance();

      if (rememberMe) {
        await prefs.setString('customer_email', email);
        await prefs.setString('customer_business_id', widget.business.id);
      } else {
        await prefs.remove('customer_email');
        await prefs.remove('customer_business_id');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CustomerMainScreen(business: widget.business, customer: customer),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Giriş başarısız: $e')));
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> sendPasswordResetEmail() async {
    final email = emailController.text.trim().toLowerCase();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Şifre sıfırlama için e-posta adresinizi yazın'),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Şifre sıfırlama e-postası gönderilemedi';

      if (e.code == 'user-not-found') {
        message = 'Bu e-posta ile kayıtlı kullanıcı bulunamadı';
      } else if (e.code == 'invalid-email') {
        message = 'Geçerli bir e-posta giriniz';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> logoutSavedUser() async {
    final prefs = await SharedPreferences.getInstance();

    await FirebaseAuth.instance.signOut();
    await prefs.remove('customer_email');
    await prefs.remove('customer_business_id');

    if (!mounted) return;

    setState(() {
      emailController.clear();
      passwordController.clear();
      isCheckingSavedLogin = false;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isCheckingSavedLogin) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8F5FF),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Müşteri Girişi'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person, size: 78, color: Colors.deepPurple),

                const SizedBox(height: 18),

                Text(
                  widget.business.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Müşteri hesabınıza giriş yapın',
                  style: TextStyle(color: Colors.black54),
                ),

                const SizedBox(height: 28),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),

                const SizedBox(height: 14),

                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: Icon(Icons.lock),
                  ),
                ),

                const SizedBox(height: 10),

                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 360) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: rememberMe,
                            onChanged: (value) {
                              setState(() {
                                rememberMe = value;
                              });
                            },
                            title: const Text('Beni Hatırla'),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: sendPasswordResetEmail,
                              child: const Text('Şifremi Unuttum'),
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: rememberMe,
                            onChanged: (value) {
                              setState(() {
                                rememberMe = value;
                              });
                            },
                            title: const Text('Beni Hatırla'),
                          ),
                        ),
                        TextButton(
                          onPressed: sendPasswordResetEmail,
                          child: const Text('Şifremi Unuttum'),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : login,
                    icon: const Icon(Icons.login),
                    label: Text(isLoading ? 'Giriş yapılıyor...' : 'Giriş Yap'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: logoutSavedUser,
                  child: const Text('Kayıtlı girişi temizle'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
