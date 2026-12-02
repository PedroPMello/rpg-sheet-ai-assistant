import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/auth.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'core/ai_config.dart';

const _appCheckDebugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform);
//App Check: obrigatório para o FireBase AI Logic
  // Em debug, usa o provedor de depuração; em release, os provedores reais.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? AndroidDebugProvider()
        : AndroidPlayIntegrityProvider(),
    providerWeb: kDebugMode
      ? WebDebugProvider(
      //Token fixo passado com --dart-define
      //Se vazio, o SDK gera um token novo e mostra no console (F12)
      debugToken: _appCheckDebugToken.isEmpty ? null : _appCheckDebugToken,
    )
        : ReCaptchaV3Provider(AiConfig.recaptchaSiteKey),
  );

  runApp(const MyApp());
}
class MyApp extends StatelessWidget{
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthScreen(),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.pixelifySans().fontFamily,

        // Paleta principal (Vermelho D&D + Tema Escuro)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC62828),
          brightness: Brightness.dark,
          primary: const Color(0xFFC62828),
          onPrimary: Colors.white,
          secondary: const Color(0xFF424242),
          onSecondary: Colors.white,
          surface: const Color(0xFF1E1E1E),
          onSurface: const Color(0xFFF5F5F5),
          error: const Color(0xFFEF5350),
        ),

        // Fundo escuro das telas
        scaffoldBackgroundColor: const Color(0xFF121212),

        // Cards e diálogos escuros
        cardTheme: const CardThemeData(
          color: Color(0xFF1E1E1E),
          elevation: 2,
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFF1E1E1E),
        ),

        // Barra superior
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF0A0A0A),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.pressStart2p(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.6,
            color: Colors.white,
          ),
          iconTheme: const IconThemeData(
            color: Colors.white,
            size: 24,
          ),
        ),

        // Textos (fonte pixelada mais grossa e maior)
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w700,
            height: 1.15,
            color: Color(0xFFF5F5F5),
          ),
          headlineLarge: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: Color(0xFFF5F5F5),
          ),
          headlineMedium: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: Color(0xFFF5F5F5),
          ),
          titleLarge: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: Color(0xFFEF5350),
          ),
          titleMedium: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: Color(0xFFE0E0E0),
          ),
          bodyLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: Color(0xFFEEEEEE),
          ),
          bodyMedium: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 1.35,
            color: Color(0xFFBDBDBD),
          ),
          labelLarge: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),

        // Campos de formulário escuros
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E1E1E),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          labelStyle: const TextStyle(
            color: Color(0xFFD0D0D0),
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
          hintStyle: const TextStyle(
            color: Color(0xFF888888),
            fontSize: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFF424242),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFF424242),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFC62828),
              width: 2,
            ),
          ),
        ),

        // Botões principais
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC62828),
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 50),
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 14,
            ),
            elevation: 0,
            textStyle: GoogleFonts.pixelifySans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        // Botões com contorno
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFEF5350),
            minimumSize: const Size(0, 50),
            side: const BorderSide(
              color: Color(0xFFC62828),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),

        // Botões flutuantes
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFC62828),
          foregroundColor: Colors.white,
          elevation: 3,
        ),

        // Divisores
        dividerTheme: const DividerThemeData(
          color: Color(0xFF333333),
          thickness: 1,
          space: 24,
        ),
      ),
    );
  }
}
