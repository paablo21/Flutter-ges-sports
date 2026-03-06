import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/models/user.dart';

class UserFirestoreService {
  final _ref = FirebaseFirestore.instance.collection('usuarios');

  // Crea el documento con el uid como id (para usuarios creados desde el admin)
  Future<void> addUserWithId(String uid, User user) async {
    await _ref.doc(uid).set(user.toMap());
  }

  Future<String> addUser(User user) async {
    final doc = _ref.doc();
    await doc.set(user.toMap());
    return doc.id;
  }

  Stream<List<User>> getUsers() {
    return _ref.snapshots().map(
      (snap) =>
          snap.docs.map((doc) => User.fromDoc(doc.id, doc.data())).toList(),
    );
  }

  Future<void> updateUser(String id, User user) {
    return _ref.doc(id).update(user.toMap());
  }

  Future<void> deleteUser(String id) {
    return _ref.doc(id).delete();
  }
}
