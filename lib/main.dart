import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Object? initializationError;
  try {
    await _initializeSupabase();
  } catch (error) {
    initializationError = error;
  }

  runApp(FreshlyApp(initializationError: initializationError));
}

Future<void> _initializeSupabase() {
  return Supabase.initialize(
    url: 'https://ldnqutuurqebkgajhhsg.supabase.co',
    publishableKey: 'sb_publishable_WfCfSN9Klii1VhG_Ls7FPQ_FVKlIMrj',
  );
}

class FreshlyApp extends StatefulWidget {
  final Object? initializationError;

  const FreshlyApp({super.key, this.initializationError});

  @override
  State<FreshlyApp> createState() => _FreshlyAppState();
}

class _FreshlyAppState extends State<FreshlyApp> {
  late Object? _initializationError = widget.initializationError;
  bool _isRetrying = false;

  Future<void> _retryInitialization() async {
    setState(() {
      _isRetrying = true;
    });

    try {
      await _initializeSupabase();
      if (!mounted) return;
      setState(() {
        _initializationError = null;
        _isRetrying = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _initializationError = error;
        _isRetrying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Freshly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _initializationError == null
          ? const LoginPage()
          : _SupabaseInitializationErrorPage(
              isRetrying: _isRetrying,
              onRetry: _retryInitialization,
            ),
    );
  }
}

class _SupabaseInitializationErrorPage extends StatelessWidget {
  final bool isRetrying;
  final VoidCallback onRetry;

  const _SupabaseInitializationErrorPage({
    required this.isRetrying,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Freshly could not initialize its backend. Check your '
                'connection and try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: isRetrying ? null : onRetry,
                child: isRetrying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
