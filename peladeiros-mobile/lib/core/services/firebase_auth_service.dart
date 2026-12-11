import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

class PhoneVerificationChallenge {
  const PhoneVerificationChallenge({
    required this.verificationId,
    this.resendToken,
  });

  final String verificationId;
  final int? resendToken;
}

class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _auth = auth;

  final FirebaseAuth? _auth;

  FirebaseAuth get _instance => _auth ?? FirebaseAuth.instance;

  Future<PhoneVerificationChallenge> requestSmsCode({
    required String phoneNumberE164,
    int? forceResendingToken,
  }) async {
    final completer = Completer<PhoneVerificationChallenge>();

    await _instance.verifyPhoneNumber(
      phoneNumber: phoneNumberE164,
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        // Auto-verification on Android when supported
        await _instance.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) {
          final details = '${e.code} ${e.message ?? ''}'.toLowerCase();
          final message = switch (true) {
            _
                when details.contains('billing') &&
                    (details.contains('enabled') ||
                        details.contains('blaze')) =>
              'O envio de SMS está bloqueado no Firebase. Ativa a faturação do projeto no plano Blaze e confirma que a autenticação por telefone está ativada.',
            _ when details.contains('invalid-phone-number') =>
              'O número de telefone introduzido não é válido.',
            _ when details.contains('too-many-requests') =>
              'Demasiadas tentativas. Aguarda alguns minutos antes de tentar novamente.',
            _ when details.contains('operation-not-allowed') =>
              'A autenticação por telefone não está ativada neste projeto Firebase.',
            _ when details.contains('app-not-authorized') =>
              'Este aplicativo não está autorizado no Firebase. Confirma o SHA-1/SHA-256 e o pacote da aplicação.',
            _ => e.message ?? 'Não foi possível enviar o código SMS.',
          };
          completer.completeError(
            Exception(message),
          );
        }
      },
      codeSent: (verificationId, resendToken) {
        if (!completer.isCompleted) {
          completer.complete(
            PhoneVerificationChallenge(
              verificationId: verificationId,
              resendToken: resendToken,
            ),
          );
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    );

    return completer.future;
  }

  Future<String> verifySmsCodeAndGetIdToken({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final userCredential = await _instance.signInWithCredential(credential);
    final idToken = await userCredential.user?.getIdToken(true);
    if (idToken == null || idToken.isEmpty) {
      throw Exception(
          'Não foi possível obter o token de verificação Firebase.');
    }
    return idToken;
  }

  Future<void> signOut() => _instance.signOut();
}
