import 'package:flutter/material.dart';
import 'package:ejemplo_widget_basic/models/equipo.dart';
import 'package:ejemplo_widget_basic/services/equipo_service.dart';

class EquipoProvider extends ChangeNotifier {
  final EquipoService _service;

  EquipoProvider(this._service);

  Stream<List<Equipo>> get equipos => _service.getEquipos();

  void add(Equipo equipo) {
    _service.addEquipo(equipo);
  }

  void update(String id, Equipo equipo) {
    _service.updateEquipo(id, equipo);
  }

  void delete(String id) {
    _service.deleteEquipo(id);
  }
}
