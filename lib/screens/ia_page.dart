import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/personagem.dart';
import '../services/ai_service.dart';
import '../services/historico_ia_service.dart';
import '../services/personagem_service.dart';

class _MensagemChat {
  final String pergunta;
  String resposta = '';
  String? erro;

  _MensagemChat({required this.pergunta});
}

/// Assistente de D&D com Gemini.
/// Mantém a sessão ativa ao navegar entre telas e salva no histórico
/// manualmente ("Encerrar e salvar") ou ao sair do aplicativo.
class IaPage extends StatefulWidget {
  const IaPage({super.key});

  @override
  State<IaPage> createState() => _IaPageState();
}

class _IaPageState extends State<IaPage>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final _service = AiService();
  final _historico = HistoricoIaService();
  final _personagemService = PersonagemService();
  late final Stream<List<Personagem>> _personagensStream = _personagemService.listar();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  StreamSubscription<String>? _sub;

  List<Personagem> _personagens = [];
  String? _contextoId; // personagem usado como contexto (opcional)

  final List<_MensagemChat> _mensagens = [];
  bool _carregando = false;
  bool _sessaoSalva = false;

  static const _sugestoes = [
    'Como funciona um teste de resistência?',
    'Qual classe é boa para iniciantes?',
    'Explique vantagem e desvantagem',
    'Como calcular o modificador de atributo?',
  ];

  @override
  bool get wantKeepAlive => true;

  bool get _temConteudo => _mensagens.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _salvarSessaoNoHistorico(silencioso: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _montarPromptComHistorico(String novaPergunta, Personagem? contexto) {
    final buf = StringBuffer();
    if (contexto != null) {
      buf.writeln('Contexto - meu personagem de D&D 5e:');
      buf.writeln(contexto.resumo());
      buf.writeln();
    }
    if (_mensagens.isNotEmpty) {
      buf.writeln('Histórico desta conversa:');
      for (final m in _mensagens) {
        if (m.resposta.isNotEmpty) {
          buf.writeln('Jogador: ${m.pergunta}');
          buf.writeln('Assistente: ${m.resposta}');
        }
      }
      buf.writeln();
    }
    buf.write('Pergunta atual: $novaPergunta');
    return buf.toString();
  }

  Future<void> _enviar([String? texto]) async {
    final pergunta = (texto ?? _textController.text).trim();
    if (pergunta.isEmpty || _carregando) return;

    final contexto = _personagens.where((p) => p.id == _contextoId).firstOrNull;
    final prompt = _montarPromptComHistorico(pergunta, contexto);

    await _sub?.cancel();
    _textController.clear();
    if (mounted) FocusScope.of(context).unfocus();

    final msg = _MensagemChat(pergunta: pergunta);
    setState(() {
      _mensagens.add(msg);
      _carregando = true;
      _sessaoSalva = false;
    });
    _rolarParaFim();

    _sub = _service.gerarEmStream(prompt).listen(
      (pedaco) {
        setState(() => msg.resposta += pedaco);
        _rolarParaFim();
      },
      onError: (Object e) => setState(() {
        msg.erro = _mensagemErro(e);
        _carregando = false;
      }),
      onDone: () => setState(() => _carregando = false),
      cancelOnError: true,
    );
  }

  void _rolarParaFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _salvarSessaoNoHistorico({bool silencioso = false}) async {
    final validas = _mensagens.where((m) => m.resposta.isNotEmpty).toList();
    if (validas.isEmpty || _sessaoSalva) return;

    final contexto = _personagens.where((p) => p.id == _contextoId).firstOrNull;
    final perguntaResumo = validas.length == 1
        ? validas.first.pergunta
        : '${validas.first.pergunta} (+${validas.length - 1} mensagens)';
    final respostaCompleta = validas.length == 1
        ? validas.first.resposta
        : validas
            .map((m) => 'Você: ${m.pergunta}\n\nIA: ${m.resposta}')
            .join('\n\n---\n\n');

    try {
      await _historico.salvar(
        pergunta: perguntaResumo,
        resposta: respostaCompleta,
        origem: 'assistente',
        personagemId: contexto?.id,
        personagemNome: contexto?.nome,
      );
      _sessaoSalva = true;
      if (!silencioso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conversa salva no histórico!')),
        );
      }
    } catch (e) {
      if (!silencioso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar no histórico: $e')),
        );
      }
    }
  }

  Future<void> _encerrarESalvar() async {
    if (_carregando) await _parar();
    await _salvarSessaoNoHistorico();
    if (mounted) {
      setState(() {
        _mensagens.clear();
        _sessaoSalva = false;
      });
    }
  }

  void _limparSemSalvar() {
    if (_carregando) _parar();
    setState(() {
      _mensagens.clear();
      _sessaoSalva = false;
    });
  }

  Future<void> _parar() async {
    await _sub?.cancel();
    _sub = null;
    if (mounted) setState(() => _carregando = false);
  }

  void _copiar(String texto) {
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resposta copiada')),
    );
  }

  String _mensagemErro(Object e) {
    final msg = e.toString();
    final lower = msg.toLowerCase();
    if (lower.contains('high demand') || lower.contains('overloaded') || lower.contains('503')) {
      return 'Os servidores da IA estão sobrecarregados no momento. '
          'Tente novamente em alguns segundos.';
    }
    if (msg.contains('quota') || msg.contains('429')) {
      return 'Limite de requisições atingido. Tente novamente em instantes.';
    }
    if (msg.contains('network') || msg.contains('SocketException')) {
      return 'Sem conexão com a internet';
    }
    return 'Erro ao gerar resposta: $msg';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final baseTheme = Theme.of(context);
    final chatTheme = baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamily: GoogleFonts.roboto().fontFamily,
      ),
    );

    return Theme(
      data: chatTheme,
      child: Scaffold(
        body: Column(
          children: [
            _buildContexto(),
            if (_temConteudo) _buildBarraSessao(chatTheme),
            if (_carregando) const LinearProgressIndicator(),
            Expanded(child: _temConteudo ? _buildConversa(chatTheme) : _buildVazio(chatTheme)),
            _buildCampoPrompt(),
          ],
        ),
      ),
    );
  }

  Widget _buildBarraSessao(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            'Chat ativo (${_mensagens.length} ${_mensagens.length == 1 ? "mensagem" : "mensagens"})',
            style: theme.textTheme.bodySmall,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: const Text('Descartar'),
                onPressed: _limparSemSalvar,
              ),
              const SizedBox(width: 4),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Encerrar e salvar'),
                onPressed: _encerrarESalvar,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContexto() {
    return StreamBuilder<List<Personagem>>(
      stream: _personagensStream,
      builder: (context, snapshot) {
        _personagens = snapshot.data ?? _personagens;
        final valor = _personagens.any((p) => p.id == _contextoId) ? _contextoId : null;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: DropdownButton<String?>(
            isExpanded: true,
            value: valor,
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Pergunta geral (sem personagem)'),
              ),
              for (final p in _personagens)
                DropdownMenuItem<String?>(
                  value: p.id,
                  child: Text('Sobre: ${p.nome}'),
                ),
            ],
            onChanged: _carregando ? null : (v) => setState(() => _contextoId = v),
          ),
        );
      },
    );
  }

  Widget _buildVazio(ThemeData theme) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              'Pergunte sobre regras, classes e escolhas',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final s in _sugestoes)
                  ActionChip(label: Text(s), onPressed: () => _enviar(s)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversa(ThemeData theme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _mensagens.length,
      itemBuilder: (context, i) {
        final m = _mensagens[i];
        final ehUltima = i == _mensagens.length - 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(m.pergunta),
                ),
              ),
              const SizedBox(height: 10),
              if (m.erro != null)
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      m.erro!,
                      style: TextStyle(color: theme.colorScheme.onErrorContainer),
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.resposta.isEmpty && _carregando && ehUltima)
                          const Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 12),
                              Text('Pensando...'),
                            ],
                          )
                        else
                          SelectableText(m.resposta),
                        if ((!_carregando || !ehUltima) && m.resposta.isNotEmpty)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              icon: const Icon(Icons.copy, size: 18),
                              label: const Text('Copiar'),
                              onPressed: () => _copiar(m.resposta),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCampoPrompt() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                enabled: !_carregando,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _enviar(),
                decoration: InputDecoration(
                  hintText: 'Escreva sua pergunta...',
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _carregando
                ? IconButton.filledTonal(
                    tooltip: 'Parar',
                    icon: const Icon(Icons.stop),
                    onPressed: _parar,
                  )
                : IconButton.filled(
                    tooltip: 'Enviar',
                    icon: const Icon(Icons.send),
                    onPressed: () => _enviar(),
                  ),
          ],
        ),
      ),
    );
  }
}
