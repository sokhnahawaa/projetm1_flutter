import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailCtl = TextEditingController();
  final passCtl = TextEditingController();
  final confirmPassCtl = TextEditingController();

  @override
  void dispose() {
    emailCtl.dispose();
    passCtl.dispose();
    confirmPassCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: emailCtl, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(controller: passCtl, decoration: const InputDecoration(labelText: 'Mot de passe'), obscureText: true),
            const SizedBox(height: 12),
            TextField(controller: confirmPassCtl, decoration: const InputDecoration(labelText: 'Confirmer le mot de passe'), obscureText: true),
            const SizedBox(height: 24),
            Consumer<AuthProvider>(
              builder: (_, auth, __) => ElevatedButton(
                onPressed: auth.isLoading
                    ? null
                    : () async {
                        if (passCtl.text != confirmPassCtl.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
                          );
                          return;
                        }

                        final ok = await auth.register(emailCtl.text.trim(), passCtl.text);
                        if (ok) {
                          // Redirection vers la page de connexion
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Échec de l\'inscription')),
                          );
                        }
                      },
                child: auth.isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text("S'inscrire"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
