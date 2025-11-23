import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pedidos_provider.dart';
import 'list_pedidos.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _isLoading = false;
  bool _buttonEnabled = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(_updateButton);
    passwordController.addListener(_updateButton);
  }

  void _updateButton() {
    final enabled = emailController.text.trim().isNotEmpty &&
        passwordController.text.trim().isNotEmpty;

    if (enabled != _buttonEnabled) {
      setState(() => _buttonEnabled = enabled);
    }
  }

  @override
  void dispose() {
    emailController.removeListener(_updateButton);
    passwordController.removeListener(_updateButton);
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_buttonEnabled || _isLoading) return;

    setState(() => _isLoading = true);
    final provider = Provider.of<PedidosProvider>(context, listen: false);

    final ok = await provider.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    setState(() => _isLoading = false);
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ListPedidos()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.lastError ?? 'Error al iniciar sesión')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final txt = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // LOGO o ICONO MATERIAL
                Icon(
                  Icons.local_pizza_outlined,
                  size: 64,
                  color: cs.primary,
                ),
                const SizedBox(height: 16),

                Text(
                  'Pizzería Don Mario',
                  style: txt.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),
                Text(
                  'Panel de Repartidor',
                  style: txt.bodyMedium?.copyWith(
                    color: txt.bodyMedium?.color?.withOpacity(0.6),
                  ),
                ),

                const SizedBox(height: 36),

                // Email
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    filled: true,
                    fillColor: cs.surfaceVariant.withOpacity(0.4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.email_outlined, color: cs.primary),
                  ),
                ),

                const SizedBox(height: 16),

                // Password
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    filled: true,
                    fillColor: cs.surfaceVariant.withOpacity(0.4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: cs.primary),
                  ),
                ),

                const SizedBox(height: 26),

                // Botón login
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _buttonEnabled && !_isLoading ? _signIn : null,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Iniciar sesión"),
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () {},
                  child: Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(color: cs.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
