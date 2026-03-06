import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/services/user_firestore_service.dart';
import 'package:ejemplo_widget_basic/models/user.dart';
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  //Declaro una variable de tipo service para acceder a Firebase
  final UserFirestoreService _service;

  UserProvider(this._service);

  Stream<List<User>> get users => _service.getUsers();

  void add(User user) {
    _service.addUser(user);
  }

  void update(String id, User user) {
    _service.updateUser(id, user);
  }

  void delete(String id) {
    _service.deleteUser(id);
  }
}
