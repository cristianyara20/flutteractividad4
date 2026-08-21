// ==========================================================
// Paso 14 — Testing (widget_test.dart)
// Pruebas de renderizado de widgets de la aplicación
// ==========================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_activity_4/main.dart';

void main() {
  testWidgets('Verificar renderizado inicial de HomeView', (WidgetTester tester) async {
    // Montar la aplicación
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verificar que el título principal de bienvenida aparezca
    expect(find.text('CRUD de Personas'), findsOneWidget);
    expect(find.text('Ver Listado de Personas'), findsOneWidget);
    expect(find.text('Registrar Nueva Persona'), findsOneWidget);
  });
}
