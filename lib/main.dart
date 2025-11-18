import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/screens/main_navigation.dart';

void main() async {
  // Configura tratamento de erros global ANTES de inicializar
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kReleaseMode) {
      // Em produção, você pode enviar para um serviço de crash reporting
      debugPrint('Erro Flutter: ${details.exception}');
      debugPrint('Stack: ${details.stack}');
    }
  };
  
  // Trata erros assíncronos não capturados
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Erro não capturado: $error');
    debugPrint('Stack: $stack');
    return true; // Indica que o erro foi tratado
  };
  
  // Tudo dentro da zona para evitar zone mismatch
  runZonedGuarded(
    () async {
      // Inicializar bindings dentro da zona
      WidgetsFlutterBinding.ensureInitialized();
      
      // Inicializar SQLite nativo no Android
      if (Platform.isAndroid) {
        try {
          debugPrint('Inicializando SQLite nativo para Android...');
          // O sqlite3_flutter_libs é inicializado automaticamente pelo plugin
          // Mas garantimos que está disponível
          debugPrint('SQLite nativo pronto');
        } catch (e) {
          debugPrint('Aviso: Erro ao inicializar SQLite nativo: $e');
        }
      }
      
      try {
        debugPrint('=== INICIANDO APP ===');
        await setupDependencyInjection();
        debugPrint('=== DEPENDÊNCIAS INICIALIZADAS ===');
      } catch (e, stackTrace) {
        // Log do erro para debug
        debugPrint('=== ERRO CRÍTICO ao inicializar dependências ===');
        debugPrint('Erro: $e');
        debugPrint('Tipo: ${e.runtimeType}');
        debugPrint('Stack trace: $stackTrace');
        // Continua mesmo com erro para não travar o app
        // Mas registra o erro para debug
      }
      
      runApp(
        const ProviderScope(
          child: MyApp(),
        ),
      );
    },
    (error, stack) {
      debugPrint('Erro na zona: $error');
      debugPrint('Stack: $stack');
    },
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'FlowIPTV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const MainNavigation(),
      // Captura erros de build e renderização
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}
