# Zingo Setup Guide

Complete step-by-step guide to set up and run the Zingo chat application.

## 📋 Requirements

- **Node.js**: v16 or higher
- **MongoDB**: v6 or higher
- **Redis**: v7 or higher
- **Flutter**: v3.0 or higher
- **Docker** (optional, but recommended)

## 🚀 Quick Start (5 Minutes)

### Option 1: Using Docker (Recommended)

```bash
# 1. Start backend services
cd backend
docker-compose up -d

# 2. Backend will be ready at http://localhost:3000

# 3. In a new terminal, start Flutter app
cd ..
flutter pub get
flutter run
```

### Option 2: Manual Setup

**Terminal 1 - MongoDB:**
```bash
mongod
```

**Terminal 2 - Redis:**
```bash
redis-server
```

**Terminal 3 - Backend:**
```bash
cd backend
npm install
cp .env.example .env
npm run dev
```

**Terminal 4 - Flutter:**
```bash
flutter pub get
flutter run
```

## 📱 Step-by-Step Flutter Setup

### 1. Install Flutter Dependencies

```bash
flutter pub get
```

This will install all required packages including:
- Riverpod (state management)
- Dio (HTTP client)
- Socket.IO client
- Hive (local storage)
- WebRTC
- And more...

### 2. Generate Model Code

The app uses `json_serializable` for model serialization. Generate the required code:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This creates `.g.dart` files for all models in `lib/core/models/`

### 3. Configure Backend URL

Edit `lib/core/config/app_config.dart`:

```dart
// For Android Emulator
static const String apiBaseUrl = 'http://10.0.2.2:3000';
static const String websocketUrl = 'ws://10.0.2.2:3000';

// For iOS Simulator
static const String apiBaseUrl = 'http://localhost:3000';
static const String websocketUrl = 'ws://localhost:3000';

// For Real Device (replace with your computer's IP)
static const String apiBaseUrl = 'http://192.168.1.100:3000';
static const String websocketUrl = 'ws://192.168.1.100:3000';
```

### 4. Run the App

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Or just run on default device
flutter run
```

## 🖥️ Backend Setup Details

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Environment

```bash
cp .env.example .env
```

Edit `.env` file:

```env
# Must change these in production
JWT_SECRET=your-super-secret-jwt-key-change-in-production
REFRESH_TOKEN_SECRET=your-refresh-token-secret
ENCRYPTION_KEY=your-32-character-encryption-key

# Database (if using Docker, these are already set)
MONGODB_URI=mongodb://localhost:27017/zingo
REDIS_HOST=localhost
REDIS_PORT=6379
```

### 3. Start Services

**With Docker:**
```bash
docker-compose up -d
```

**Without Docker:**

Start MongoDB:
```bash
# Windows
"C:\Program Files\MongoDB\Server\6.0\bin\mongod.exe"

# Linux/Mac
mongod

# Or with custom data path
mongod --dbpath /path/to/data
```

Start Redis:
```bash
# Windows (via WSL or Redis for Windows)
redis-server

# Linux/Mac
redis-server
```

Start Backend:
```bash
npm run dev
```

### 4. Verify Backend is Running

```bash
# Health check
curl http://localhost:3000/health

# Should return:
# {"success":true,"message":"Server is running","timestamp":"..."}
```

## 🧪 Testing the Setup

### 1. Create Test Users

**Option A: Using the Flutter App**
1. Open the app
2. Click "Register"
3. Fill in details
4. Check backend console for OTP code
5. Enter OTP to complete registration

**Option B: Using curl**
```bash
# Register user
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+1234567890",
    "name": "Alice",
    "password": "password123"
  }'

# Check backend console for OTP (e.g., 123456)

# Verify OTP
curl -X POST http://localhost:3000/api/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d '{
    "identifier": "+1234567890",
    "code": "123456"
  }'

# Response will include access token
```

### 2. Test Real-Time Messaging

1. Run app on two devices/emulators
2. Login with different users on each
3. Search for the other user
4. Start a chat
5. Send messages - they should appear instantly on both devices

### 3. Verify WebSocket Connection

Check backend logs for:
```
🟢 Socket connected
User connected: <user-id>
```

Check Flutter console for:
```
Socket connected
```

## 🐛 Common Issues & Solutions

### Issue: "Target of URI hasn't been generated"

**Solution:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: "Cannot connect to backend"

**Solutions:**
1. Check backend is running: `curl http://localhost:3000/health`
2. For Android emulator, use `10.0.2.2` instead of `localhost`
3. For real device, use your computer's IP address
4. Check firewall isn't blocking port 3000

