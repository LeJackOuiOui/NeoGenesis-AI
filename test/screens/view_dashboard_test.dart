import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neogenesis_ai/screens/home/views/view_dashboard.dart';

Widget _wrap({
  required bool isAdmin,
  required bool isRRHH,
  ValueChanged<int>? onNavigate,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ViewDashboard(
        isAdmin: isAdmin,
        isRRHH: isRRHH,
        onNavigate: onNavigate ?? (_) {},
      ),
    ),
  );
}

void main() {
  testWidgets('El usuario ve solo las opciones de candidato', (tester) async {
    await tester.pumpWidget(_wrap(isAdmin: false, isRRHH: false));

    expect(find.text('Mi panel'), findsOneWidget);
    expect(find.text('Vacantes'), findsOneWidget);
    expect(find.text('Mi Hoja de Vida'), findsOneWidget);
    expect(find.text('Asistente RRHH'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);

    expect(find.text('Consultas a RRHH'), findsNothing);
    expect(find.text('Biblioteca de CV'), findsNothing);
    expect(find.text('Logs'), findsNothing);
  });

  testWidgets('La empresa ve solo las opciones de empresa', (tester) async {
    await tester.pumpWidget(_wrap(isAdmin: false, isRRHH: true));

    expect(find.text('Panel de empresa'), findsOneWidget);
    expect(find.text('Vacantes'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Consultas a RRHH'), findsOneWidget);
    expect(find.text('Reporte de candidatos'), findsOneWidget);
    expect(find.text('Biblioteca de CV'), findsOneWidget);

    expect(find.text('Mi Hoja de Vida'), findsNothing);
    expect(find.text('Asistente RRHH'), findsNothing);
    expect(find.text('Logs'), findsNothing);
  });

  testWidgets('El administrador ve verificación de empresas y logs', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(isAdmin: true, isRRHH: false));

    expect(find.text('Panel de administración'), findsOneWidget);
    expect(find.text('Verificar empresas'), findsOneWidget);
    expect(find.text('Logs'), findsOneWidget);
    expect(find.text('Mi Hoja de Vida'), findsNothing);
  });

  testWidgets('Tocar una tarjeta navega al índice del sidebar', (tester) async {
    int? selected;
    await tester.pumpWidget(
      _wrap(isAdmin: false, isRRHH: true, onNavigate: (i) => selected = i),
    );

    await tester.tap(find.text('Vacantes'));
    expect(selected, 1);
  });
}
