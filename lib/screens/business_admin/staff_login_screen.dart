import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../services/business_service.dart';
import '../../services/staff_user_service.dart';
import '../../services/password_hash_service.dart';
import 'business_admin_dashboard_screen.dart';

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool showPassword = false;

  Future<void> loginBusinessAdmin() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanıcı adı ve şifre giriniz')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final List<Business> businesses = await BusinessService.getBusinessesOnce();
    final staffUser = await StaffUserService.findByEmailAndPassword(
      email: username,
      password: password,
    );

    Business? foundBusiness;

    if (staffUser != null) {
      for (final item in businesses) {
        if (item.id == staffUser.businessId) {
          foundBusiness = item;
          break;
        }
      }
    } else {
      for (final item in businesses) {
        if ((item.adminUsername.toLowerCase() == username.toLowerCase() ||
                item.adminEmail.toLowerCase() == username.toLowerCase()) &&
            PasswordHashService.verify(password, item.adminPassword)) {
          foundBusiness = item;
          if (!PasswordHashService.isHashed(item.adminPassword)) {
            await BusinessService.updateBusiness(
              item.copyWith(
                adminPassword: PasswordHashService.hash(password),
              ),
            );
          }
          break;
        }
      }
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (foundBusiness == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İşletme giriş bilgileri hatalı')),
      );
      return;
    }

    if (!foundBusiness.isActive) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Bu işletme pasif durumda')));
      return;
    }

    final contractExpired =
        foundBusiness.contractEndDate.isBefore(DateTime.now()) ||
        foundBusiness.contractStatus == 'expired' ||
        foundBusiness.contractStatus == 'cancelled';

    if (contractExpired) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu işletmenin sözleşmesi sona ermiş. Panele erişilemez.'),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => BusinessAdminDashboardScreen(
          business: foundBusiness!,
          currentStaff: staffUser,
        ),
      ),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('İşletme Girişi'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 430),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.store, size: 80, color: Colors.deepPurple),
                const SizedBox(height: 20),
                const Text(
                  'İşletme Paneli',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'İşletme kullanıcı adı ve şifresi ile giriş yapın.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    labelText: 'Kullanıcı Adı',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: !showPassword,
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        showPassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          showPassword = !showPassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : loginBusinessAdmin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      isLoading ? 'Kontrol Ediliyor...' : 'Panele Gir',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
