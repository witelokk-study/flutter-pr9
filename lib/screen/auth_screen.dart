import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const CheckAccount());
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit(bool isLogin) {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    if (isLogin) {
      context.read<AuthBloc>().add(LoginRequested(username, password));
    } else {
      context.read<AuthBloc>().add(RegisterRequested(username, password));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Авторизация')),
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, next) => next is AuthAuthenticated,
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go('/');
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLogin = state is AuthLogin || (state is AuthFailure && state.isLogin) || (state is AuthLoading && state.isLogin);
            final isLoading = state is AuthLoading;
            final failureMessage = state is AuthFailure ? state.message : null;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isLogin ? 'Вход' : 'Регистрация',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _usernameController,
                            decoration: const InputDecoration(labelText: 'Имя пользователя'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите имя' : null,
                          ),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Пароль',
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            validator: (v) => (v == null || v.trim().length < 4) ? 'Минимум 4 символа' : null,
                          ),
                          if (failureMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(failureMessage, style: const TextStyle(color: Colors.red)),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : () => _submit(isLogin),
                              child: isLoading
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : Text(isLogin ? 'Войти' : 'Зарегистрироваться'),
                            ),
                          ),
                          TextButton(
                            onPressed: isLoading ? null : () => context.read<AuthBloc>().add(const ToggleAuthMode()),
                            child: Text(isLogin ? 'Нет аккаунта? Зарегистрируйтесь' : 'Уже есть аккаунт? Войти'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
