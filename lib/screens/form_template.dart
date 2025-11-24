import 'package:flutter/material.dart';
import '../widgets/anexar_arquivo_widget.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_dropdown_field.dart';

class FormTemplate extends StatefulWidget {
  final String serviceName;
  final List<String> localizacaoOptions;
  final List<String> tipoServicoOptions;
  final List<String> urgenciaOptions;
  
  // Condições de visibilidade baseadas no JSON/GLPI
  final bool includeNomePessoa;
  final bool includeUrgencia;
  final bool includeLocalizacao;
  final bool includeAnexo;
  
  // Builder para campos extras (ex: Tipo Adicional na Vidraçaria)
  final Widget Function(BuildContext, Function(String?))? extraFieldsBuilder;

  const FormTemplate({
    super.key,
    required this.serviceName,
    required this.localizacaoOptions,
    required this.tipoServicoOptions,
    this.urgenciaOptions = const ['3 - Média (Padrão)', '1 - Baixa', '5 - Alta'],
    this.includeNomePessoa = true,
    this.includeUrgencia = true,
    this.includeLocalizacao = true,
    this.includeAnexo = true,
    this.extraFieldsBuilder,
  });

  @override
  State<FormTemplate> createState() => _FormTemplateState();
}

class _FormTemplateState extends State<FormTemplate> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers para campos de texto (TextFormField no CustomTextField)
  final TextEditingController _nomePessoaController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  final TextEditingController _assuntoController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  
  // Variáveis de Estado para Dropdowns
  String? _atendimentoPara;
  String? _localizacao;
  String? _urgencia;
  String? _tipoDetalhamento; 
  String? _extraDropdownValue; // Para armazenar o valor do extraFieldsBuilder

  @override
  void dispose() {
    _nomePessoaController.dispose();
    _telefoneController.dispose();
    _assuntoController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  void _enviarFormulario() {
    if (_formKey.currentState!.validate()) {
      // Aqui, o _formKey.currentState!.validate() garante que os validators
      // dos CustomTextFields e CustomDropdownFields foram executados.
      
      final dados = {
        'Serviço': widget.serviceName,
        'AtendimentoPara': _atendimentoPara,
        // Coleta o texto dos controllers e o valor dos dropdowns
        'NomePessoa': _atendimentoPara == 'Para outra Pessoa' ? _nomePessoaController.text : null,
        'Localização': widget.includeLocalizacao ? _localizacao : 'Não Aplicável',
        'Telefone': _telefoneController.text,
        'Urgência': widget.includeUrgencia ? (_urgencia ?? '3 - Média') : 'Não Aplicável',
        'Tipo': _tipoDetalhamento,
        'Assunto': _assuntoController.text,
        'Descrição': _descricaoController.text,
        'CampoExtra': widget.extraFieldsBuilder != null ? _extraDropdownValue : null,
        // Arquivo anexado precisaria de uma lógica de upload aqui
      };
      
      print('Dados a enviar: $dados');
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Solicitação para ${widget.serviceName} enviada (MOCK)!'),
          backgroundColor: Colors.green,
        ),
      );
      // Navigator.of(context).pop(); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, corrija os erros no formulário.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Solicitar: ${widget.serviceName}'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- SEÇÃO: DADOS GERAIS ---
              const Text('Dados Gerais', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const Divider(),

              // CAMPO 1: Este atendimento é para quem? (Obrigatório)
              CustomDropdownField(
                label: 'Este atendimento é para quem?',
                items: const ['Para mim', 'Para outra Pessoa'],
                isRequired: true,
                initialValue: _atendimentoPara,
                onChanged: (newValue) {
                  setState(() {
                    _atendimentoPara = newValue;
                  });
                },
              ),
              
              // CAMPO 2: Qual o nome desta pessoa? (CONDICIONAL)
              if (_atendimentoPara == 'Para outra Pessoa' && widget.includeNomePessoa)
                CustomTextField(
                  label: 'Qual o nome desta pessoa? (glpiselect)',
                  controller: _nomePessoaController,
                  isRequired: true,
                  onChanged: (value) {}, // O valor já está no controller
                ),

              // CAMPO 3: Localização (Obrigatório, se incluído)
              if (widget.includeLocalizacao)
                CustomDropdownField(
                  label: 'Localização',
                  items: widget.localizacaoOptions,
                  isRequired: true,
                  initialValue: _localizacao,
                  onChanged: (newValue) => _localizacao = newValue,
                ),

              // CAMPO 4: Telefone de Contato (Obrigatório)
              CustomTextField(
                label: 'Telefone de Contato',
                controller: _telefoneController,
                isRequired: true,
                keyboardType: TextInputType.phone,
              ),

              // CAMPO 5: Urgência (Opcional, Padrão 3)
              if (widget.includeUrgencia)
                CustomDropdownField(
                  label: 'Urgência',
                  items: widget.urgenciaOptions,
                  initialValue: _urgencia ?? widget.urgenciaOptions.first,
                  onChanged: (newValue) => _urgencia = newValue,
                  isRequired: false, 
                ),

              const SizedBox(height: 20.0),

              // --- SEÇÃO: DETALHAMENTO ---
              const Text('Detalhamento', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const Divider(),

              // CAMPO 6: Tipo (Dropdown Específico do Serviço) (Obrigatório)
              CustomDropdownField(
                label: 'Tipo',
                items: widget.tipoServicoOptions,
                isRequired: true,
                initialValue: _tipoDetalhamento,
                onChanged: (newValue) => _tipoDetalhamento = newValue,
              ),
              
              // CAMPO 7: Assunto (Obrigatório)
              CustomTextField(
                label: 'Assunto',
                controller: _assuntoController,
                isRequired: true,
              ),

              // CAMPO 8: Descrição (Textarea) (Obrigatório)
              CustomTextField(
                label: 'Descrição',
                controller: _descricaoController,
                helperText: '(Indicar o local e o ocorrido)',
                isRequired: true,
                maxLines: 5,
              ),
              
              // CAMPO EXTRA (Para Vidraçaria ou outros com mais campos)
              if (widget.extraFieldsBuilder != null)
                widget.extraFieldsBuilder!(context, (newValue) {
                  // Captura o valor do campo extra, se for um dropdown (ex: Vidraçaria)
                  _extraDropdownValue = newValue;
                }),

              // CAMPO 9: Anexar Arquivo (Opcional)
              if (widget.includeAnexo)
                const AnexarArquivoWidget(), 
              
              const SizedBox(height: 40.0),
              
              // BOTÃO DE ENVIO
              ElevatedButton(
                onPressed: _enviarFormulario,
                child: const Text('ENVIAR SOLICITAÇÃO'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}