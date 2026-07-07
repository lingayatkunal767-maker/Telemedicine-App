import 'package:flutter/material.dart';

/// Mock Video call page to replace heavy ZegoCloud UI
class VideoCallPage extends StatelessWidget {
  final String callID;
  final String userName;
  final bool isVideoCall;

  const VideoCallPage({
    super.key,
    required this.callID,
    required this.userName,
    this.isVideoCall = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A2E35),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, size: 80, color: Colors.white54),
            ),
            const SizedBox(height: 30),
            Text(
              isVideoCall ? 'Video Call with $userName' : 'Voice Call with $userName',
              style: const TextStyle(
                  color: Colors.white, 
                  fontSize: 22, 
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Call ID: $callID',
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
              ),
              child: const Text(
                'Video calling SDK has been removed to improve app build & launch speed. You can add your preferred lightweight backend later.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.redAccent, fontSize: 14),
              ),
            ),
            const Spacer(),
            // End call button
            Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.call_end, color: Colors.white, size: 35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
