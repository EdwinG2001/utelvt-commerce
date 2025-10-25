import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/register_controller.dart';
import '../theme/colors.dart';
import '../widgets/utlvte_logo.dart';
import '../widgets/custom_text_field.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RegisterController(),
      child: Scaffold(
        backgroundColor: UTLVTEColors.background,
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
                      children: const [
                        UTLVTELogo(),
                        SizedBox(height: 24),
                        _TitleSection(),
                        SizedBox(height: 32),
                        _FirstNameField(),
                        SizedBox(height: 16),
                        _LastNameField(),
                        SizedBox(height: 16),
                        _EmailField(),
                        SizedBox(height: 16),
                        _PhoneField(),
                        SizedBox(height: 16),
                        _PasswordField(),
                        SizedBox(height: 16),
                        _ConfirmPasswordField(),
                        SizedBox(height: 24),
                        _RegisterButton(),
                        SizedBox(height: 24),
                        _LoginSection(),
                        SizedBox(height: 16),
                        _Footer(),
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
  }
}

class _TitleSection extends StatelessWidget {
  const _TitleSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Crear cuenta',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: UTLVTEColors.primaryGreen,
              ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.auto_awesome,
              color: UTLVTEColors.primaryGreen,
              size: 28,
            ),
            const SizedBox(width: 8),
            Text(
              'Regístrate en UTELVT IA Commerce',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: UTLVTEColors.primaryGreen,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Crea tu cuenta',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }
}

class _FirstNameField extends StatelessWidget {
  const _FirstNameField();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Nombre',
          hintText: 'Ingresa tu nombre',
          value: controller.state.firstName,
          onChanged: controller.updateFirstName,
          prefixIcon: Icons.person_outline,
        );
      },
    );
  }
}

class _LastNameField extends StatelessWidget {
  const _LastNameField();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Apellido',
          hintText: 'Ingresa tu apellido',
          value: controller.state.lastName,
          onChanged: controller.updateLastName,
          prefixIcon: Icons.person_outline,
        );
      },
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Correo institucional',
          hintText: '@utelvt.edu.ec',
          value: controller.state.email,
          onChanged: controller.updateEmail,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
        );
      },
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Número de teléfono',
          hintText: '09XXXXXXXX',
          value: controller.state.phone,
          onChanged: controller.updatePhone,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
        );
      },
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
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

class _ConfirmPasswordField extends StatelessWidget {
  const _ConfirmPasswordField();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
      builder: (context, controller, child) {
        return CustomTextField(
          label: 'Confirmar contraseña',
          hintText: 'Escribe de nuevo tu contraseña',
          value: controller.state.confirmPassword,
          onChanged: controller.updateConfirmPassword,
          isPassword: true,
          isPasswordVisible: controller.state.isConfirmPasswordVisible,
          onTogglePasswordVisibility:
              controller.toggleConfirmPasswordVisibility,
          prefixIcon: Icons.lock_outline,
        );
      },
    );
  }
}

class _RegisterButton extends StatelessWidget {
  const _RegisterButton();

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterController>(
      builder: (context, controller, child) {
        return Column(
          children: [
            if (controller.state.errorMessage != null) ...[
              Container(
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
              ),
              const SizedBox(height: 16),
            ],
            if (controller.state.successMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: UTLVTEColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: UTLVTEColors.primaryGreen.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: UTLVTEColors.primaryGreen,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.state.successMessage!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: UTLVTEColors.primaryGreen,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    controller.state.isLoading ? null : controller.register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: UTLVTEColors.primaryGreen,
                  foregroundColor: UTLVTEColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: controller.state.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Registrar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LoginSection extends StatelessWidget {
  const _LoginSection();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '¿Ya tienes cuenta? ',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Text(
            'Inicia sesión',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: UTLVTEColors.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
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
