# Zingo - Self-Hosted WhatsApp-Like Chat Application

A complete WhatsApp-like chat application with Flutter mobile frontend and Node.js backend. Fully self-hosted with no dependency on third-party services like Firebase or AWS.

## 🚀 Features

### 📱 Flutter Mobile App
- **Authentication**: Phone/email registration with OTP verification
- **Real-time Messaging**: 1-to-1 and group chats with Socket.IO
- **Message Status**: Sent, delivered, and read indicators
- **Typing Indicators**: Real-time typing status
- **Online/Offline Status**: User presence tracking
- **Media Sharing**: Images, videos, audio, and documents
- **Voice & Video Calls**: WebRTC-based calling
- **End-to-End Encryption**: Signal Protocol implementation
- **Status/Stories**: 24-hour ephemeral content
- **Dark/Light Theme**: WhatsApp-style UI with theme toggle
- **Clean Architecture**: Riverpod for state management

### 🖥️ Node.js Backend
- **REST API**: Complete API for all operations
- **WebSocket**: Socket.IO for real-time communication
- **Database**: MongoDB for data persistence
- **Redis**: Caching and presence management
- **Media Storage**: Local file storage with compression
- **WebRTC Signaling**: TURN/STUN server support
- **JWT Authentication**: Secure token-based auth
- **Docker Ready**: Complete containerization

## 📋 Prerequisites

### For Backend
- Node.js 16+ 
- MongoDB
- Redis
- Docker (optional)

### For Flutter App
- Flutter SDK 3.0+
- Android Studio / VS Code
- Android SDK / Xcode (for iOS)

## 🛠️ Installation

### Backend Setup

1. **Navigate to backend directory**
```bash
cd backend
```

2. **Install dependencies**
```bash
npm install
```

3. **Configure environment**
```bash
cp .env.example .env
# Edit .env with your configuration
```

4. **Run with Docker (Recommended)**
```bash
docker-compose up -d
```

OR **Run locally**
```bash
# Start MongoDB
mongod

# Start Redis
redis-server

# Start backend
npm run dev
```

5. **Backend will be available at:**
- API: http://localhost:3000
- WebSocket: ws://localhost:3000

### Flutter App Setup

1. **Install dependencies**
```bash
flutter pub get
```

2. **Generate code for models (if needed)**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. **Configure backend URL**
Edit `lib/core/config/app_config.dart`:
```dart
static const String apiBaseUrl = 'http://localhost:3000';  // or your VPS IP
static const String websocketUrl = 'ws://localhost:3000';
```

4. **Run the app**
```bash
flutter run
```

## 📱 Testing the Application

### Create Test Users

**Using backend API:**
```bash
# Register User 1
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+1234567890",
    "name": "Alice",
    "password": "password123"
  }'

# Register User 2
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+0987654321",
    "name": "Bob",
    "password": "password123"
  }'
```

**Check backend console for OTP codes** (displayed in development mode)

### Test Chat Flow

1. Open app on two devices/emulators
2. Register both users with OTP
3. Login to both accounts
4. Search for another user
5. Start a chat
6. Send messages in real-time
7. Test media uploads, voice messages, etc.

## 🔧 Configuration

### Change Backend URL (When Moving to VPS)

**Flutter App** - Edit `lib/core/config/app_config.dart`:
```dart
static const String apiBaseUrl = 'https://api.yourdomain.com';
static const String websocketUrl = 'wss://api.yourdomain.com';
static const String mediaBaseUrl = 'https://media.yourdomain.com';
```

**Backend** - Edit `.env`:
```env
API_BASE_URL=https://api.yourdomain.com
CORS_ORIGIN=*
```

## 🌐 Deployment to VPS

### Backend Deployment

See comprehensive deployment guide: `backend/DEPLOYMENT.md`

**Quick steps:**
```bash
# On VPS
git clone <your-repo>
cd backend
cp .env.example .env
# Edit .env with production values
docker-compose -f docker-compose.prod.yml up -d
```

### Setup SSL with Nginx
```bash
# Install Certbot
sudo apt install certbot python3-certbot-nginx

# Get SSL certificate
sudo certbot certonly --standalone -d api.yourdomain.com

# Configure Nginx (see backend/nginx.conf.example)
```

### Flutter App Build

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## 📂 Project Structure

