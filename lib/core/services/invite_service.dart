import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// 📲 Invite Service - Share Zingo with friends
class InviteService {
  static const String appName = 'Zingo';
  // 🔥 REAL APK DOWNLOAD LINK - Update this with your actual hosting URL
  static const String downloadUrl = 'https://github.com/YourUsername/zingo/releases/latest/download/zingo.apk';
  static const String websiteUrl = 'https://zingo-app.web.app'; // Firebase Hosting URL
  
  /// Generate invite message with real download link
  String _getInviteMessage() {
    return '''
🔥 Join me on $appName - The Most Secure Messenger!

✅ End-to-End Encrypted Chats
✅ Voice & Video Calls
✅ Share Photos & Videos  
✅ Status Updates & Stories
✅ No Ads, No Tracking

📲 Download APK:
$downloadUrl

🌐 Website:
$websiteUrl

Let's chat securely! 🚀🔒
    ''';
  }

  /// Share invite link via system share sheet
  Future<void> shareInviteLink({String? customMessage}) async {
    final message = customMessage ?? _getInviteMessage();

    await Share.share(
      message,
      subject: 'Join $appName!',
    );
  }

  /// Send WhatsApp invite to specific number
  Future<void> sendWhatsAppInvite(String phoneNumber) async {
    final message = Uri.encodeComponent(
      '🔥 Hey! Join me on $appName - the best private messaging app!\n\n'
      'Download: $downloadUrl'
    );

    final url = 'whatsapp://send?phone=$phoneNumber&text=$message';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // Fallback to regular share
      await shareInviteLink();
    }
  }

  /// Send SMS invite to specific number
  Future<void> sendSMSInvite(String phoneNumber) async {
    final message = Uri.encodeComponent(
      '${_getInviteMessage()}\n\n$downloadUrl',
    );

    final url = 'sms:$phoneNumber?body=$message';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      await shareInviteLink();
    }
  }

  /// Send email invite
  Future<void> sendEmailInvite(String email) async {
    final subject = Uri.encodeComponent('Join me on $appName!');
    final body = Uri.encodeComponent(
      'Hey!\n\n'
      'I\'m using $appName for messaging and I think you should try it too!\n\n'
      'Features:\n'
      '• End-to-end encrypted\n'
      '• Voice & video calls\n'
      '• Self-hosted & private\n'
      '• Beautiful UI\n\n'
      'Download: $downloadUrl'
    );

    final url = 'mailto:$email?subject=$subject&body=$body';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      await shareInviteLink();
    }
  }

  /// Share QR code (if you implement QR generation)
  Future<void> shareQRCode() async {
    // TODO: Generate QR code with app link
    await shareInviteLink();
  }

  /// Share to social media
  Future<void> shareToSocialMedia(String platform) async {
    final text = Uri.encodeComponent(
      'Check out $appName! $downloadUrl'
    );

    String? url;

    switch (platform.toLowerCase()) {
      case 'twitter':
        url = 'https://twitter.com/intent/tweet?text=$text';
        break;
      case 'facebook':
        url = 'https://www.facebook.com/sharer/sharer.php?u=$downloadUrl';
        break;
      case 'telegram':
        url = 'https://t.me/share/url?url=$downloadUrl&text=$text';
        break;
      default:
        await shareInviteLink();
        return;
    }

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  /// Get shareable link with referral code (for tracking)
  String getReferralLink(String userId) {
    return '$downloadUrl?ref=$userId';
  }
}
