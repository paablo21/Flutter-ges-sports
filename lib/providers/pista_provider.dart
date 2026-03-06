import 'package:flutter/material.dart';
import 'package:ejemplo_widget_basic/models/pista.dart';
import 'package:ejemplo_widget_basic/services/pista_service.dart';

class PistaProvider extends ChangeNotifier {
  final PistaService _service;

  PistaProvider(this._service);

  Stream<List<Pista>> get pistas => _service.getPistas();

  void add(Pista pista) {
    _service.addPista(pista);
  }

  void update(String id, Pista pista) {
    _service.updatePista(id, pista);
  }

  void delete(String id) {
    _service.deletePista(id);
  }
}
