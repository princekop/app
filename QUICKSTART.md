# 🚀 Zingo Quick Start Guide

Get up and running in 5 minutes!

## ⚡ Fastest Way to Start

### Prerequisites Check
```bash
node --version    # Should be 16+
flutter --version # Should be 3.0+
docker --version  # Optional but recommended
```

### 1️⃣ Start Backend (Choose One)

**Option A: Docker (Easiest)**
```bash
cd backend
docker-compose up -d
```

**Option B: Local**
```bash
# Terminal 1 - MongoDB
mongod

# Terminal 2 - Redis  
redis-server

# Terminal 3 - Backend
cd backend
npm install
cp .env.example .env
npm run dev
```

✅ Backend ready at: http://localhost:3000

### 2️⃣ Start Flutter App

```bash
# Install dependencies
flutter pub get

# Generate model files
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run
```

### 3️⃣ Test the App

1. **Register First User:**
   - Open app
   - Click "Register"
   - Enter: Name, Phone (+1234567890), Password
   - Check backend console for OTP code
   - Enter OTP

2. **Register Second User:**
   - Open app on another device/emulator
   - Repeat registration with different phone (+0987654321)

3. **Start Chatting:**
   - Search for the other user
   - Start conversation
   - Send messages in real-time!

## 🎯 What You Get

### ✅ Backend Features
- REST API on port 3000
- WebSocket for real-time messaging
- MongoDB database
- Redis caching
- Media upload/download
- JWT authentication
- OTP verification (console output)

### ✅ Flutter App Features
- Authentication (login/register/OTP)
- Real-time chat
- Message status (sent/delivered/read)
- Online/offline status
- Group chat capability
- Media sharing
- Voice/video call UI
- Dark/light themes
- WhatsApp-style interface

## 📂 Project Structure
```
zingo/
├── backend/          # Node.js server
│   ├── src/          # Source code
│   └── uploads/      # Media files
└── lib/              # Flutter app
    ├── core/         # Core functionality
    └── features/     # App features
```

## 🔧 Important Files

### Backend Configuration
- `backend/.env` - Environment variables
- `backend/src/server.js` - Main server file
- `backend/docker-compose.yml` - Docker setup

### Flutter Configuration
- `lib/core/config/app_config.dart` - API URLs
- `lib/main.dart` - App entry point
- `pubspec.yaml` - Dependencies

## 🌐 API Endpoints

Base URL: http://localhost:3000

### Key Endpoints
- `POST /api/auth/register` - Register user
- `POST /api/auth/login` - Login
- `POST /api/auth/verify-otp` - Verify OTP
- `GET /api/chats` - Get chats
- `POST /api/chats/send` - Send message
- `POST /api/media/upload` - Upload media

### Test with curl
```bash
# Health check
curl http://localhost:3000/health

# Register user
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phone":"+1234567890","name":"Alice","password":"password123"}'
```

## 🐛 Troubleshooting

### Backend Issues

**Port already in use:**
```bash
# Change PORT in .env
PORT=3001
```

**MongoDB connection failed:**
```bash
# Check MongoDB is running
mongosh
```

**OTP not showing:**
- Check backend console output
- OTPs are printed to console in dev mode

### Flutter Issues

**Can't connect to backend:**
```dart
// For Android Emulator, use in app_config.dart:
static const String apiBaseUrl = 'http://10.0.2.2:3000';

// For real device, use your computer's IP:
static const String apiBaseUrl = 'http://192.168.1.100:3000';
```

**Build errors:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

**Generated files missing:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📱 Running on Devices

### Android Emulator
```bash
flutter run
# Use: http://10.0.2.2:3000
```

### iOS Simulator
```bash
flutter run
# Use: http://localhost:3000
```

### Physical Device
```bash
# 1. Connect device via USB
# 2. Enable USB debugging
# 3. Find your computer's IP:
ipconfig  # Windows
ifconfig  # Mac/Linux

# 4. Update app_config.dart with your IP
# 5. Run: flutter run
```

## 🎨 Customization

### Change App Name
Edit `pubspec.yaml`:
```yaml
name: your_app_name
description: "Your app description"
```

### Change Colors
Edit `lib/core/theme/app_theme.dart`:
```dart
static const Color primaryColor = Color(0xFF128C7E);
static const Color accentColor = Color(0xFF25D366);
```

### Change API URL
Edit `lib/core/config/app_config.dart`:
```dart
static const String apiBaseUrl = 'http://your-server:3000';
```

## 📦 Building Release

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### iOS
```bash
flutter build ios --release
# Then archive in Xcode
```

## 🚀 Deploy to VPS

See `backend/DEPLOYMENT.md` for complete guide.

**Quick steps:**
```bash
# 1. On VPS
git clone <repo>
cd backend
cp .env.example .env
# Edit .env with production values

# 2. Run with Docker
docker-compose -f docker-compose.prod.yml up -d

# 3. Setup Nginx + SSL
# Follow DEPLOYMENT.md

# 4. Update Flutter app URLs
# Rebuild and distribute app
```

## 📚 Full Documentation

- **README.md** - Complete feature list and overview
- **SETUP.md** - Detailed setup instructions
- **backend/README.md** - Backend documentation
- **backend/DEPLOYMENT.md** - VPS deployment guide

## 🎯 Next Steps

1. ✅ Get basic app running (you are here!)
2. 🎨 Customize UI and branding
3. 🔒 Setup production secrets
4. 🌐 Deploy to your VPS
5. 📱 Build and distribute app
6. ✨ Add your own features!

## 💡 Tips

- **OTPs in console**: Check backend console for OTP codes during development
- **Multiple devices**: Use different emulators or physical devices to test chat
- **Hot reload**: Press 'r' in Flutter terminal for hot reload
- **Backend logs**: Watch for connection and message events
- **Docker**: Easiest way to run backend with all dependencies

## 📞 Common Commands

```bash
# Backend
cd backend
npm run dev              # Start development server
docker-compose up -d     # Start with Docker
docker logs -f zingo-backend  # View logs

# Flutter
flutter run              # Run app
flutter clean            # Clean build
flutter pub get          # Install dependencies
flutter build apk        # Build Android APK

# Database
mongosh                  # MongoDB shell
redis-cli ping           # Test Redis
```

## ✅ Success Checklist

- [ ] Backend starts without errors
- [ ] Can access http://localhost:3000/health
- [ ] Flutter app builds and runs
- [ ] Can register and login
- [ ] Can see OTP in backend console
- [ ] Two users can chat in real-time
- [ ] Messages show delivery status
- [ ] Can see online/offline status

---

**🎉 You're ready to build your WhatsApp clone!**

For detailed information, see README.md and SETUP.md.
