import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'auth/auth_gate.dart';
import 'package:ejemplo_widget_basic/providers/user_provider.dart';
import 'package:ejemplo_widget_basic/providers/session_provider.dart';
import 'package:ejemplo_widget_basic/providers/equipo_provider.dart';
import 'package:ejemplo_widget_basic/providers/pista_provider.dart';
import 'package:ejemplo_widget_basic/providers/reserva_provider.dart';
import 'package:ejemplo_widget_basic/services/user_firestore_service.dart';
import 'package:ejemplo_widget_basic/services/equipo_service.dart';
import 'package:ejemplo_widget_basic/services/pista_service.dart';
import 'package:ejemplo_widget_basic/services/reserva_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserProvider(UserFirestoreService()),
        ),
        ChangeNotifierProvider(create: (_) => EquipoProvider(EquipoService())),
        ChangeNotifierProvider(create: (_) => PistaProvider(PistaService())),
        ChangeNotifierProvider(
          create: (_) => ReservaProvider(ReservaService()),
        ),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('es')],
      home: const AuthGate(),
    );
  }
}
