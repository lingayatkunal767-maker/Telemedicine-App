import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import '../config/env.dart';

/// Video call page using ZegoCloud prebuilt UI kit
class VideoCallPage extends StatelessWidget {
  final String callID;
  final String userName;
  final bool isVideoCall;

  const VideoCallPage({
    Key? key,
    required this.callID,
    required this.userName,
    this.isVideoCall = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Generate unique user ID from username
    final userID = userName.hashCode.abs().toString();

    return SafeArea(
      child: ZegoUIKitPrebuiltCall(
        appID: int.parse(Env.zegocloudAppId),
        appSign: Env.zegocloudAppSign, // Use AppSign from console
        userID: userID,
        userName: userName,
        callID: callID,
        config: isVideoCall
            ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
            : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall(),
      ),
    );
  }
}
