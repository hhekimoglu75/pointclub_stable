import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../services/customer_service.dart';
import 'customer_home_screen.dart';
import 'customer_qr_screen.dart';
import 'customer_rewards_screen.dart';
import 'customer_product_counters_screen.dart';
import 'customer_profile_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  final Business business;
  final Customer customer;

  const CustomerMainScreen({
    super.key,
    required this.business,
    required this.customer,
  });

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Customer?>(
      stream: CustomerService.watchCustomerById(widget.customer.id),
      builder: (context, snapshot) {
        final currentCustomer = snapshot.data ?? widget.customer;

        final pages = [
          CustomerHomeScreen(
            business: widget.business,
            customer: currentCustomer,
          ),
          CustomerQrScreen(
            business: widget.business,
            customer: currentCustomer,
          ),
          CustomerRewardsScreen(
            business: widget.business,
            customer: currentCustomer,
          ),
          CustomerProductCountersScreen(customer: currentCustomer),
          CustomerProfileScreen(
            business: widget.business,
            customer: currentCustomer,
          ),
        ];

        return Scaffold(
          body: pages[selectedIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Ana Sayfa',
              ),
              NavigationDestination(
                icon: Icon(Icons.qr_code_2_outlined),
                selectedIcon: Icon(Icons.qr_code_2),
                label: 'QR Kartım',
              ),
              NavigationDestination(
                icon: Icon(Icons.card_giftcard_outlined),
                selectedIcon: Icon(Icons.card_giftcard),
                label: 'Ödüllerim',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_bar_outlined),
                selectedIcon: Icon(Icons.local_bar),
                label: 'Ürün Sayaçlarım',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }
}
