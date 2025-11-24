// ARQUIVO: screens/eletrica_form_screen.dart
import 'package:flutter/material.dart';
import 'form_template.dart';

class EletricaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Painel Principal', 
    'Local (Root 70): Área Técnica', 
    'Local (Root 70): Escritório X',
    'Local (Root 70): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 22 - Exemplo)
  static const List<String> _tipoOptions = [
    'Troca de Lâmpada', 
    'Tomada Queimada', 
    'Problema em Quadro Elétrico',
    'Curto Circuito',
    'Outro (Root 22)'
  ];

  const EletricaFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // Todos os campos padrão são incluídos e o Urgência é opcional (default).
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true,
      includeAnexo: true,
    );
  }
}