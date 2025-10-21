import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/user_model.dart';
import 'api_service.dart';

/// 📇 Contact Sync Service - Find friends on Zingo
class ContactService {
  final ApiService _apiService;

  ContactService(this._apiService);

  /// Request contact permission
  Future<bool> requestPermission() async {
    final status = await Permission.contacts.request();
    return status.isGranted;
  }

  /// Get all contacts from phone
  Future<List<Contact>> getPhoneContacts() async {
    try {
      if (!await requestPermission()) {
        throw Exception('Contact permission denied');
      }

      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      return contacts;
    } catch (e) {
      print('❌ Error getting contacts: $e');
      return [];
    }
  }

  /// Sync contacts with backend and find users on Zingo
  Future<List<UserModel>> syncContactsWithZingo() async {
    try {
      final contacts = await getPhoneContacts();
      
      if (contacts.isEmpty) {
        return [];
      }

      // Extract all phone numbers
      final phoneNumbers = contacts
          .expand((contact) => contact.phones)
          .map((phone) => _normalizePhone(phone.number))
          .where((phone) => phone.isNotEmpty)
          .toSet()
          .toList();

      print('🔍 Checking ${phoneNumbers.length} numbers on Zingo...');

      // Send to backend to check which contacts are registered
      final response = await _apiService.syncContacts(phoneNumbers);

      final users = (response['users'] as List)
          .map((json) => UserModel.fromJson(json))
          .toList();

      print('✅ Found ${users.length} contacts on Zingo!');
      
      return users;
    } catch (e) {
      print('❌ Error syncing contacts: $e');
      return [];
    }
  }

  /// Get contacts NOT on Zingo (for invite)
  Future<List<Contact>> getContactsNotOnZingo() async {
    try {
      final allContacts = await getPhoneContacts();
      final usersOnZingo = await syncContactsWithZingo();
      
      final zingoPhones = usersOnZingo
          .map((user) => _normalizePhone(user.phone ?? ''))
          .toSet();

      return allContacts.where((contact) {
        final contactPhones = contact.phones
            .map((phone) => _normalizePhone(phone.number))
            .toSet();
        
        return !contactPhones.any((phone) => zingoPhones.contains(phone));
      }).toList();
    } catch (e) {
      print('❌ Error getting non-Zingo contacts: $e');
      return [];
    }
  }

  /// Normalize phone number (remove spaces, dashes, etc.)
  String _normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^\d+]'), '');
  }

  /// Search contacts by name
  List<Contact> searchContacts(List<Contact> contacts, String query) {
    if (query.isEmpty) return contacts;
    
    final lowerQuery = query.toLowerCase();
    return contacts.where((contact) {
      return contact.displayName.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Sync contacts and return detailed info
  Future<Map<String, dynamic>> syncContacts() async {
    try {
      final allContacts = await getPhoneContacts();
      final usersOnZingo = await syncContactsWithZingo();
      
      final zingoPhones = usersOnZingo
          .map((user) => _normalizePhone(user.phone ?? ''))
          .toSet();
      
      final contactList = allContacts.map((contact) {
        final phones = contact.phones.map((p) => p.number).toList();
        final isOnZingo = phones.any((phone) => 
          zingoPhones.contains(_normalizePhone(phone))
        );
        
        return {
          'name': contact.displayName,
          'phone': phones.isNotEmpty ? phones.first : '',
          'isOnZingo': isOnZingo,
        };
      }).toList();
      
      return {
        'contacts': contactList,
        'foundOnZingo': usersOnZingo.length,
      };
    } catch (e) {
      print('❌ Error syncing: $e');
      return {
        'contacts': [],
        'foundOnZingo': 0,
      };
    }
  }
}
