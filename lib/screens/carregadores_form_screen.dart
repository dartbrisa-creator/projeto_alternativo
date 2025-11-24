import 'package:flutter/material.dart';
import 'form_template.dart';

class CarregadoresFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 36)
  static const List<String> _localizacaoOptions = [
    'Local (Root 36): Armazém', 
    'Local (Root 36): Pátio de Carga', 
    'Local (Root 36): Estoque',
    'Local (Root 36): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 55 - Exemplo)
  static const List<String> _tipoOptions = [
    'Transporte de Material Pesado', 
    'Solicitação de Ajudante', 
    'Movimentação de Mobiliário',
    'Outro'
  ];

  const CarregadoresFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // Todos os campos padrão são incluídos (Localização é incluída por padrão)
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true,
      includeAnexo: true,
    );
  }
}