import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cycleapp/firebase_options.dart';
import 'package:cycleapp/src/core/config/auth_link_config.dart';
import 'package:cycleapp/src/core/depedency_injection/dependency_injection.dart';
import 'package:cycleapp/src/data/models/user_model.dart';
import 'package:cycleapp/src/data/repositories/user_repository.dart';
import 'package:cycleapp/src/features/auth/data/repositories/auth_repository.dart';
import 'package:cycleapp/src/features/auth/data/repositories/email_link_storage.dart';

/// Firebase implementation of IAuthRepository
class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  Future<void>? _googleSignInInit;
  IUserRepository? _userRepository;
  EmailLinkStorage? _emailLinkStorage;

  FirebaseAuthRepository(FirebaseAuth auth) : _auth = auth;

  IUserRepository get _userRepo {
    _userRepository ??= sl<IUserRepository>();
    return _userRepository!;
  }

  EmailLinkStorage get _emailStorage {
    _emailLinkStorage ??= sl<EmailLinkStorage>();
    return _emailLinkStorage!;
  }

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final userData = await _userRepo.getUser(credential.user!.uid);
        final requiresOnboarding =
            userData == null || !userData.onboardingCompleted;

        return AuthResult(
          user: credential.user,
          requiresOnboarding: requiresOnboarding,
        );
      }

      return AuthResult(error: 'No se pudo iniciar sesión');
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: _mapFirebaseError(e.code));
    } on FirebaseException catch (e) {
      return AuthResult(error: _mapFirestoreError(e));
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<AuthResult> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        if (displayName != null && displayName.isNotEmpty) {
          await credential.user!.updateDisplayName(displayName);
          await credential.user!.reload();
        }

        final newUser = UserModel.fromFirebaseUser(
          uid: credential.user!.uid,
          email: credential.user!.email,
          displayName: displayName ?? credential.user!.displayName,
          photoUrl: credential.user!.photoURL,
        );
        await _userRepo.createUser(newUser);

        return AuthResult(
          user: _auth.currentUser,
          requiresOnboarding: true,
        );
      }

      return AuthResult(error: 'No se pudo crear la cuenta');
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: _mapFirebaseError(e.code));
    } on FirebaseException catch (e) {
      return AuthResult(error: _mapFirestoreError(e));
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final clientId = options.iosClientId;
        if (clientId == null || clientId.isEmpty) {
          return AuthResult(
            error:
                'Google Sign-In no está configurado. Habilita Google en Firebase '
                'Authentication y vuelve a generar la configuración iOS.',
          );
        }
        await _ensureGoogleSignInInitialized(clientId: clientId);
      } else {
        await _ensureGoogleSignInInitialized();
      }

      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        return AuthResult(error: 'No se pudo obtener el token de Google');
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        var userData = await _userRepo.getUser(userCredential.user!.uid);
        bool requiresOnboarding = false;

        if (userData == null) {
          final newUser = UserModel.fromFirebaseUser(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email,
            displayName: userCredential.user!.displayName,
            photoUrl: userCredential.user!.photoURL,
          );
          await _userRepo.createUser(newUser);
          requiresOnboarding = true;
        } else {
          requiresOnboarding = !userData.onboardingCompleted;
        }

        return AuthResult(
          user: userCredential.user,
          requiresOnboarding: requiresOnboarding,
        );
      }

      return AuthResult(error: 'No se pudo iniciar sesión con Google');
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: _mapFirebaseError(e.code));
    } on FirebaseException catch (e) {
      return AuthResult(error: _mapFirestoreError(e));
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<String?> sendSignInLinkToEmail({required String email}) async {
    try {
      final settings = ActionCodeSettings(
        url: AuthLinkConfig.emailSignInUrl,
        handleCodeInApp: true,
        iOSBundleId: AuthLinkConfig.iosBundleId,
        androidPackageName: AuthLinkConfig.androidPackageName,
        androidInstallApp: AuthLinkConfig.androidInstallApp,
        androidMinimumVersion: AuthLinkConfig.androidMinimumVersion,
        linkDomain: AuthLinkConfig.linkDomain,
      );

      await _auth.sendSignInLinkToEmail(
        email: email,
        actionCodeSettings: settings,
      );
      await _emailStorage.saveEmail(email);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseError(e.code);
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  @override
  Future<AuthResult> signInWithEmailLink({
    required String email,
    required String link,
  }) async {
    try {
      if (!_auth.isSignInWithEmailLink(link)) {
        return AuthResult(error: 'El enlace no es válido para iniciar sesión');
      }

      final signInEmail = email.isNotEmpty ? email : await _emailStorage.readEmail();
      if (signInEmail == null || signInEmail.isEmpty) {
        return AuthResult(
          error: 'Necesitamos el correo con el que solicitaste el enlace.',
        );
      }

      final credential = await _auth.signInWithEmailLink(
        email: signInEmail,
        emailLink: link,
      );

      await _emailStorage.clear();

      if (credential.user != null) {
        var userData = await _userRepo.getUser(credential.user!.uid);
        bool requiresOnboarding = false;

        if (userData == null) {
          final newUser = UserModel.fromFirebaseUser(
            uid: credential.user!.uid,
            email: credential.user!.email,
            displayName: credential.user!.displayName,
            photoUrl: credential.user!.photoURL,
          );
          await _userRepo.createUser(newUser);
          requiresOnboarding = true;
        } else {
          requiresOnboarding = !userData.onboardingCompleted;
        }

        return AuthResult(
          user: credential.user,
          requiresOnboarding: requiresOnboarding,
        );
      }

      return AuthResult(error: 'No se pudo iniciar sesión con el enlace');
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: _mapFirebaseError(e.code));
    } on FirebaseException catch (e) {
      return AuthResult(error: _mapFirestoreError(e));
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult(user: null);
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: _mapFirebaseError(e.code));
    } on FirebaseException catch (e) {
      return AuthResult(error: _mapFirestoreError(e));
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore Google sign-out errors
    }
    await _auth.signOut();
  }

  Future<void> _ensureGoogleSignInInitialized({String? clientId}) {
    return _googleSignInInit ??= _googleSignIn.initialize(
      clientId: clientId,
    );
  }

  @override
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    if (displayName != null) {
      await user.updateDisplayName(displayName);
    }
    if (photoUrl != null) {
      await user.updatePhotoURL(photoUrl);
    }
    await user.reload();
  }

  @override
  Future<AuthResult> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult(error: 'No hay usuario autenticado');
      }

      await _userRepo.deleteUser(user.uid);
      await user.delete();

      return AuthResult(user: null);
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: _mapFirebaseError(e.code));
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe una cuenta con este correo';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este correo';
      case 'invalid-email':
        return 'El correo electrónico no es válido';
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'operation-not-allowed':
        return 'Esta operación no está permitida';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      case 'network-request-failed':
        return 'Error de conexión. Verifica tu internet';
      case 'requires-recent-login':
        return 'Por seguridad, vuelve a iniciar sesión';
      case 'internal-error':
        return 'Error interno de Firebase. Verifica la configuración de '
            'Authentication y vuelve a intentar.';
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Credenciales inválidas. Revisa tu correo y contraseña.';
      case 'invalid-action-code':
        return 'El enlace ya no es válido. Solicita uno nuevo.';
      case 'expired-action-code':
        return 'El enlace expiró. Solicita uno nuevo.';
      case 'missing-email':
        return 'Ingresa tu correo electrónico.';
      default:
        return 'Error de autenticación: $code';
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return 'El servicio de datos no está disponible. Intenta de nuevo.';
      case 'deadline-exceeded':
        return 'La conexión tardó demasiado. Verifica tu internet y reintenta.';
      case 'permission-denied':
        return 'Permiso denegado. Revisa las reglas de Firestore.';
      case 'unauthenticated':
        return 'Tu sesión expiró. Inicia sesión nuevamente.';
      default:
        return 'Error de datos: ${e.message ?? e.code}';
    }
  }
}
