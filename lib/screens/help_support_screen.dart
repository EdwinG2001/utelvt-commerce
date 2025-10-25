import 'package:flutter/material.dart';
import '../theme/colors.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final List<FAQItem> _faqs = [
    FAQItem(
      question: '¿Qué versión de la aplicación estoy usando?',
      answer: 'Actualmente estás usando UTELVT Commerce versión 1.1 (Fase Beta). Esta es una versión de prueba que nos ayuda a mejorar la experiencia antes del lanzamiento oficial. Agradecemos tu paciencia y comentarios.',
    ),
    FAQItem(
      question: '¿Para quién fue creada esta aplicación?',
      answer: 'UTELVT Commerce fue creada especialmente para la Universidad Técnica Luis Vargas Torres de Esmeraldas. Su objetivo es ayudar a estudiantes, profesores y personal administrativo a comprar y vender productos y servicios dentro de la comunidad universitaria de manera segura y conveniente.',
    ),
    FAQItem(
      question: '¿Cómo puedo vender mis productos en la plataforma?',
      answer: 'Para vender en UTELVT Commerce, simplemente toca el botón verde "+" en la pantalla principal, llena el formulario con los detalles de tu producto (título, descripción, precio, categoría, etc.), agrega una foto si deseas, y publica. Tu producto aparecerá inmediatamente en la tienda para que otros usuarios puedan verlo.',
    ),
    FAQItem(
      question: '¿Cómo funciona el proceso de compra?',
      answer: 'Navega por los productos, agrega los que te interesen al carrito tocando el botón "Agregar". Cuando estés listo, ve al carrito, revisa tu pedido y presiona "Proceder al pago". La aplicación te permite enviar los detalles del pedido por correo electrónico al vendedor para coordinar la entrega y el pago directamente.',
    ),
    FAQItem(
      question: '¿Es segura la aplicación?',
      answer: 'Sí, UTELVT Commerce está diseñada con la seguridad en mente. Toda la información se maneja localmente en tu dispositivo durante la fase beta. Te recomendamos siempre verificar la identidad del vendedor usando su correo institucional (@utlvte.edu.ec) y realizar transacciones en lugares públicos del campus.',
    ),
    FAQItem(
      question: '¿Qué hago si tengo un problema con un pedido?',
      answer: 'Si experimentas algún problema con un pedido, puedes usar el botón "Actualizar estado" en el historial de compras para marcarlo como "Cancelado". Para disputas o problemas mayores, contacta directamente al vendedor usando el correo electrónico mostrado en el producto, o escribe a soporte@utlvte.edu.ec.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: UTLVTEColors.primaryGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.school,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.auto_awesome,
              color: UTLVTEColors.primaryGreen,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              'UTELVT IA COMMERCE',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: const [SizedBox(width: 48)], // Balance para centrar el título
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    UTLVTEColors.primaryGreen,
                    UTLVTEColors.primaryGreen.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.help_outline,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ayuda y Soporte',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'v1.1 (Fase Beta)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // FAQ Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preguntas Frecuentes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: UTLVTEColors.primaryGreen,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Encuentra respuestas a las preguntas más comunes',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                  ),
                  const SizedBox(height: 24),
                  
                  // FAQ List
                  ..._faqs.map((faq) => _buildFAQItem(faq)),

                  const SizedBox(height: 32),

                  // Contact Support Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: UTLVTEColors.primaryGreen.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.email_outlined,
                          size: 48,
                          color: UTLVTEColors.primaryGreen,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '¿Necesitas más ayuda?',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Contáctanos en:',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: UTLVTEColors.lightGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'soporte@utlvte.edu.ec',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: UTLVTEColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(FAQItem faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: const Icon(
            Icons.help_outline,
            color: UTLVTEColors.primaryGreen,
            size: 24,
          ),
          title: Text(
            faq.question,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          children: [
            Text(
              faq.answer,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({required this.question, required this.answer});
}