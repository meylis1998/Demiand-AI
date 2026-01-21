import 'package:demiand_ai/core/extensions/context_extensions.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_event.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_state.dart';
import 'package:demiand_ai/features/auth/presentation/cubit/register_cubit.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Registration page
class RegisterPage extends StatelessWidget {
  /// Creates a RegisterPage
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterCubit(),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();

  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _onRegister() {
    final cubit = context.read<RegisterCubit>();
    if (cubit.validate()) {
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              name: cubit.state.name,
              email: cubit.state.email,
              password: cubit.state.password,
              phoneNumber: cubit.state.phoneNumber.isEmpty
                  ? null
                  : cubit.state.phoneNumber,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            context.go(RouteNames.home);
          } else if (state.errorMessage != null) {
            context.showErrorSnackBar(state.errorMessage!);
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context),
                const SizedBox(height: 32),
                _buildNameField(),
                const SizedBox(height: 16),
                _buildEmailField(),
                const SizedBox(height: 16),
                _buildPasswordField(),
                const SizedBox(height: 16),
                _buildConfirmPasswordField(),
                const SizedBox(height: 16),
                _buildPhoneField(),
                const SizedBox(height: 16),
                _buildTermsCheckbox(),
                const SizedBox(height: 24),
                _buildRegisterButton(),
                const SizedBox(height: 16),
                _buildLoginLink(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Text(
          'Join SmartChef',
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Create your account to get started',
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (previous, current) =>
          previous.name != current.name ||
          previous.nameError != current.nameError,
      builder: (context, state) {
        return TextField(
          controller: _nameController,
          focusNode: _nameFocusNode,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: context.read<RegisterCubit>().nameChanged,
          onSubmitted: (_) => _emailFocusNode.requestFocus(),
          decoration: InputDecoration(
            labelText: 'Full Name',
            hintText: 'Enter your full name',
            prefixIcon: const Icon(Icons.person_outlined),
            errorText: state.nameError,
            border: const OutlineInputBorder(),
          ),
        );
      },
    );
  }

  Widget _buildEmailField() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (previous, current) =>
          previous.email != current.email ||
          previous.emailError != current.emailError,
      builder: (context, state) {
        return TextField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: context.read<RegisterCubit>().emailChanged,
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
    return BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (previous, current) =>
          previous.password != current.password ||
          previous.passwordError != current.passwordError ||
          previous.obscurePassword != current.obscurePassword,
      builder: (context, state) {
        return TextField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          obscureText: state.obscurePassword,
          textInputAction: TextInputAction.next,
          onChanged: context.read<RegisterCubit>().passwordChanged,
          onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Create a strong password',
            prefixIcon: const Icon(Icons.lock_outlined),
            errorText: state.passwordError,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(
                state.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: context.read<RegisterCubit>().togglePasswordVisibility,
            ),
          ),
        );
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (previous, current) =>
          previous.confirmPassword != current.confirmPassword ||
          previous.confirmPasswordError != current.confirmPasswordError ||
          previous.obscureConfirmPassword != current.obscureConfirmPassword,
      builder: (context, state) {
        return TextField(
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          obscureText: state.obscureConfirmPassword,
          textInputAction: TextInputAction.next,
          onChanged: context.read<RegisterCubit>().confirmPasswordChanged,
          onSubmitted: (_) => _phoneFocusNode.requestFocus(),
          decoration: InputDecoration(
            labelText: 'Confirm Password',
            hintText: 'Re-enter your password',
            prefixIcon: const Icon(Icons.lock_outlined),
            errorText: state.confirmPasswordError,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(
                state.obscureConfirmPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed:
                  context.read<RegisterCubit>().toggleConfirmPasswordVisibility,
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhoneField() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (previous, current) =>
          previous.phoneNumber != current.phoneNumber ||
          previous.phoneError != current.phoneError,
      builder: (context, state) {
        return TextField(
          controller: _phoneController,
          focusNode: _phoneFocusNode,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          onChanged: context.read<RegisterCubit>().phoneNumberChanged,
          onSubmitted: (_) => _onRegister(),
          decoration: InputDecoration(
            labelText: 'Phone Number (Optional)',
            hintText: 'Enter your phone number',
            prefixIcon: const Icon(Icons.phone_outlined),
            errorText: state.phoneError,
            border: const OutlineInputBorder(),
          ),
        );
      },
    );
  }

  Widget _buildTermsCheckbox() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (previous, current) =>
          previous.termsAccepted != current.termsAccepted ||
          previous.termsError != current.termsError,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: state.termsAccepted,
                  onChanged: (_) =>
                      context.read<RegisterCubit>().toggleTermsAccepted(),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: context.read<RegisterCubit>().toggleTermsAccepted,
                    child: RichText(
                      text: TextSpan(
                        style: context.textTheme.bodyMedium,
                        children: [
                          const TextSpan(text: 'I agree to the '),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(
                              color: context.theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(
                              color: context.theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (state.termsError != null)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Text(
                  state.termsError!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRegisterButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        return BlocBuilder<RegisterCubit, RegisterState>(
          builder: (context, registerState) {
            return AppButton(
              label: 'Create Account',
              onPressed: registerState.isValid ? _onRegister : null,
              isLoading: authState.isLoading,
              isExpanded: true,
            );
          },
        );
      },
    );
  }

  Widget _buildLoginLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: context.textTheme.bodyMedium,
        ),
        TextButton(
          onPressed: () => context.pop(),
          child: const Text('Sign In'),
        ),
      ],
    );
  }
}
