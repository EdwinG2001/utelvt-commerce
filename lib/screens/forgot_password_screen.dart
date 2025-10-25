import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/forgot_password_controller.dart';
import '../theme/colors.dart';
import '../widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ForgotPasswordController(),
      child: Consumer<ForgotPasswordController>(
        builder: (context, controller, child) {
          return Scaffold(
            backgroundColor: UTLVTEColors.background,
            appBar: AppBar(
              title: const Text('Recuperar Contraseña'),
              backgroundColor: UTLVTEColors.primaryGreen,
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
                            Text(
                              'Recuperación de Contraseña',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: UTLVTEColors.primaryGreen,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Correo electrónico',
                                    hintText: 'Ingresa tu correo registrado',
                                    value: controller.state.email,
                                    onChanged: controller.updateEmail,
                                    enabled: !controller.state.isEmailVerified,
                                    keyboardType: TextInputType.emailAddress,
                                    prefixIcon: Icons.email_outlined,
                                  ),
                                ),
                                if (!controller.state.isEmailVerified) ...[
                                  const SizedBox(width: 16),
                                  ElevatedButton(
                                    onPressed: controller.state.isLoading
                                        ? null
                                        : () =>
                                            _verifyEmail(context, controller),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          UTLVTEColors.primaryGreen,
                                      padding: const EdgeInsets.all(16),
                                    ),
                                    child: controller.state.isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.check),
                                  ),
                                ] else ...[
                                  const SizedBox(width: 16),
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 30,
                                  ),
                                ],
                              ],
                            ),
                            if (controller.state.isEmailVerified) ...[
                              const SizedBox(height: 24),
                              CustomTextField(
                                label: 'Nueva contraseña',
                                hintText: 'Ingresa tu nueva contraseña',
                                value: controller.state.newPassword,
                                onChanged: controller.updateNewPassword,
                                isPassword: true,
                                isPasswordVisible:
                                    controller.state.isPasswordVisible,
                                onTogglePasswordVisibility:
                                    controller.togglePasswordVisibility,
                                prefixIcon: Icons.lock_outline,
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                label: 'Confirmar contraseña',
                                hintText: 'Confirma tu nueva contraseña',
                                value: controller.state.confirmPassword,
                                onChanged: controller.updateConfirmPassword,
                                isPassword: true,
                                isPasswordVisible:
                                    controller.state.isConfirmPasswordVisible,
                                onTogglePasswordVisibility:
                                    controller.toggleConfirmPasswordVisibility,
                                prefixIcon: Icons.lock_outline,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: controller.state.isLoading
                                      ? null
                                      : () =>
                                          _resetPassword(context, controller),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: UTLVTEColors.primaryGreen,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                  ),
                                  child: controller.state.isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('Guardar Nueva Contraseña'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Volver a Iniciar Sesión'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _verifyEmail(
      BuildContext context, ForgotPasswordController controller) async {
    final success = await controller.verifyEmail();
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              controller.state.errorMessage ?? 'Error al verificar el correo'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _resetPassword(
      BuildContext context, ForgotPasswordController controller) async {
    final success = await controller.resetPassword();
    if (success) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Contraseña actualizada correctamente. Ahora puedes regresar a Login para iniciar sesión.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.state.errorMessage ??
              'Error al actualizar la contraseña'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
