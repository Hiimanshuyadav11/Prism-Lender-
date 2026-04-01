import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models/persona_bundle.dart';

class DemoRepository {
  Future<PersonaBundle> loadPersona(String key) async {
    final raw = await rootBundle.loadString('assets/demo/personas/$key.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return PersonaBundle.fromJson(map);
  }
}
