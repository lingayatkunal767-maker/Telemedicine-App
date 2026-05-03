import 'package:flutter/material.dart';

enum CallState { idle, connected, recording, processing, ended }

class CallControls extends StatelessWidget {
  final CallState state;
  final VoidCallback onMicPress;
  final VoidCallback onMicRelease;
  final VoidCallback onEndCall;
  final Animation<double> recCtrlValue;

  const CallControls({
    super.key,
    required this.state,
    required this.onMicPress,
    required this.onMicRelease,
    required this.onEndCall,
    required this.recCtrlValue,
  });

  @override
  Widget build(BuildContext context) {
    final isRecording = state == CallState.recording;
    final isProcessing = state == CallState.processing;
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Extra action: Mute or Camera (just visual for now)
            _buildSmallButton(Icons.volume_up_rounded, Colors.grey[700]!, () {}),

            // Mic Button (Main Action)
            GestureDetector(
              onTapDown: isProcessing ? null : (_) => onMicPress(),
              onTapUp: isProcessing ? null : (_) => onMicRelease(),
              onTapCancel: isProcessing ? null : () => onMicRelease(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isRecording ? 86 : 76,
                height: isRecording ? 86 : 76,
                decoration: BoxDecoration(
                  color: isRecording 
                    ? const Color(0xFFFF3B30).withOpacity(0.1) 
                    : const Color(0xFF1ABC9C),
                  shape: BoxShape.circle,
                  boxShadow: [
                    if (!isRecording && !isProcessing)
                      BoxShadow(
                        color: const Color(0xFF1ABC9C).withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                  ],
                  border: isRecording 
                    ? Border.all(color: const Color(0xFFFF3B30), width: 3)
                    : null,
                ),
                child: Center(
                  child: isProcessing
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : Icon(
                          isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                          color: isRecording ? const Color(0xFFFF3B30) : Colors.white,
                          size: 34,
                        ),
                ),
              ),
            ),

            // End Call Button
            _buildSmallButton(
              Icons.call_end_rounded,
              const Color(0xFFFF3B30),
              onEndCall,
              bgColor: const Color(0xFFFF3B30).withOpacity(0.1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallButton(
    IconData icon,
    Color color,
    VoidCallback onTap, {
    Color? bgColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: bgColor ?? Colors.grey[100],
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}
