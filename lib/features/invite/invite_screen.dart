import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/invite_service.dart';

/// 📲 Invite Friends Screen - Share Zingo
class InviteScreen extends StatelessWidget {
  const InviteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final inviteService = InviteService();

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
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xFF00FF88)),
                      onPressed: () => context.pop(),
                    ),
                    const Text(
                      'Invite Friends',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF00FF88).withOpacity(0.1),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00FF88).withOpacity(0.3),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.share,
                        size: 60,
                        color: Color(0xFF00FF88),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Invite friends to Zingo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Share the best private messaging app',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Options
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildInviteOption(
                      icon: Icons.share,
                      title: 'Share Link',
                      subtitle: 'Share via any app',
                      color: const Color(0xFF00FF88),
                      onTap: () => inviteService.shareInviteLink(),
                    ),
                    _buildInviteOption(
                      icon: Icons.message,
                      title: 'Share via SMS',
                      subtitle: 'Send invitation by text',
                      color: Colors.blue,
                      onTap: () {
                        // TODO: Select contact for SMS
                        inviteService.shareInviteLink();
                      },
                    ),
                    _buildInviteOption(
                      icon: Icons.email,
                      title: 'Share via Email',
                      subtitle: 'Send invitation by email',
                      color: Colors.orange,
                      onTap: () {
                        // TODO: Select contact for Email
                        inviteService.shareInviteLink();
                      },
                    ),
                    _buildInviteOption(
                      icon: Icons.chat,
                      title: 'Share on WhatsApp',
                      subtitle: 'Invite via WhatsApp',
                      color: Colors.green,
                      onTap: () {
                        // TODO: Open WhatsApp
                        inviteService.shareInviteLink();
                      },
                    ),
                    _buildInviteOption(
                      icon: Icons.flutter_dash,
                      title: 'Share on Twitter',
                      subtitle: 'Tweet about Zingo',
                      color: Colors.lightBlue,
                      onTap: () => inviteService.shareToSocialMedia('twitter'),
                    ),
                    _buildInviteOption(
                      icon: Icons.facebook,
                      title: 'Share on Facebook',
                      subtitle: 'Post on your timeline',
                      color: Colors.indigo,
                      onTap: () => inviteService.shareToSocialMedia('facebook'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInviteOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: color,
          size: 16,
        ),
      ),
    );
  }
}
