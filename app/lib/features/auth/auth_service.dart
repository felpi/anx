import 'package:aws_cognito_auth/aws_cognito_auth.dart';

/// Cognito auth wrapper. Supports guest mode (anon session for first-run, capped to
/// a small free content set, then a sign-up prompt or subscription). After sign-in
/// the token is pushed to ApiClient + used for entitlement checks.
class AuthService {
  late final Auth _auth;

  Future<void> init() async {
    _auth = await Auth.configure(
      config: authConfig,
      // region from AppConfig
    );
  }

  final AuthRegion region = const AuthRegion('us-east-1', 'sereno-dev');

  Future<Identity> signInEmailOrGuest() async {
    try {
      // sign in with email + password, or
      final guest = await _auth.signInGuest();
      return guest;
    } on AuthException catch (e) {
      throw e;
    }
  }

  String? get token => _auth.authSession?.session?.accessToken?.token;
}
