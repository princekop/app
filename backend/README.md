# Zingo Backend - Self-Hosted Chat Server

A complete WhatsApp-like chat backend with real-time messaging, WebRTC signaling, and media handling.

## Features

- 🔐 JWT-based authentication with OTP verification
- 💬 Real-time 1-to-1 and group chat
- 📊 Message status tracking (sent, delivered, seen)
- 📁 Media upload/download with compression
- 🎥 WebRTC signaling for voice/video calls
- 👥 Presence management (online/offline)
- ⚡ Redis caching for performance
- 🔒 Signal Protocol key management
- 📝 Status/stories with 24-hour lifespan
- 🐳 Docker-ready with docker-compose

## Prerequisites

- Node.js 16+ 
- MongoDB or PostgreSQL
- Redis
- (Optional) Coturn server for TURN/STUN

## Quick Start

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment

```bash
cp .env.example .env
# Edit .env with your configuration
```

### 3. Run with Docker (Recommended)

```bash
docker-compose up -d
```

### 4. Run Locally

```bash
# Start MongoDB and Redis first
npm run dev
```

The server will start on `http://localhost:3000`

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login with phone/email
- `POST /api/auth/verify-otp` - Verify OTP
- `POST /api/auth/refresh` - Refresh JWT token
- `GET /api/auth/me` - Get current user

### Users
- `GET /api/users/search` - Search users
- `GET /api/users/:id` - Get user profile
- `PUT /api/users/profile` - Update profile
- `PUT /api/users/status` - Update online status

### Chats
- `GET /api/chats` - Get all chats
- `GET /api/chats/:id/messages` - Get chat messages
- `POST /api/chats/send` - Send message
- `PUT /api/chats/:id/status` - Update message status
- `DELETE /api/chats/:id` - Delete chat

### Groups
- `POST /api/groups` - Create group
- `GET /api/groups` - Get all groups
- `GET /api/groups/:id` - Get group details
- `POST /api/groups/:id/members` - Add member
- `DELETE /api/groups/:id/members/:userId` - Remove member
- `PUT /api/groups/:id` - Update group info

### Media
- `POST /api/media/upload` - Upload media file
- `GET /api/media/:id` - Download media file
- `DELETE /api/media/:id` - Delete media

### Status/Stories
- `POST /api/status` - Post status
- `GET /api/status` - Get contacts' statuses
- `DELETE /api/status/:id` - Delete status

### WebRTC
- `POST /api/calls/initiate` - Initiate call
- `POST /api/calls/:id/answer` - Answer call
- `POST /api/calls/:id/end` - End call

## WebSocket Events

### Client to Server
- `connect` - Connect to server
- `message:send` - Send message
- `typing:start` - Start typing indicator
- `typing:stop` - Stop typing indicator
- `message:read` - Mark message as read
- `presence:update` - Update presence status

### Server to Client
- `message:receive` - Receive new message
- `message:status` - Message status update
- `typing:indicator` - Typing indicator
- `presence:change` - User presence change
- `call:incoming` - Incoming call signal
- `call:answer` - Call answered signal
- `call:ice-candidate` - ICE candidate exchange

## Deployment to VPS

### 1. Prepare VPS (Ubuntu)

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker and Docker Compose
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo apt install docker-compose -y
```

### 2. Clone and Configure

```bash
git clone <your-repo>
cd backend
cp .env.example .env
# Edit .env with production values
```

### 3. Deploy with Docker

```bash
docker-compose -f docker-compose.prod.yml up -d
```

### 4. Setup Nginx with SSL

See `nginx.conf.example` for configuration

### 5. Setup Coturn (TURN/STUN Server)

See `coturn/turnserver.conf.example`

## Project Structure

```
backend/
├── src/
│   ├── config/          # Configuration files
│   ├── models/          # Database models
│   ├── controllers/     # Request handlers
│   ├── services/        # Business logic
│   ├── middleware/      # Express middleware
│   ├── routes/          # API routes
│   ├── socket/          # Socket.IO handlers
│   ├── utils/           # Utility functions
│   └── server.js        # Entry point
├── uploads/             # Media storage
├── docker-compose.yml   # Docker configuration
├── Dockerfile          # Docker image
└── .env                # Environment variables
```

## Testing

```bash
# Run tests
npm test

# Test with sample data
npm run seed
```

## Security Notes

- Change all default secrets in production
- Use HTTPS/WSS in production
- Implement rate limiting
- Regular security updates
- Backup database regularly
- Use strong JWT secrets

## License

MIT
