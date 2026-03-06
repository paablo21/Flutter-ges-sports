import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/firebase_options.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<UserCredential> signUp(
    String email,
    String password,
    String nombre,
    String rol,
  ) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(cred.user!.uid)
        .set({'email': email.trim(), 'nombre': nombre.trim(), 'rol': rol});

    return cred;
  }

  // 👇 Crea un usuario en Firebase Auth sin cerrar la sesión del admin
  // Devuelve el uid del nuevo usuario, o lanza una excepción con el mensaje de error
  Future<String> crearUsuario(String email, String password) async {
    FirebaseApp appSecundaria;
    try {
      appSecundaria = Firebase.app('secundaria');
    } catch (_) {
      appSecundaria = await Firebase.initializeApp(
        name: 'secundaria',
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    final authSecundaria = FirebaseAuth.instanceFor(app: appSecundaria);
    final credencial = await authSecundaria.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final uid = credencial.user!.uid;
    await authSecundaria.signOut();
    return uid;
  }
}
