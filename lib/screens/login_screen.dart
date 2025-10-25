import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/login_controller.dart';
import '../controllers/navigation_controller.dart';
import '../theme/colors.dart';
import '../widgets/utlvte_logo.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/login_button.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart' as forgot_password;

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationController>(
      builder: (context, navigationController, child) {
        return ChangeNotifierProvider(
          create: (context) => LoginController(navigationController),
          child: Scaffold(
            backgroundColor: UTLVTEColors.background,
            appBar: AppBar(
              backgroundColor: UTLVTEColors.background,
              title: const Text(''),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Center(
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const UTLVTELogo(width: 100, height: 100),
                            const SizedBox(height: 16),
                            const _TitleSection(),
                            const SizedBox(height: 32),
                            const _EmailField(),
                            const SizedBox(height: 16),
                            const _PasswordField(),
                            const SizedBox(height: 16),
                            const _ForgotPassword(),
                            const SizedBox(height: 16),
                            const _ErrorMessage(),
                            const SizedBox(height: 24),
                            const LoginButton(),
                            const SizedBox(height: 24),
                            const _RegisterSection(),
                            const SizedBox(height: 16),
                            const _Footer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TitleSection extends StatelessWidget {
  const _TitleSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.auto_awesome,
              color: UTLVTEColors.primaryGreen,
              size: 24,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'UTELVT IA COMMERCE',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: UTLVTEColors.primaryGreen,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Inicia sesión en tu cuenta',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField();

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Correo electrónico',
          hintText: 'Tu correo debe contener @utelvt.edu.ec',
          value: controller.state.email,
          onChanged: controller.updateEmail,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
        );
      },
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField();

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Contraseña',
          hintText: 'Ingresa tu contraseña',
          value: controller.state.password,
          onChanged: controller.updatePassword,
          isPassword: true,
          isPasswordVisible: controller.state.isPasswordVisible,
          onTogglePasswordVisibility: controller.togglePasswordVisibility,
          prefixIcon: Icons.lock_outline,
        );
      },
    );
  }
}

class _ForgotPassword extends StatelessWidget {
  const _ForgotPassword();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const forgot_password.ForgotPasswordScreen(),
              ),
            );
          },
          child: Text(
            '¿Olvidaste tu contraseña?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: UTLVTEColors.primaryGreen,
                ),
          ),
        ),
      ],
    );
  }
}

class _RegisterSection extends StatelessWidget {
  const _RegisterSection();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '¿No tienes cuenta? ',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterScreen()),
            );
          },
          child: Text(
            'Crear una',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: UTLVTEColors.primaryGreen,
                ),
          ),
        ),
      ],
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage();

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginController>(
      builder: (context, controller, child) {
        if (controller.state.errorMessage == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: UTLVTEColors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: UTLVTEColors.red.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: UTLVTEColors.red,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.state.errorMessage!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: UTLVTEColors.red,
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Text(
      '\u00a9 2025 UTELVT IA COMMERCE',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
