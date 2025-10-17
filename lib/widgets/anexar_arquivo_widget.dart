// ARQUIVO: lib/widgets/anexar_arquivo_widget.dart

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

// Opcional: Se você ainda não adicionou o pacote, inclua-o no pubspec.yaml:
// dependencies:
//   file_picker: ^6.1.1 

class AnexarArquivoWidget extends StatefulWidget {
  // Você pode adicionar um callback para notificar o formulário pai
  // sobre o arquivo selecionado, se necessário.
  // final ValueChanged<PlatformFile?>? onFileSelected;

  const AnexarArquivoWidget({
    super.key,
    // this.onFileSelected,
  });

  @override
  State<AnexarArquivoWidget> createState() => _AnexarArquivoWidgetState();
}

class _AnexarArquivoWidgetState extends State<AnexarArquivoWidget> {
  // Variável para armazenar as informações do arquivo selecionado
  PlatformFile? _arquivoSelecionado;

  // Função para abrir o seletor de arquivos
  Future<void> _selecionarArquivo() async {
    // Abre o seletor. Pode-se usar FileType.image, FileType.video, FileType.custom, etc.
    FilePickerResult? resultado = await FilePicker.platform.pickFiles(
      type: FileType.any, // Permite qualquer tipo de arquivo
      allowMultiple: false, // Permite selecionar apenas um arquivo
    );

    if (resultado != null) {
      // Se um arquivo foi selecionado
      setState(() {
        _arquivoSelecionado = resultado.files.first;
      });
      // if (widget.onFileSelected != null) {
      //   widget.onFileSelected!(_arquivoSelecionado);
      // }
    } else {
      // O usuário cancelou a seleção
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
            child: Text('Se necessário, anexe arquivo aqui.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          
          const SizedBox(height: 8.0),
          
          // Área Clicável (Visualmente se parece com um campo de input)
          GestureDetector(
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