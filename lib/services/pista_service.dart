import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/models/pista.dart';

class PistaService {
  final _ref = FirebaseFirestore.instance.collection('pistas');

  Stream<List<Pista>> getPistas() {
    return _ref.snapshots().map(
      (snap) => snap.docs.map((d) => Pista.fromDoc(d.id, d.data())).toList(),
    );
  }

  Future<void> addPista(Pista pista) async {
    await _ref.add(pista.toMap());
  }

  Future<void> updatePista(String id, Pista pista) async {
    await _ref.doc(id).update(pista.toMap());
  }

  Future<void> deletePista(String id) async {
    await _ref.doc(id).delete();
  }
}
