import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/models/equipo.dart';

class EquipoService {
  final _ref = FirebaseFirestore.instance.collection('equipos');

  Stream<List<Equipo>> getEquipos() {
    return _ref.snapshots().map(
      (snap) => snap.docs.map((d) => Equipo.fromDoc(d.id, d.data())).toList(),
    );
  }

  Future<void> addEquipo(Equipo equipo) async {
    await _ref.add(equipo.toMap());
  }

  Future<void> updateEquipo(String id, Equipo equipo) async {
    await _ref.doc(id).update(equipo.toMap());
  }

  Future<void> deleteEquipo(String id) async {
    await _ref.doc(id).delete();
  }
}
