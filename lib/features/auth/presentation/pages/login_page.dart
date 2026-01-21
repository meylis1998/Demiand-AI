import 'package:demiand_ai/core/extensions/context_extensions.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_event.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_state.dart';
import 'package:demiand_ai/features/auth/presentation/cubit/login_cubit.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Login page
class LoginPage extends StatelessWidget {
  /// Creates a LoginPage
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _onLogin() {
    final cubit = context.read<LoginCubit>();
    if (cubit.validate()) {
      context.read<AuthBloc>().add(
            AuthLoginRequested(
              email: cubit.state.email,
              password: cubit.state.password,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            context.go(RouteNames.home);
          } else if (state.errorMessage != null) {
            context.showErrorSnackBar(state.errorMessage!);
          }
        },
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 48),
                  _buildEmailField(),
                  const SizedBox(height: 16),
                  _buildPasswordField(),
                  const SizedBox(height: 8),
                  _buildForgotPassword(context),
                  const SizedBox(height: 24),
                  _buildLoginButton(),
                  const SizedBox(height: 16),
                  _buildRegisterLink(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.restaurant_menu,
          size: 80,
          color: context.theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Welcome Back',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to continue',
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (previous, current) =>
          previous.email != current.email ||
          previous.emailError != current.emailError,
      builder: (context, state) {
        return TextField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: context.read<LoginCubit>().emailChanged,
          onSubmitted: (_) => _passwordFocusNode.requestFocus(),
          decoration: InputDecoration(
            labelText: 'Email',
            hintText: 'Enter your email',
            prefixIcon: const Icon(Icons.email_outlined),
            errorText: state.emailError,
            border: const OutlineInputBorder(),
          ),
        );
      },
    );
  }

  Widget _buildPasswordField() {
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (previous, current) =>
          previous.password != current.password ||
          previous.passwordError != current.passwordError ||
          previous.obscurePassword != current.obscurePassword,
      builder: (context, state) {
        return TextField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          obscureText: state.obscurePassword,
          textInputAction: TextInputAction.done,
          onChanged: context.read<LoginCubit>().passwordChanged,
          onSubmitted: (_) => _onLogin(),
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Enter your password',
            prefixIcon: const Icon(Icons.lock_outlined),
            errorText: state.passwordError,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(
                state.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: context.read<LoginCubit>().togglePasswordVisibility,
            ),
          ),
        );
      },
    );
  }

  Widget _buildForgotPassword(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => context.push(RouteNames.forgotPassword),
        child: const Text('Forgot Password?'),
      ),
    );
  }

  Widget _buildLoginButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        return BlocBuilder<LoginCubit, LoginState>(
          builder: (context, loginState) {
            return AppButton(
              label: 'Sign In',
              onPressed: loginState.isValid ? _onLogin : null,
              isLoading: authState.isLoading,
              isExpanded: true,
            );
          },
        );
      },
    );
  }

  Widget _buildRegisterLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: context.textTheme.bodyMedium,
        ),
        TextButton(
          onPressed: () => context.push(RouteNames.register),
          child: const Text('Sign Up'),
        ),
      ],
    );
  }
}
