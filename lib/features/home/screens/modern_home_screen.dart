import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../chat/providers/chat_provider.dart';
import '../../../core/models/chat_model.dart';

/// 🔥 ULTRA MODERN HOME SCREEN - Matte Black with Neon Accents
class ModernHomeScreen extends ConsumerStatefulWidget {
  const ModernHomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ModernHomeScreen> createState() => _ModernHomeScreenState();
}

class _ModernHomeScreenState extends ConsumerState<ModernHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Load chats after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChats();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadChats() {
    ref.invalidate(chatProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF000000), // Deep black
              Color(0xFF0A0A0A), // Matte black
              Color(0xFF1C1C1C), // Smoky grey
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildChatsTab(),
                    _buildStatusTab(),
                    _buildCallsTab(),
                    _buildContactsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00FF88).withOpacity(0.1),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          // Title
          const Text(
            'ZINGO',
            style: TextStyle(
              color: Color(0xFF00FF88),
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          
          // Search button
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF00FF88)),
            onPressed: () {
              // TODO: Search
            },
          ),
          
          // Menu button
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF00FF88)),
            color: const Color(0xFF1A1A1A),
            onSelected: (value) {
              if (value == 'invite') {
                context.push('/invite');
              } else if (value == 'settings') {
                context.push('/settings');
              } else if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'invite',
                child: Row(
                  children: [
                    Icon(Icons.person_add, color: Color(0xFF00FF88)),
                    SizedBox(width: 12),
                    Text('Invite Friends', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Color(0xFF00FF88)),
                    SizedBox(width: 12),
                    Text('Settings', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF00FF88).withOpacity(0.3),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: const Color(0xFF00FF88),
          borderRadius: BorderRadius.circular(30),
        ),
        labelColor: Colors.black,
        unselectedLabelColor: Colors.white70,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'CHATS'),
          Tab(text: 'STATUS'),
          Tab(text: 'CALLS'),
          Tab(text: 'CONTACTS'),
        ],
      ),
    );
  }

  Widget _buildChatsTab() {
    final chatsAsync = ref.watch(chatProvider);

    return chatsAsync.when(
      data: (chats) {
        if (chats.isEmpty) {
          return _buildEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'No Chats Yet',
            subtitle: 'Start a conversation by tapping the + button',
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadChats(),
          backgroundColor: const Color(0xFF1A1A1A),
          color: const Color(0xFF00FF88),
          child: ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              return _buildChatItem(chat);
            },
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFF00FF88)),
      ),
      error: (error, stack) => _buildEmptyState(
        icon: Icons.error_outline,
        title: 'Error Loading Chats',
        subtitle: error.toString(),
      ),
    );
  }

  Widget _buildChatItem(ChatModel chat) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00FF88).withOpacity(0.1),
        ),
      ),
      child: ListTile(
        onTap: () => context.push('/chat/${chat.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF00FF88).withOpacity(0.2),
              backgroundImage: chat.participants.firstOrNull?.avatar != null
                  ? NetworkImage(chat.participants.first.avatar!)
                  : null,
              child: chat.participants.firstOrNull?.avatar == null
                  ? Text(
                      chat.participants.firstOrNull?.name.substring(0, 1).toUpperCase() ?? '?',
                      style: const TextStyle(
                        color: Color(0xFF00FF88),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            if (chat.participants.firstOrNull?.online ?? false)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00FF88),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF1A1A1A), width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          chat.participants.firstOrNull?.name ?? 'Unknown',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          chat.lastMessage?.content ?? 'No messages yet',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              chat.lastMessage?.createdAt != null
                  ? timeago.format(chat.lastMessage!.createdAt)
                  : '',
              style: TextStyle(
                color: const Color(0xFF00FF88).withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTab() {
    return _buildEmptyState(
      icon: Icons.auto_awesome,
      title: 'Status Updates',
      subtitle: 'Share your moments with friends\nComing soon!',
    );
  }

  Widget _buildCallsTab() {
    return _buildEmptyState(
      icon: Icons.call,
      title: 'Voice & Video Calls',
      subtitle: 'Start calling your friends\nComing soon!',
    );
  }

  Widget _buildContactsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00FF88).withOpacity(0.1),
            ),
            child: const Icon(
              Icons.contacts,
              size: 80,
              color: Color(0xFF00FF88),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Sync Your Contacts',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Find friends who are already on Zingo',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => context.push('/sync-contacts'),
                icon: const Icon(Icons.sync, color: Colors.black),
                label: const Text('SYNC NOW'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () => context.push('/contacts'),
                icon: const Icon(Icons.people, color: Color(0xFF00FF88)),
                label: const Text('VIEW ALL'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF00FF88),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  side: const BorderSide(color: Color(0xFF00FF88)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: const Color(0xFF00FF88).withOpacity(0.3),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00FF88).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () {
          // TODO: New chat
          _showNewChatOptions();
        },
        backgroundColor: const Color(0xFF00FF88),
        child: const Icon(Icons.add, color: Colors.black, size: 32),
      ),
    );
  }

  void _showNewChatOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF00FF88),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            _buildBottomSheetOption(
              icon: Icons.person_add,
              title: 'New Chat',
              onTap: () {
                Navigator.pop(context);
                // TODO: Select contact
              },
            ),
            _buildBottomSheetOption(
              icon: Icons.group_add,
              title: 'New Group',
              onTap: () {
                Navigator.pop(context);
                // TODO: Create group
              },
            ),
            _buildBottomSheetOption(
              icon: Icons.share,
              title: 'Invite Friends',
              onTap: () {
                Navigator.pop(context);
                context.push('/invite');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF00FF88).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF00FF88)),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF00FF88), size: 16),
    );
  }

  void _logout() {
    // TODO: Logout logic
    context.go('/login');
  }
}
