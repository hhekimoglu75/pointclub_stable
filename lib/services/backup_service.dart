import 'dart:convert';
import '../models/business.dart';

class BackupService {
  static String createBusinessBackupJson(Business business) {
    final backupData = {
      'backupType': 'business',
      'backupDate': DateTime.now().toIso8601String(),
      'version': '1.0.0',
      'business': business.toJson(),
      'customers': [],
      'staffUsers': [],
      'campaigns': [],
      'pointTransactions': [],
    };

    return const JsonEncoder.withIndent('  ').convert(backupData);
  }

  static String createFullSystemBackupJson(List<Business> businesses) {
    final backupData = {
      'backupType': 'full_system',
      'backupDate': DateTime.now().toIso8601String(),
      'version': '1.0.0',
      'businesses': businesses.map((business) => business.toJson()).toList(),
      'customers': [],
      'staffUsers': [],
      'campaigns': [],
      'pointTransactions': [],
    };

    return const JsonEncoder.withIndent('  ').convert(backupData);
  }
}