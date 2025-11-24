import 'package:flutter/material.dart';
import 'form_template.dart';

class MarcenariaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Escritório/Sala', 
    'Local (Root 70): Arquivo Morto/Depósito', 
    'Local (Root 70): Cozinha',
    'Local (Root 70): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 50 - Exemplo)
  static const List<String> _tipoOptions = [
    'Reparo de Móvel (Gaveta, Porta)', 
    'Instalação de Prateleiras', 
    'Ajuste de Porta/Batente',
    'Fabricação Sob Medida',
    'Outro (Root 50)'
  ];

  const MarcenariaFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // Campos padrão incluídos
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true, 
      includeAnexo: true,
    );
  }
}