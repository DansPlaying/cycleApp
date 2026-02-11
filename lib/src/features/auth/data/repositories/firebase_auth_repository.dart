import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cycleapp/src/core/depedency_injection/dependency_injection.dart';
import 'package:cycleapp/src/data/models/user_model.dart';
import 'package:cycleapp/src/data/repositories/user_repository.dart';
import 'package:cycleapp/src/features/auth/data/repositories/auth_repository.dart';

/// Firebase implementation of IAuthRepository
class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  Future<void>? _googleSignInInit;
  IUserRepository? _userRepository;

  FirebaseAuthRepository(FirebaseAuth auth) : _auth = auth;

  IUserRepository get _userRepo {
    _userRepository ??= sl<IUserRepository>();
    return _userRepository!;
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
    } catch (e) {
      return AuthResult(error: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();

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

  Future<void> _ensureGoogleSignInInitialized() {
    return _googleSignInInit ??= _googleSignIn.initialize();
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
      default:
        return 'Error de autenticación: $code';
    }
  }
}
