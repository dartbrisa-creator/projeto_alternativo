import 'package:flutter/material.dart';
import 'form_template.dart';

class CopaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 27)
  static const List<String> _localizacaoOptions = [
    'Local (Root 27): Cozinha Principal', 
    'Local (Root 27): Área de Café', 
    'Local (Root 27): Refeitório',
    'Local (Root 27): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 98 - Exemplo)
  static const List<String> _tipoOptions = [
    'Falta de Suprimentos', 
    'Problema com Eletrodoméstico', 
    'Limpeza Insuficiente',
    'Outro (Root 98)'
  ];

  const CopaFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // O formulário de Copa no JSON não possui o campo Urgência
      includeUrgencia: false, 
      
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeAnexo: true,
    );
  }
}