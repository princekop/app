/// Application configuration
class AppConfig {
  // API Configuration
  // Using computer's local IP for physical device connection
  static const String apiBaseUrl = 'http://192.168.1.33:3000';
  static const String websocketUrl = 'ws://192.168.1.33:3000';
  static const String mediaBaseUrl = 'http://192.168.1.33:3000/media';
  
  // Production URLs (change when deploying to VPS)
  // static const String apiBaseUrl = 'https://api.localserver.test';
  // static const String websocketUrl = 'wss://api.localserver.test';
  // static const String mediaBaseUrl = 'https://media.localserver.test';
  
  // WebRTC Configuration
  static const String turnServerUrl = 'turn:turn.localserver.test:3478';
  static const String stunServerUrl = 'stun:turn.localserver.test:3478';
  static const String turnUsername = 'zingouser';
  static const String turnPassword = 'zingopass';
  
  // API Endpoints
  static const String authEndpoint = '/api/auth';
  static const String usersEndpoint = '/api/users';
  static const String chatsEndpoint = '/api/chats';
  static const String groupsEndpoint = '/api/groups';
  static const String mediaEndpoint = '/api/media';
  static const String statusEndpoint = '/api/status';
  static const String callsEndpoint = '/api/calls';
  
  // App Settings
  static const int messagePageSize = 50;
  static const int maxImageSize = 10 * 1024 * 1024; // 10MB
  static const int maxVideoSize = 100 * 1024 * 1024; // 100MB
  static const int maxAudioDuration = 300; // 5 minutes
  static const int typingIndicatorTimeout = 3000; // 3 seconds
  static const int statusLifetime = 24; // hours
  
  // Theme Colors
  static const int primaryColorValue = 0xFF128C7E; // WhatsApp green
  static const int accentColorValue = 0xFF25D366; // WhatsApp light green
  static const int darkPrimaryColorValue = 0xFF075E54;
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String wallpaperKey = 'wallpaper';
  
  // ICE Servers for WebRTC
  static Map<String, dynamic> get iceServers => {
    'iceServers': [
      {'urls': stunServerUrl},
      {
        'urls': turnServerUrl,
        'username': turnUsername,
        'credential': turnPassword,
      },
    ],
  };
}
