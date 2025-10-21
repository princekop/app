import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/services/contact_service.dart';
import '../../../core/services/api_service.dart';

/// 📇 Contact Sync Screen - Ultra Modern UI
class SyncContactsScreen extends ConsumerStatefulWidget {
  const SyncContactsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SyncContactsScreen> createState() => _SyncContactsScreenState();
}

class _SyncContactsScreenState extends ConsumerState<SyncContactsScreen>
    with SingleTickerProviderStateMixin {
  late ContactService _contactService;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  
  bool _isSyncing = false;
  bool _isPermissionGranted = false;
  List<Map<String, dynamic>> _syncedContacts = [];
  int _foundOnZingo = 0;

  @override
  void initState() {
    super.initState();
    _contactService = ContactService(ref.read(apiServiceProvider));
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    
    _checkPermission();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.contacts.status;
    setState(() {
      _isPermissionGranted = status.isGranted;
    });
  }

  Future<void> _requestPermission() async {
    final status = await Permission.contacts.request();
    setState(() {
      _isPermissionGranted = status.isGranted;
    });
    
    if (status.isGranted) {
      _syncContacts();
    }
  }

  Future<void> _syncContacts() async {
    if (!_isPermissionGranted) {
      await _requestPermission();
      return;
    }

    setState(() {
      _isSyncing = true;
      _syncedContacts = [];
      _foundOnZingo = 0;
    });

    try {
      // Sync contacts with backend
      final result = await _contactService.syncContacts();
      
      setState(() {
        _syncedContacts = result['contacts'] ?? [];
        _foundOnZingo = result['foundOnZingo'] ?? 0;
        _isSyncing = false;
      });

      // Show success
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Found $_foundOnZingo friends on Zingo!'),
            backgroundColor: const Color(0xFF00FF88),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSyncing = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF000000),
              Color(0xFF0A0A0A),
              Color(0xFF1C1C1C),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              _buildAppBar(),
              
              // Content
              Expanded(
                child: _isSyncing
                    ? _buildSyncingView()
                    : _syncedContacts.isEmpty
                        ? _buildWelcomeView()
                        : _buildContactsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF00FF88)),
            onPressed: () => context.pop(),
          ),
          const Text(
            'Sync Contacts',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          if (!_isSyncing && _syncedContacts.isNotEmpty)
            TextButton.icon(
              onPressed: _syncContacts,
              icon: const Icon(Icons.refresh, color: Color(0xFF00FF88)),
              label: const Text(
                'REFRESH',
                style: TextStyle(color: Color(0xFF00FF88)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWelcomeView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          // Animated Icon
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00FF88).withOpacity(0.1),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00FF88).withOpacity(0.3),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.contacts_rounded,
                size: 100,
                color: Color(0xFF00FF88),
              ),
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Title
          const Text(
            'Find Your Friends',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Subtitle
          Text(
            'Sync your contacts to find friends\nwho are already on Zingo',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 60),
          
          // Features
          _buildFeatureItem(
            icon: Icons.security,
            title: 'Private & Secure',
            subtitle: 'Your contacts are encrypted',
          ),
          
          _buildFeatureItem(
            icon: Icons.speed,
            title: 'Lightning Fast',
            subtitle: 'Sync happens in seconds',
          ),
          
          _buildFeatureItem(
            icon: Icons.people,
            title: 'Find Friends',
            subtitle: 'See who\'s already on Zingo',
          ),
          
          const SizedBox(height: 60),
          
          // Sync Button
          _buildSyncButton(),
          
          const SizedBox(height: 20),
          
          // Privacy Note
          Text(
            'We never store your contacts.\nThey\'re only used for matching.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00FF88).withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF88).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF00FF88), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00FF88), Color(0xFF00CC6A)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00FF88).withOpacity(0.5),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _isPermissionGranted ? _syncContacts : _requestPermission,
        icon: Icon(
          _isPermissionGranted ? Icons.sync : Icons.lock_open,
          color: Colors.black,
        ),
        label: Text(
          _isPermissionGranted ? 'SYNC CONTACTS' : 'GRANT PERMISSION',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }

  Widget _buildSyncingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  color: Color(0xFF00FF88),
                  strokeWidth: 4,
                ),
              ),
              const Icon(
                Icons.sync,
                size: 60,
                color: Color(0xFF00FF88),
              ),
            ],
          ),
          const SizedBox(height: 40),
          const Text(
            'Syncing Contacts...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Finding your friends on Zingo',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsList() {
    return Column(
      children: [
        // Stats
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF00FF88).withOpacity(0.2),
                const Color(0xFF00FF88).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF00FF88)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.phone,
                value: '${_syncedContacts.length}',
                label: 'Total',
              ),
              Container(
                width: 1,
                height: 40,
                color: const Color(0xFF00FF88).withOpacity(0.3),
              ),
              _buildStatItem(
                icon: Icons.people,
                value: '$_foundOnZingo',
                label: 'On Zingo',
              ),
            ],
          ),
        ),
        
        // Contacts List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _syncedContacts.length,
            itemBuilder: (context, index) {
              final contact = _syncedContacts[index];
              return _buildContactItem(contact);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF00FF88), size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem(Map<String, dynamic> contact) {
    final isOnZingo = contact['isOnZingo'] ?? false;
    final name = contact['name'] ?? 'Unknown';
    final phone = contact['phone'] ?? '';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOnZingo
              ? const Color(0xFF00FF88).withOpacity(0.3)
              : Colors.white.withOpacity(0.1),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: isOnZingo
              ? const Color(0xFF00FF88).withOpacity(0.2)
              : Colors.white.withOpacity(0.1),
          child: Text(
            name[0].toUpperCase(),
            style: TextStyle(
              color: isOnZingo ? const Color(0xFF00FF88) : Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          phone,
          style: TextStyle(color: Colors.white.withOpacity(0.6)),
        ),
        trailing: isOnZingo
            ? ElevatedButton(
                onPressed: () {
                  // TODO: Start chat with this contact
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text('CHAT'),
              )
            : TextButton.icon(
                onPressed: () {
                  // TODO: Invite this contact
                },
                icon: const Icon(Icons.share, color: Color(0xFF00FF88), size: 16),
                label: const Text(
                  'Invite',
                  style: TextStyle(color: Color(0xFF00FF88)),
                ),
              ),
      ),
    );
  }
}
