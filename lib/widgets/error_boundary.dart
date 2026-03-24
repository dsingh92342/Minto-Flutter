import 'package:flutter/material.dart';

class MintoErrorBoundary extends StatefulWidget {
  final Widget child;
  const MintoErrorBoundary({super.key, required this.child});

  @override
  State<MintoErrorBoundary> createState() => _MintoErrorBoundaryState();
}

class _MintoErrorBoundaryState extends State<MintoErrorBoundary> {
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    FlutterError.onError = (details) {
      debugPrint('Caught Flutter Error: ${details.exception}');
      setState(() {
        _hasError = true;
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shield_outlined, size: 80, color: Colors.orange),
                const SizedBox(height: 24),
                const Text(
                  'Minto Shield Activated',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'An unexpected error occurred. We\'ve safely isolated it to keep the app stable.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => setState(() => _hasError = false),
                  child: const Text('Reload App'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return widget.child;
  }
}