```
zingo/
├── backend/                    # Node.js Backend
│   ├── src/
│   │   ├── config/            # Configuration files
│   │   ├── models/            # Database models
│   │   ├── controllers/       # Request handlers
│   │   ├── middleware/        # Express middleware
│   │   ├── routes/            # API routes
│   │   ├── socket/            # Socket.IO handlers
│   │   ├── utils/             # Utility functions
│   │   └── server.js          # Entry point
│   ├── uploads/               # Media storage
│   ├── docker-compose.yml     # Docker configuration
│   ├── Dockerfile            # Docker image
│   └── package.json          # Dependencies
│
└── lib/                       # Flutter App
    ├── core/
    │   ├── config/            # App configuration
    │   ├── models/            # Data models
    │   ├── services/          # API & Socket services
    │   ├── theme/             # App theming
    │   └── router/            # Navigation
    ├── features/
    │   ├── auth/              # Authentication
    │   ├── home/              # Home screen
    │   ├── chat/              # Chat functionality
    │   ├── status/            # Status/Stories
    │   ├── calls/             # Voice/Video calls
    │   └── settings/          # Settings
    └── main.dart              # App entry point
```

## 🔐 Security Features

- JWT-based authentication
- Password hashing with bcrypt
- End-to-end encryption ready (Signal Protocol)
- HTTPS/WSS for production
- Rate limiting on APIs
- Input validation
- Secure token storage

## 🎨 UI/UX Features

- WhatsApp-style interface
- Gradient top bar
- Animated chat bubbles
- Rounded message cards
- Smooth transitions
- Dark/light themes
- Custom wallpapers
- Emoji picker
- Media preview
- Typing indicators
- Online status badges

## 🚦 API Endpoints

### Authentication
- `POST /api/auth/register` - Register user
- `POST /api/auth/login` - Login
- `POST /api/auth/verify-otp` - Verify OTP
- `GET /api/auth/me` - Get current user

### Chats
- `GET /api/chats` - Get all chats
- `GET /api/chats/:id/messages` - Get messages
- `POST /api/chats/send` - Send message
- `PUT /api/chats/:id/status` - Update status

### Groups
- `POST /api/groups` - Create group
- `GET /api/groups` - Get all groups
- `POST /api/groups/:id/members` - Add members

### Media
- `POST /api/media/upload` - Upload file
- `GET /api/media/:path` - Get file

### Status
- `POST /api/status` - Post status
- `GET /api/status` - Get statuses

### Calls
- `POST /api/calls/initiate` - Start call
- `POST /api/calls/:id/answer` - Answer call

## 🔌 WebSocket Events

### Client → Server
- `message:send` - Send message
- `typing:start` - Start typing
- `typing:stop` - Stop typing
- `message:read` - Mark as read

### Server → Client
- `message:receive` - New message
- `message:status` - Status update
- `typing:indicator` - Typing status
- `presence:change` - User online/offline

## 🐛 Troubleshooting

### Backend won't start
```bash
# Check MongoDB
mongosh

# Check Redis
redis-cli ping

# Check logs
docker logs zingo-backend
```

### Flutter build errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Can't connect to backend
1. Check backend is running
2. Verify API URL in `app_config.dart`
3. Check firewall settings
4. Use emulator's 10.0.2.2 instead of localhost

### WebSocket not connecting
1. Check token is valid
2. Verify WebSocket URL
3. Check CORS settings
4. Ensure backend WebSocket is running

## 📝 TODO / Future Enhancements

- [ ] Push notifications
- [ ] Message reactions
- [ ] Voice messages playback
- [ ] Video compression
- [ ] Contact sync
- [ ] Backup/Restore
- [ ] Multi-device support
- [ ] Message search
- [ ] Disappearing messages
- [ ] Polls and quizzes
- [ ] Bot API

## 🤝 Contributing

This is a self-hosted project. You can modify and use it freely.

## 📄 License

MIT License - Feel free to use for personal or commercial projects

## 📧 Support

For issues:
1. Check backend logs
2. Check Flutter console
3. Verify environment variables
4. Review API responses

## 🎯 Key Files to Configure

**Before deploying:**
1. `backend/.env` - Backend configuration
2. `lib/core/config/app_config.dart` - Frontend configuration
3. `backend/nginx.conf.example` - Nginx setup
4. `backend/coturn/turnserver.conf.example` - TURN server

## ⚡ Quick Commands

```bash
# Backend
cd backend
npm run dev                    # Start development server
docker-compose up -d           # Start with Docker
npm test                       # Run tests

# Flutter
flutter run                    # Run app
flutter build apk              # Build Android APK
flutter test                   # Run tests
flutter pub run build_runner build  # Generate code
```

## 🔗 Useful Links

- [Flutter Documentation](https://flutter.dev/docs)
- [Node.js Documentation](https://nodejs.org/docs)
- [Socket.IO Documentation](https://socket.io/docs)
- [MongoDB Documentation](https://docs.mongodb.com)
- [WebRTC Documentation](https://webrtc.org)

---

**Built with ❤️ for self-hosted communication**
