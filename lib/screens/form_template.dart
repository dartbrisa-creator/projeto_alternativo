import 'package:flutter/material.dart';
import '../widgets/anexar_arquivo_widget.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_dropdown_field.dart';
import 'package:provider/provider.dart'; 
import '../state/app_state.dart'; 
import 'package:file_picker/file_picker.dart'; // NOVO: Para usar PlatformFile no callback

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
  
  // Controllers para campos de texto 
  final TextEditingController _nomePessoaController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  final TextEditingController _assuntoController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  
  // Variáveis de Estado para Dropdowns
  String? _atendimentoPara;
  String? _localizacao;
  String? _urgencia;
  String? _tipoDetalhamento; 
  String? _extraDropdownValue; 
  
  // NOVO: Variáveis para armazenar o anexo
  String? _anexoPath;
  String? _anexoName;


  @override
  void dispose() {
    _nomePessoaController.dispose();
    _telefoneController.dispose();
    _assuntoController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }
  
  // NOVO: Callback para receber os dados do anexo
  void _onAnexoSelected(PlatformFile? file) {
    setState(() {
      _anexoPath = file?.path;
      _anexoName = file?.name;
    });
  }


  void _enviarFormulario() async { 
    if (_formKey.currentState!.validate()) {
      // 1. Acessa o AppState
      final appState = Provider.of<AppState>(context, listen: false); 
      
      // 2. Monta o mapa de dados, incluindo os campos de anexo
      final dados = {
        'serviceName': widget.serviceName, 
        'atendimentoPara': _atendimentoPara ?? 'Para mim',
        'nomePessoa': _atendimentoPara == 'Para outra Pessoa' && widget.includeNomePessoa ? _nomePessoaController.text : null,
        'localizacao': widget.includeLocalizacao ? (_localizacao ?? 'Não Informado') : 'Não Aplicável',
        'telefone': _telefoneController.text,
        'urgencia': widget.includeUrgencia ? (_urgencia ?? '3 - Média (Padrão)') : null,
        'tipo': _tipoDetalhamento ?? '', 
        'assunto': _assuntoController.text, 
        'descricao': _descricaoController.text, 
        'anexoPath': _anexoPath, // NOVO
        'anexoName': _anexoName, // NOVO
        'CampoExtra': widget.extraFieldsBuilder != null ? _extraDropdownValue : null, 
      };
      
      print('Dados a enviar: $dados');
      
      // 3. Chama o AppState para submeter o ticket
      final String message = await appState.submitTicket(dados); 
      
      // 4. Exibe o resultado e volta
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: message.contains('sucesso') ? Colors.green : Colors.orange,
        ),
      );
      Navigator.of(context).pop(); 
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
                AnexarArquivoWidget(
                  onFileSelected: _onAnexoSelected, // NOVO: Passando o callback
                ), 
              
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