import 'package:flutter/material.dart';

class CallScreen extends StatelessWidget {
  final String callId;
  final bool isVideo;

  const CallScreen({super.key, required this.callId, required this.isVideo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isVideo ? 'Video Call' : 'Audio Call',
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
              const SizedBox(height: 16),
              Text(
                'Call ID: $callId',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                ),
                child: const Icon(Icons.call_end, size: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
