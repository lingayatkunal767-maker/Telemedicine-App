import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '657145743443-nqhldlt1k4jvjjb7iq6npnb7i9djsa4e.apps.googleusercontent.com',
  );

  // ── Current user ────────────────────────────────────────────────
  static User? get currentUser => _auth.currentUser;

  // ── Email + Password Sign Up ─────────────────────────────────────
  static Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(displayName);
    return cred;
  }

  // ── Email + Password Sign In ─────────────────────────────────────
  static Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // ── Google Sign In ───────────────────────────────────────────────
  static Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user cancelled

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return await _auth.signInWithCredential(credential);
  }

  // ── Phone OTP: send ────────────────────────────────────────────
  static Future<void> sendOtp({
    required String phoneNumber,
    int? resendToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String error) onError,
    void Function(PhoneAuthCredential credential)? onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: resendToken,
      verificationCompleted: (credential) {
        onAutoVerified?.call(credential);
      },
      verificationFailed: (e) => onError(e.message ?? e.code),
      codeSent: (verificationId, token) => onCodeSent(verificationId, token),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  // ── Phone OTP: complete sign-up ──────────────────────────────────
  static Future<UserCredential> signUpWithPhone({
    required PhoneAuthCredential credential,
    required String displayName,
  }) async {
    final userCredential = await _auth.signInWithCredential(credential);
    await userCredential.user?.updateDisplayName(displayName);
    return userCredential;
  }

  // ── Sign Out ─────────────────────────────────────────────────────
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
