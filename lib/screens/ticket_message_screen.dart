import 'package:flutter/material.dart';

class TicketMessageScreen extends StatefulWidget {
  // ATUALIZADO: ticketId é OBRIGATÓRIO (required)
  final String ticketId; 

  const TicketMessageScreen({super.key, required this.ticketId}); 

  @override
  State<TicketMessageScreen> createState() => _TicketMessageScreenState();
}

class _TicketMessageScreenState extends State<TicketMessageScreen> {
  final TextEditingController _messageController = TextEditingController();
  // Inicializa a lista de mensagens mockadas, contextualizada pelo ID
  late final List<Map<String, String>> _messages;

  @override
  void initState() {
    super.initState();
    // Inicializa a conversa mockada
    _messages = [
      {'sender': 'System', 'text': 'Bem-vindo! Esta é a área de mensagens do ticket ${widget.ticketId}. Status: Novo.'},
      {'sender': 'Técnico', 'text': 'Recebi sua solicitação (ID: ${widget.ticketId}). Você pode confirmar se a porta está destrancada? (Mock Message)'},
    ];
  }


  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    // Adiciona a mensagem do usuário à lista (simulação)
    setState(() {
      _messages.add({'sender': 'Você', 'text': _messageController.text.trim()});
      _messageController.clear();
    });
    
    // Simula uma resposta automática do sistema após um pequeno delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _messages.add({'sender': 'System', 'text': 'Sua mensagem foi entregue ao técnico. Aguardando resposta. (Ticket ${widget.ticketId})'});
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);
    
    // O título agora é sempre contextual
    final String displayTitle = 'Chamado: ${widget.ticketId}';

    return Scaffold(
      appBar: AppBar(
        title: Text(displayTitle, style: const TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
      ),
      body: Column(
        children: <Widget>[
          // 1. ÁREA DE MENSAGENS (ROLÁVEL)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              // Novo: Inverte a lista para que a rolagem fique na parte inferior (comportamento de chat)
              reverse: true, 
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                // Acesso invertido para manter a ordem cronológica visual
                final message = _messages[_messages.length - 1 - index]; 
                final bool isMe = message['sender'] == 'Você';
                
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    margin: const EdgeInsets.symmetric(vertical: 4.0),
                    decoration: BoxDecoration(
                      color: isMe ? greenAccent.withOpacity(0.8) : Colors.grey[300],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(12),
                        topRight: const Radius.circular(12),
                        bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(2),
                        bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          message['sender']!,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: isMe ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          message['text']!,
                          style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 2. INPUT DE MENSAGENS (TECLADO)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  offset: const Offset(0, -2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Digite sua mensagem...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.0),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[200],
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                        ),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (value) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    decoration: BoxDecoration(
                      color: greenAccent,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}