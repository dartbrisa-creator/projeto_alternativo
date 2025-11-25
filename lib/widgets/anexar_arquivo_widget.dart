import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart'; 
import 'dart:io' show File; 

class AnexarArquivoWidget extends StatefulWidget {
  // NOVO: Adiciona um callback para notificar o formulário pai sobre o arquivo selecionado.
  final ValueChanged<PlatformFile?> onFileSelected;

  const AnexarArquivoWidget({
    super.key,
    required this.onFileSelected, // O callback agora é obrigatório
  });

  @override
  State<AnexarArquivoWidget> createState() => _AnexarArquivoWidgetState();
}

class _AnexarArquivoWidgetState extends State<AnexarArquivoWidget> {
  // Variável para armazenar as informações do arquivo selecionado
  PlatformFile? _arquivoSelecionado;
  
  // Instância do ImagePicker
  final ImagePicker _picker = ImagePicker();

  // Função para abrir o seletor de arquivos
  Future<void> _selecionarArquivo() async {
    FilePickerResult? resultado = await FilePicker.platform.pickFiles(
      type: FileType.any, 
      allowMultiple: false, 
    );

    if (resultado != null) {
      setState(() {
        _arquivoSelecionado = resultado.files.first;
      });
      // Chama o callback
      widget.onFileSelected(_arquivoSelecionado); 
    } else {
      // Se o usuário cancelar, garante que o estado e o callback sejam limpos.
      setState(() {
        _arquivoSelecionado = null;
      });
      widget.onFileSelected(null);
    }
  }

  // Função para abrir a câmera
  Future<void> _tirarFoto() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80, 
    );

    if (foto != null) {
      try {
        final file = File(foto.path);
        final int size = await file.length();
        
        final PlatformFile arquivoFoto = PlatformFile(
          name: foto.name,
          path: foto.path,
          size: size,
          bytes: null,
        );
        
        setState(() {
          _arquivoSelecionado = arquivoFoto;
        });
        // Chama o callback
        widget.onFileSelected(_arquivoSelecionado); 

      } catch (e) {
        debugPrint('Erro ao processar foto: $e');
        widget.onFileSelected(null);
      }
    }
  }

  // Helper para formatar o tamanho do arquivo
  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    // Estilo do texto para o título do campo
    const titleStyle = TextStyle(fontWeight: FontWeight.w600, color: Colors.black87);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Título do Campo
          const Text('Anexar Arquivo', style: titleStyle),
          
          // Sub-título/Ajuda
          const Padding(
            padding: EdgeInsets.only(top: 4.0),
            child: Text('Se necessário, anexe arquivo aqui ou tire uma foto.', 
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          
          const SizedBox(height: 8.0),
          
          // Área de Ações: Câmera + Seleção de Arquivo
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // 1. BOTÃO DA CÂMERA
              GestureDetector(
                onTap: _tirarFoto,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                  margin: const EdgeInsets.only(right: 8.0),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey, 
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                    color: Colors.grey[50],
                  ),
                  child: const Icon(
                    Icons.camera_alt, 
                    color: Colors.black54,
                  ),
                ),
              ),

              // 2. CAMPO PRINCIPAL DE SELEÇÃO DE ARQUIVO
              Expanded(
                child: GestureDetector(
                  onTap: _selecionarArquivo,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _arquivoSelecionado != null ? Colors.green : Colors.grey,
                        width: _arquivoSelecionado != null ? 2.0 : 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                      color: Colors.grey[50],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        // Nome e Status do Arquivo
                        Expanded(
                          child: Text(
                            _arquivoSelecionado != null
                                ? 'Arquivo Selecionado: ${_arquivoSelecionado!.name}'
                                : 'Clique para selecionar um arquivo',
                            style: TextStyle(
                              color: _arquivoSelecionado != null ? Colors.black : Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        
                        // Ícone de Anexo ou Check
                        Icon(
                          _arquivoSelecionado != null ? Icons.check_circle : Icons.attach_file,
                          color: _arquivoSelecionado != null ? Colors.green : Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Informação do Arquivo (Tamanho)
          if (_arquivoSelecionado != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 4.0),
              child: Text(
                'Tamanho: ${_formatFileSize(_arquivoSelecionado!.size)}',
                style: const TextStyle(fontSize: 12, color: Colors.green),
              ),
            ),
        ],
      ),
    );
  }
}