### Issue: "MongoDB connection failed"

**Solutions:**
1. Check MongoDB is running: `mongosh`
2. Check MongoDB URI in `.env`
3. Ensure MongoDB port 27017 is not blocked

### Issue: "Redis connection failed"

**Solutions:**
1. Check Redis is running: `redis-cli ping` (should return "PONG")
2. Check Redis host/port in `.env`
3. Backend will work without Redis (it's optional for caching)

### Issue: "OTP not appearing"

**Solution:**
Check backend console output. OTPs are printed to console in development mode:
```
📱 OTP for +1234567890: 123456
```

### Issue: "WebSocket not connecting"

**Solutions:**
1. Check token is valid (login again)
2. Verify WebSocket URL matches API URL
3. Check CORS settings in backend `.env`
4. Ensure Socket.IO is initialized in backend

### Issue: "Flutter packages version conflict"

**Solution:**
```bash
flutter clean
flutter pub get
```

### Issue: "Build runner fails"

**Solution:**
```bash
flutter clean
rm -rf .dart_tool
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📱 Running on Different Platforms

### Android Emulator
```bash
flutter run
```
Backend URL: `http://10.0.2.2:3000`

### iOS Simulator
```bash
flutter run
```
Backend URL: `http://localhost:3000`

### Physical Android Device
```bash
# Enable USB debugging on device
adb devices
flutter run
```
Backend URL: `http://YOUR_COMPUTER_IP:3000`

### Physical iOS Device
```bash
# Requires Apple Developer account
flutter run
```
Backend URL: `http://YOUR_COMPUTER_IP:3000`

## 🔒 Security Setup (Production)

### 1. Change Default Secrets

In `backend/.env`:
```env
# Generate strong random strings (32+ characters)
JWT_SECRET=<use random string generator>
REFRESH_TOKEN_SECRET=<use random string generator>
ENCRYPTION_KEY=<exactly 32 characters>
```

### 2. Setup SSL Certificates

```bash
# Using Let's Encrypt
sudo certbot certonly --standalone -d api.yourdomain.com
```

### 3. Update URLs

In `lib/core/config/app_config.dart`:
```dart
static const String apiBaseUrl = 'https://api.yourdomain.com';
static const String websocketUrl = 'wss://api.yourdomain.com';
```

## 📊 Monitoring

### Check Backend Logs
```bash
# Docker
docker logs -f zingo-backend

# Local
# Logs are output to console
```

### Check Database
```bash
# MongoDB
mongosh
use zingo
db.users.find()

# Redis
redis-cli
KEYS *
```

### App Debugging
```bash
# Flutter logs
flutter logs

# Verbose mode
flutter run -v
```

## 🔄 Development Workflow

### Backend Changes
```bash
# Backend auto-restarts with nodemon
# Just save your changes

# Or manually restart
npm run dev
```

### Flutter Changes
```bash
# Hot reload - press 'r' in terminal
# Hot restart - press 'R' in terminal

# Or rebuild
flutter run
```

### Model Changes
```bash
# After changing any model file
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📦 Building for Production

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (for Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS
```bash
flutter build ios --release
# Then archive in Xcode
```

## 🚀 Deployment Checklist

- [ ] Change all secrets in backend `.env`
- [ ] Setup SSL certificates
- [ ] Update API URLs in Flutter app
- [ ] Configure CORS properly
- [ ] Setup database backups
- [ ] Setup Nginx reverse proxy
- [ ] Configure TURN/STUN server
- [ ] Enable production logging
- [ ] Setup monitoring
- [ ] Test on real devices

## 📞 Support

If you encounter issues:

1. **Check logs** - Backend and Flutter console
2. **Verify environment** - All services running
3. **Test APIs** - Use curl to test endpoints
4. **Check configuration** - URLs, ports, secrets
5. **Review documentation** - README.md and DEPLOYMENT.md

## 🎯 Next Steps

After setup:

1. **Customize UI** - Update colors, themes in `lib/core/theme/`
2. **Add features** - Implement additional functionality
3. **Configure encryption** - Setup Signal Protocol keys
4. **Setup push notifications** - Add FCM/APNS
5. **Deploy to production** - Follow DEPLOYMENT.md guide

---

**Happy coding! 🚀**
