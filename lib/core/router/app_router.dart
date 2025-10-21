import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/screens/modern_auth_screen.dart'; // 🔥 NEW MODERN UI
import '../../features/auth/screens/verify_otp_screen.dart';
import '../../features/home/screens/modern_home_screen.dart'; // 🔥 NEW MODERN HOME
import '../../features/chat/screens/chat_screen.dart';
import '../../features/status/screens/status_screen.dart';
import '../../features/calls/screens/call_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/invite/invite_screen.dart';
import '../../features/contacts/screens/sync_contacts_screen.dart';
import '../../features/contacts/screens/contacts_list_screen.dart';
import '../services/storage_service.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final storage = ref.watch(storageServiceProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final isLoggedIn = await storage.isLoggedIn();
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register') ||
          state.matchedLocation.startsWith('/verify-otp');

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      // 🔥 Modern Auth Screen (Login + Register in one)
      GoRoute(
        path: '/login',
        builder: (context, state) => const ModernAuthScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const ModernAuthScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final identifier = state.uri.queryParameters['identifier'] ?? '';
          return VerifyOTPScreen(identifier: identifier);
        },
      ),

      // Main app routes
      GoRoute(
        path: '/home',
        builder: (context, state) => const ModernHomeScreen(), // 🔥 NEW
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) {
          final chatId = state.pathParameters['id']!;
          return ChatScreen(chatId: chatId);
        },
      ),
      GoRoute(
        path: '/status',
        builder: (context, state) => const StatusScreen(),
      ),
      GoRoute(
        path: '/call/:id',
        builder: (context, state) {
          final callId = state.pathParameters['id']!;
          final isVideo = state.uri.queryParameters['video'] == 'true';
          return CallScreen(callId: callId, isVideo: isVideo);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/invite',
        builder: (context, state) => const InviteScreen(),
      ),
      GoRoute(
        path: '/sync-contacts',
        builder: (context, state) => const SyncContactsScreen(),
      ),
      GoRoute(
        path: '/contacts',
        builder: (context, state) => const ContactsListScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});
