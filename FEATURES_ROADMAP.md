# 🔥 Zingo Premium Features Roadmap

## ✅ **COMPLETED: Matte Black UI with Smoky Gradients**

The app now has a **sick matte black theme** with:
- Pure black (#0A0A0A) background
- Smoky black (#1A1A1A) cards and surfaces
- Neon green (#00FF88) accents for buttons and status
- Smooth gradients from deep black to smoky grey
- 16px rounded corners for modern look
- Elevated buttons with neon glow effect

---

## 🚀 **FEATURE 1: Real SMS OTP (Phone Verification)**

### Current Status
- ✅ OTP codes displayed in backend console
- ❌ SMS delivery not implemented

### Implementation Steps

#### Backend: Add Twilio SMS Integration

1. **Sign up for Twilio** (https://www.twilio.com/)
   - Get free $15 credit
   - Get Phone Number, Account SID, Auth Token

2. **Update `backend/package.json`:**
```json
"dependencies": {
  "twilio": "^5.0.0"
}
```

3. **Update `backend/.env`:**
```env
TWILIO_ACCOUNT_SID=your_account_sid
TWILIO_AUTH_TOKEN=your_auth_token
TWILIO_PHONE_NUMBER=+1234567890
```

4. **Update `backend/src/controllers/authController.js`:**
```javascript
const twilio = require('twilio');
const twilioClient = twilio(
  process.env.TWILIO_ACCOUNT_SID,
  process.env.TWILIO_AUTH_TOKEN
);

// In sendOTP function:
if (process.env.NODE_ENV === 'production') {
  await twilioClient.messages.create({
    body: `Your Zingo verification code is: ${code}`,
    from: process.env.TWILIO_PHONE_NUMBER,
    to: phone
  });
} else {
  // Development: log to console
  console.log(`📱 OTP for ${phone}: ${code}`);
}
```

#### Alternative: Use MSG91 (India) or AWS SNS

**MSG91 (Cheaper for India):**
```bash
npm install msg91-node
```

**AWS SNS (Global):**
```bash
npm install aws-sdk
```

---

## 📇 **FEATURE 2: WhatsApp/Contacts Sync**

### Implementation

#### 1. Add Contact Permission in Flutter

Update `pubspec.yaml`:
```yaml
dependencies:
  contacts_service: ^0.6.3
  flutter_contacts: ^1.1.7
```

#### 2. Create Contact Sync Service

Create `lib/core/services/contact_service.dart`:
```dart
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

class ContactService {
  Future<List<Contact>> syncContacts() async {
    if (await Permission.contacts.request().isGranted) {
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );
      
      // Send to backend to check which contacts are on Zingo
      return contacts;
    }
    return [];
  }
  
  Future<List<User>> getUsersOnZingo(List<Contact> contacts) async {
    final phones = contacts
        .expand((c) => c.phones)
        .map((p) => p.number)
        .toList();
    
    // API call to check which numbers are registered
    final response = await apiService.post('/api/contacts/sync', {
      'phones': phones,
    });
    
    return (response['users'] as List)
        .map((u) => User.fromJson(u))
        .toList();
  }
}
```

#### 3. Add Backend Endpoint

`backend/src/routes/contacts.js`:
```javascript
router.post('/sync', authenticate, async (req, res) => {
  const { phones } = req.body;
  
  // Find users with matching phone numbers
  const users = await User.find({
    phone: { $in: phones }
  }).select('name phone avatar');
  
  res.json({ success: true, users });
});
```

#### 4. Add "Invite Friends" Screen

Shows contacts not on Zingo with "Invite" button

---

## 📲 **FEATURE 3: Invite Link / Share App**

### Implementation

Create `lib/features/invite/invite_screen.dart`:
```dart
import 'package:share_plus/share_plus.dart';

class InviteScreen extends StatelessWidget {
  void shareInviteLink() {
    Share.share(
      'Hey! Join me on Zingo - the best private messaging app! '
      'Download: https://zingo.app/download',
      subject: 'Join Zingo!',
    );
  }
  
  void sendWhatsAppInvite(String phone) async {
    final url = 'whatsapp://send?phone=$phone&text='
        'Hey! Join me on Zingo: https://zingo.app/download';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}
```

Add to `pubspec.yaml`:
```yaml
dependencies:
  share_plus: ^7.2.1
  url_launcher: ^6.2.3
```

---

## 😀 **FEATURE 4: Emojis & GIFs in Chat**

### Implementation

#### 1. Emoji Picker (Already Added!)
```yaml
dependencies:
  emoji_picker_flutter: ^4.3.0  # ✅ Already in pubspec
```

#### 2. Add GIF Support with Giphy

Update `pubspec.yaml`:
```yaml
dependencies:
  giphy_get: ^3.5.0
```

Create `lib/features/chat/widgets/gif_picker.dart`:
```dart
import 'package:giphy_get/giphy_get.dart';

class GifPickerButton extends StatelessWidget {
  final Function(GiphyGif) onGifSelected;
  
  void showGifPicker(BuildContext context) async {
    final gif = await GiphyGet.getGif(
      context: context,
      apiKey: 'YOUR_GIPHY_API_KEY', // Get from giphy.com/developers
      lang: GiphyLanguage.english,
    );
    
    if (gif != null) {
      onGifSelected(gif);
    }
  }
}
```

#### 3. Update Chat Screen

Add buttons for:
- 😀 Emoji picker (toggle emoji keyboard)
- 🎬 GIF picker (open Giphy selector)
- 📷 Camera
- 📁 File picker
- 🎤 Voice message

---

## 🔔 **FEATURE 5: Push Notifications**

### Option A: Firebase Cloud Messaging (FCM)

#### 1. Setup Firebase

1. Go to https://console.firebase.google.com/
2. Create project
3. Add Android app (use package name: `com.example.zingo`)
4. Download `google-services.json` → `android/app/`
5. Get Server Key from Project Settings → Cloud Messaging

#### 2. Update Flutter

Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_messaging: ^14.7.9
  flutter_local_notifications: ^17.0.0  # ✅ Already added
```

Update `android/app/build.gradle`:
```gradle
dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-messaging'
}
```

Update `android/build.gradle`:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
}
```

#### 3. Initialize in Flutter

`lib/core/services/notification_service.dart`:
```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  
  Future<void> init() async {
    // Request permission
    await _fcm.requestPermission();
    
    // Get FCM token
    String? token = await _fcm.getToken();
    print('FCM Token: $token');
    
    // Send token to backend
    await apiService.post('/api/users/fcm-token', {'token': token});
    
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      _showNotification(message);
    });
  }
  
  void _showNotification(RemoteMessage message) {
    _local.show(
      message.hashCode,
      message.notification?.title ?? 'New Message',
      message.notification?.body ?? '',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'zingo_messages',
          'Messages',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
```

#### 4. Backend: Send Push Notifications

`backend/src/utils/pushNotification.js`:
```javascript
const admin = require('firebase-admin');

admin.initializeApp({
  credential: admin.credential.cert({
    projectId: process.env.FIREBASE_PROJECT_ID,
    clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
    privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
  }),
});

async function sendPushNotification(fcmToken, title, body, data) {
  try {
    await admin.messaging().send({
      token: fcmToken,
      notification: { title, body },
      data,
      android: {
        priority: 'high',
        notification: {
          sound: 'default',
          channelId: 'zingo_messages',
        },
      },
    });
  } catch (error) {
    console.error('Push notification error:', error);
  }
}

// Call when new message arrives
socket.on('message:send', async (data) => {
  // ... save message ...
  
  // Send push to recipient
  const recipient = await User.findById(data.recipientId);
  if (recipient.fcmToken) {
    await sendPushNotification(
      recipient.fcmToken,
      `New message from ${sender.name}`,
      data.text || 'Sent a media file',
      { chatId: data.chatId, senderId: sender._id }
    );
  }
});
```

---

## 🎨 **FEATURE 6: Enhanced Chat UI**

### Message Options to Add

Create `lib/features/chat/widgets/message_options.dart`:
```dart
class MessageOptions extends StatelessWidget {
  final options = [
    {'icon': Icons.emoji_emotions, 'label': 'Emoji', 'action': () {}},
    {'icon': Icons.gif_box, 'label': 'GIF', 'action': () {}},
    {'icon': Icons.camera_alt, 'label': 'Camera', 'action': () {}},
    {'icon': Icons.photo, 'label': 'Gallery', 'action': () {}},
    {'icon': Icons.insert_drive_file, 'label': 'File', 'action': () {}},
    {'icon': Icons.mic, 'label': 'Voice', 'action': () {}},
    {'icon': Icons.location_on, 'label': 'Location', 'action': () {}},
    {'icon': Icons.contacts, 'label': 'Contact', 'action': () {}},
  ];
}
```

### Message Reactions

```dart
class MessageReaction extends StatelessWidget {
  final reactions = ['❤️', '😂', '😮', '😢', '🙏', '👍'];
  
  void addReaction(String emoji, String messageId) async {
    await apiService.post('/api/messages/$messageId/react', {
      'reaction': emoji,
    });
  }
}
```

---

## 📦 **Quick Installation Commands**

```bash
# Run the app with new theme
flutter run

# Add all new dependencies at once
flutter pub add share_plus url_launcher giphy_get firebase_core firebase_messaging contacts_service flutter_contacts

# Backend SMS (choose one)
cd backend
npm install twilio  # OR msg91-node OR aws-sdk
```

---

## 🔥 **Priority Implementation Order**

1. ✅ **Matte Black UI** - DONE!
2. **SMS OTP** - 1 hour (signup Twilio + integrate)
3. **Push Notifications** - 2 hours (setup Firebase + backend)
4. **Contact Sync** - 1 hour
5. **GIF Support** - 30 mins
6. **Invite Links** - 30 mins
7. **Enhanced Chat UI** - ongoing polish

---

## 🎯 **Testing Checklist**

- [ ] Theme looks sick in dark mode
- [ ] SMS OTP arrives on real phone
- [ ] Push notifications work when app is closed
- [ ] Contacts sync finds existing users
- [ ] GIF picker loads and sends
- [ ] Invite link opens WhatsApp/SMS
- [ ] All emoji categories work
- [ ] Message reactions display correctly

---

## 💰 **Cost Breakdown**

- **Twilio SMS**: $0.0075 per SMS (free $15 credit = 2000 SMS)
- **Firebase**: Free tier (up to 10M monthly notifications)
- **Giphy API**: Free tier (42 requests/hour)
- **VPS**: $5-10/month (already accounted for)

**Total extra cost: $0-5/month** 🚀

---

**Need help implementing any of these? Just ask!** 🔥
