import 'dart:math';
import 'package:flutter/material.dart';

class AvatarPulse extends StatelessWidget {
  final bool isSpeaking;
  final Animation<double> p1;
  final Animation<double> p2;
  final Animation<double> p3;

  const AvatarPulse({
    super.key,
    required this.isSpeaking,
    required this.p1,
    required this.p2,
    required this.p3,
  });

  @override
  Widget build(BuildContext context) {
    final size = min(MediaQuery.of(context).size.width * 0.45, 180.0);
    final isWebSmall = MediaQuery.of(context).size.height < 600;

    return Center(
      child: Transform.scale(
        scale: isWebSmall ? 0.75 : 1.0,
        child: SizedBox(
          width: size * 1.8,
          height: size * 1.8,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer rings
              if (isSpeaking) ...[
                _buildRing(size, p3.value, 0.04),
                _buildRing(size, p2.value, 0.08),
                _buildRing(size, p1.value, 0.15),
              ],
              
              // Core Avatar
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1ABC9C).withOpacity(0.15),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: const Color(0xFF1ABC9C).withOpacity(0.1),
                    width: 4,
                  ),
                ),
                alignment: Alignment.center,
                child: isSpeaking
                    ? _buildVoiceWaveform()
                    : const Icon(
                        Icons.health_and_safety_rounded,
                        size: 60,
                        color: Color(0xFF1ABC9C),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRing(double baseSize, double scale, double opacity) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: baseSize,
        height: baseSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1ABC9C).withOpacity(opacity),
        ),
      ),
    );
  }

  Widget _buildVoiceWaveform() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        5,
        (i) => TweenAnimationBuilder<double>(
          tween: Tween(
            begin: 10.0,
            end: 10.0 + Random().nextDouble() * 30.0,
          ),
          duration: Duration(milliseconds: 300 + (i * 100)),
          curve: Curves.easeInOut,
          builder: (context, val, child) {
            return Container(
              width: 6,
              height: val,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF1ABC9C),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          },
          onEnd: () {
            // This forces continuous rebuilding for visual flair if needed,
            // though in practice a proper animation controller is better.
          },
        ),
      ),
    );
  }
}
