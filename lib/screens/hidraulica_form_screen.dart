import 'package:flutter/material.dart';
import 'form_template.dart';

class HidraulicaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Banheiro Social', 
    'Local (Root 70): Cozinha Industrial', 
    'Local (Root 70): Área de Serviço/Lavanderia',
    'Local (Root 70): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 30 - Exemplo)
  static const List<String> _tipoOptions = [
    'Vazamento', 
    'Entupimento', 
    'Reparo de Torneira/Registro',
    'Instalação de Novo Ponto',
    'Outro (Root 30)'
  ];

  const HidraulicaFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // Todos os campos padrão são incluídos e obrigatórios (Localização, Telefone, Tipo, Assunto, Descrição)
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true, // A Urgência é opcional (default 3)
      includeAnexo: true,
    );
  }
}