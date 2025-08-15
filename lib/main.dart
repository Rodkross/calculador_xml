import 'package:flutter/material.dart';
import 'package:calculadora_xml/screens/tela_inicial.dart';
import 'package:calculadora_xml/theme/app_tema.dart';

void main() {
  runApp(const CalculadoraXmlApp());
}

class CalculadoraXmlApp extends StatelessWidget {
  const CalculadoraXmlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de Notas Fiscais',
      debugShowCheckedModeBanner: false,
      theme: AppTema.temaClaro,
      home: const TelaInicial(),
    );
  }
}
