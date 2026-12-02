import 'package:flutter/material.dart';
import '../components/ajuda_ia_sheet.dart';
import '../components/editor.dart';
import '../core/dnd_regras.dart';
import '../models/personagem.dart';
import '../services/dnd_api_service.dart';
import '../services/personagem_service.dart';

/// Criação e edição de ficha (CREATE / UPDATE).
class PersonagemFormPage extends StatefulWidget {
  final Personagem? personagem; // null = novo
  const PersonagemFormPage({super.key, this.personagem});

  @override
  State<PersonagemFormPage> createState() => _PersonagemFormPageState();
}

class _PersonagemFormPageState extends State<PersonagemFormPage> {
  static const String _opcaoPersonalizada = '__personalizado__';

  final _formKey = GlobalKey<FormState>();
  final _api = DndApiService();
  final _service = PersonagemService();

  final _nome = TextEditingController();
  final _subclasseCustom = TextEditingController();
  final _antecedenteCustom = TextEditingController();
  final _equipamento = TextEditingController();
  final _talentos = TextEditingController();
  final _historia = TextEditingController();
  final _pvMax = TextEditingController(text: '10');
  final _ca = TextEditingController(text: '10');
  final _deslocamento = TextEditingController(text: '30');
  final _buscaMagia = TextEditingController();
  final _magiaCustomNome = TextEditingController();

  List<ItemApi> _racas = [];
  List<ItemApi> _classes = [];
  List<ItemApi> _subclasses = [];
  List<ItemApi> _alinhamentos = [];
  List<MagiaApi> _magiasApi = [];

  String? _raca;
  String? _classe;
  String? _subclasseSelecionada; // nome da API ou _opcaoPersonalizada
  String? _antecedenteSelecionado; // nome sugerido ou _opcaoPersonalizada
  AntecedentePredefinido? _ultimoAntecedenteAplicado;
  String? _alinhamento;
  int _nivel = 1;
  int? _dadoVida;
  String _bonusRacial = '';
  Map<String, int> _atributos = {for (final k in DndRegras.chavesAtributos) k: 10};
  final Set<String> _pericias = {};

  // Magias
  bool _conjurador = false;
  bool _carregandoMagias = false;
  bool _mostrarTodosCirculos = false;
  int _magiaCustomCirculo = 1;
  Map<int, int> _espacosMagiaMax = {};
  final Set<String> _magiasSelecionadas = {};

  bool _carregandoApi = true;
  String? _erroApi;
  bool _salvando = false;

  bool get _editando => widget.personagem != null;

  String get _subclasseEfetiva {
    if (_subclasseSelecionada == _opcaoPersonalizada) {
      return _subclasseCustom.text.trim();
    }
    return _subclasseSelecionada ?? '';
  }

  String get _antecedenteEfetivo {
    if (_antecedenteSelecionado == _opcaoPersonalizada) {
      return _antecedenteCustom.text.trim();
    }
    return _antecedenteSelecionado ?? '';
  }

  @override
  void initState() {
    super.initState();
    final p = widget.personagem;
    if (p != null) {
      _nome.text = p.nome;
      _equipamento.text = p.equipamento;
      _talentos.text = p.talentos;
      _historia.text = p.historia;
      _pvMax.text = '${p.pvMax}';
      _ca.text = '${p.ca}';
      _deslocamento.text = '${p.deslocamento}';
      _raca = p.raca.isEmpty ? null : p.raca;
      _classe = p.classe.isEmpty ? null : p.classe;
      _alinhamento = p.alinhamento.isEmpty ? null : p.alinhamento;
      _nivel = p.nivel;
      _atributos = Map.of(p.atributos);
      _pericias.addAll(p.pericias);
      _conjurador = p.conjurador;
      _espacosMagiaMax = Map.of(p.espacosMagiaMax);
      _magiasSelecionadas.addAll(p.magias);

      if (p.subclasse.isNotEmpty) {
        _subclasseSelecionada = _opcaoPersonalizada;
        _subclasseCustom.text = p.subclasse;
      }

      if (p.antecedente.isNotEmpty) {
        final pre = DndRegras.buscarAntecedente(p.antecedente);
        if (pre != null) {
          _antecedenteSelecionado = pre.nome;
          _ultimoAntecedenteAplicado = pre;
        } else {
          _antecedenteSelecionado = _opcaoPersonalizada;
          _antecedenteCustom.text = p.antecedente;
        }
      }
    }
    _carregarApi();
  }

  @override
  void dispose() {
    for (final c in [
      _nome,
      _subclasseCustom,
      _antecedenteCustom,
      _equipamento,
      _talentos,
      _historia,
      _pvMax,
      _ca,
      _deslocamento,
      _buscaMagia,
      _magiaCustomNome,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _carregarApi() async {
    setState(() {
      _carregandoApi = true;
      _erroApi = null;
    });
    try {
      final r = await Future.wait([
        _api.listar('races'),
        _api.listar('classes'),
        _api.listar('alignments'),
      ]);
      _racas = r[0];
      _classes = r[1];
      _alinhamentos = r[2];
      final c = _classes.where((i) => i.nome == _classe).firstOrNull;
      if (c != null) {
        final det = await _api.detalhe('classes', c.index);
        _dadoVida = det['hit_die'] as int?;
        await _carregarSubclasses(c.index);
        if (_conjurador) {
          await _carregarMagiasApi();
        }
      }
    } catch (e) {
      _erroApi = 'Não foi possível carregar os dados da API de D&D: $e';
    }
    if (mounted) setState(() => _carregandoApi = false);
  }

  Future<void> _carregarSubclasses(String classIndex) async {
    try {
      final subs = await _api.listarSubclasses(classIndex);
      if (!mounted) return;
      setState(() {
        _subclasses = subs;
        // Se estava em modo customizado mas o nome bate com a lista da API, vincula ao dropdown.
        final atual = _subclasseEfetiva;
        if (atual.isNotEmpty && subs.any((s) => s.nome == atual)) {
          _subclasseSelecionada = atual;
          _subclasseCustom.clear();
        }
      });
    } catch (_) {
      // Usuário ainda pode digitar subclasse personalizada.
    }
  }

  Future<void> _carregarMagiasApi() async {
    final classIdx = DndRegras.classeParaApiMagias(
      _classe ?? '',
      subclasse: _subclasseEfetiva,
    );
    if (classIdx == null) {
      if (mounted) setState(() => _magiasApi = []);
      return;
    }
    setState(() => _carregandoMagias = true);
    try {
      final lista = await _api.listarMagiasClasse(classIdx);
      lista.sort((a, b) {
        final cmp = a.nivel.compareTo(b.nivel);
        return cmp != 0 ? cmp : a.nome.compareTo(b.nome);
      });
      if (mounted) setState(() => _magiasApi = lista);
    } catch (_) {
      // Usuário ainda pode adicionar magias personalizadas.
    } finally {
      if (mounted) setState(() => _carregandoMagias = false);
    }
  }

  void _atualizarConjuracaoAutomatica({bool forcarCalculoEspacos = true}) {
    final ehConj = DndRegras.ehClasseConjuradora(
      _classe ?? '',
      subclasse: _subclasseEfetiva,
    );
    setState(() {
      _conjurador = ehConj;
      if (forcarCalculoEspacos) {
        _espacosMagiaMax = ehConj
            ? DndRegras.calcularEspacosMagia(
                classe: _classe ?? '',
                subclasse: _subclasseEfetiva,
                nivel: _nivel,
              )
            : {};
      }
    });
    if (ehConj) {
      _carregarMagiasApi();
    } else {
      setState(() => _magiasApi = []);
    }
  }

  Future<void> _aoMudarRaca(String? nome) async {
    setState(() {
      _raca = nome;
      _bonusRacial = '';
    });
    final item = _racas.where((r) => r.nome == nome).firstOrNull;
    if (item == null) return;
    try {
      final d = await _api.detalhe('races', item.index);
      final bonus = (d['ability_bonuses'] as List? ?? [])
          .map((b) {
            final chave = DndRegras.apiParaChave[b['ability_score']['index']];
            return chave == null ? null : '${DndRegras.siglas[chave]} +${b['bonus']}';
          })
          .whereType<String>()
          .join(', ');
      if (!mounted) return;
      setState(() {
        _bonusRacial = bonus;
        if (d['speed'] != null) _deslocamento.text = '${d['speed']}';
      });
    } catch (_) {}
  }

  Future<void> _aoMudarClasse(String? nome) async {
    setState(() {
      _classe = nome;
      _dadoVida = null;
      _subclasses = [];
      _subclasseSelecionada = null;
      _subclasseCustom.clear();
    });
    _atualizarConjuracaoAutomatica();
    final item = _classes.where((c) => c.nome == nome).firstOrNull;
    if (item == null) return;
    try {
      final d = await _api.detalhe('classes', item.index);
      if (mounted) setState(() => _dadoVida = d['hit_die'] as int?);
      await _carregarSubclasses(item.index);
    } catch (_) {}
  }

  void _aoMudarSubclasse(String? valor) {
    setState(() {
      _subclasseSelecionada = valor;
      if (valor != _opcaoPersonalizada) {
        _subclasseCustom.clear();
      }
    });
    _atualizarConjuracaoAutomatica();
  }

  String _removerTrecho(String textoAtual, String trecho) {
    if (trecho.isEmpty) return textoAtual;
    var resultado = textoAtual;
    resultado = resultado.replaceAll('\n• $trecho', '');
    resultado = resultado.replaceAll('• $trecho\n', '');
    resultado = resultado.replaceAll('$trecho\n• ', '');
    resultado = resultado.replaceAll(trecho, '');
    return resultado.trim();
  }

  void _aoMudarAntecedente(String? valor) {
    setState(() {
      if (_ultimoAntecedenteAplicado != null) {
        final ant = _ultimoAntecedenteAplicado!;
        _pericias.removeAll(ant.pericias);
        _equipamento.text = _removerTrecho(_equipamento.text, ant.equipamento);
        _talentos.text = _removerTrecho(_talentos.text, ant.talento);
        _ultimoAntecedenteAplicado = null;
      }

      _antecedenteSelecionado = valor;
      if (valor != _opcaoPersonalizada) {
        _antecedenteCustom.clear();
      }
    });

    if (valor == null || valor == _opcaoPersonalizada) return;
    final pre = DndRegras.buscarAntecedente(valor);
    if (pre == null) return;

    setState(() {
      _ultimoAntecedenteAplicado = pre;
      _pericias.addAll(pre.pericias);

      if (_equipamento.text.trim().isEmpty) {
        _equipamento.text = pre.equipamento;
      } else if (!_equipamento.text.contains(pre.equipamento)) {
        _equipamento.text = '${_equipamento.text.trim()}\n• ${pre.equipamento}';
      }

      if (_talentos.text.trim().isEmpty) {
        _talentos.text = pre.talento;
      } else if (!_talentos.text.contains(pre.talento)) {
        _talentos.text = '${_talentos.text.trim()}\n• ${pre.talento}';
      }
    });

    _aviso(
      'Antecedente ${pre.nome} aplicado: perícias, itens e talento preenchidos (editáveis).',
    );
  }

  void _calcularPv() {
    if (_dadoVida == null) {
      _aviso('Escolha uma classe primeiro.');
      return;
    }
    final pv = DndRegras.calcularPv(
      dadoVida: _dadoVida!,
      nivel: _nivel,
      modCon: DndRegras.modificador(_atributos['con']!),
    );
    setState(() => _pvMax.text = '$pv');
  }

  Personagem _montar() {
    final pvMax = int.tryParse(_pvMax.text) ?? 1;
    final atual = widget.personagem?.pvAtual ?? pvMax;
    final usadosAnteriores = widget.personagem?.espacosMagiaUsados ?? const {};
    final usadosValidados = <int, int>{};
    for (final e in _espacosMagiaMax.entries) {
      final u = usadosAnteriores[e.key] ?? 0;
      if (u > 0) {
        usadosValidados[e.key] = u > e.value ? e.value : u;
      }
    }

    return Personagem(
      id: widget.personagem?.id,
      nome: _nome.text.trim(),
      raca: _raca ?? '',
      classe: _classe ?? '',
      subclasse: _subclasseEfetiva,
      antecedente: _antecedenteEfetivo,
      alinhamento: _alinhamento ?? '',
      nivel: _nivel,
      atributos: Map.of(_atributos),
      pvMax: pvMax,
      pvAtual: atual > pvMax ? pvMax : atual,
      ca: int.tryParse(_ca.text) ?? 10,
      deslocamento: int.tryParse(_deslocamento.text) ?? 30,
      pericias: _pericias.toList()..sort(),
      equipamento: _equipamento.text.trim(),
      talentos: _talentos.text.trim(),
      historia: _historia.text.trim(),
      conjurador: _conjurador,
      espacosMagiaMax: Map.of(_espacosMagiaMax),
      espacosMagiaUsados: usadosValidados,
      magias: _magiasSelecionadas.toList()..sort(),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      _aviso('Verifique os campos obrigatórios na aba Geral.');
      return;
    }
    setState(() => _salvando = true);
    try {
      final p = _montar();
      if (_editando) {
        await _service.atualizar(p);
      } else {
        await _service.criar(p);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _aviso('Erro ao salvar: $e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  void _pedirIa() {
    final p = _montar();
    final verbo = _editando ? 'revisando' : 'criando';
    pedirAjudaIa(
      context,
      titulo: 'Sugestões da IA',
      pergunta: 'Sugestões para a ficha${p.nome.isEmpty ? "" : " de ${p.nome}"}',
      origem: 'criacao',
      personagemId: p.id,
      personagemNome: p.nome.isEmpty ? null : p.nome,
      prompt: 'Estou $verbo um personagem de D&D 5e. Dados atuais:\n'
          '${p.resumo()}\n\n'
          'Com base nisso: 1) sugira ajustes na distribuição de atributos '
          '(conjunto padrão 15, 14, 13, 12, 10, 8); 2) indique perícias '
          'recomendadas e quantas posso escolher; 3) sugira equipamento '
          'inicial e magias (se conjurador); 4) dê ideias de antecedente e personalidade. Explique '
          'cada escolha em poucas frases, para um iniciante.',
    );
  }

  void _aviso(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  String? _validaInt(String? v, {int min = 0}) {
    final n = int.tryParse(v ?? '');
    return (n == null || n < min) ? 'Número inválido' : null;
  }

  Widget _dropdown({
    required String rotulo,
    required List<ItemApi> itens,
    required String? valor,
    required ValueChanged<String?> onChanged,
    bool obrigatorio = true,
  }) {
    final existe = itens.any((i) => i.nome == valor);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<String>(
        // ignore: deprecated_member_use
        value: existe ? valor : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: rotulo),
        items: [
          for (final i in itens) DropdownMenuItem(value: i.nome, child: Text(i.nome)),
        ],
        onChanged: onChanged,
        validator: (v) => (obrigatorio && v == null) ? 'Escolha uma opção' : null,
      ),
    );
  }

  Widget _campoNumero(String rotulo, TextEditingController c, {int min = 0}) {
    return TextFormField(
      controller: c,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: rotulo),
      validator: (v) => _validaInt(v, min: min),
    );
  }

  Widget _linhaAtributo(String k) {
    final valor = _atributos[k]!;
    return Row(
      children: [
        SizedBox(width: 110, child: Text(DndRegras.nomes[k]!)),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: valor > 1 ? () => setState(() => _atributos[k] = valor - 1) : null,
        ),
        SizedBox(
          width: 34,
          child: Text('$valor',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: valor < 30 ? () => setState(() => _atributos[k] = valor + 1) : null,
        ),
        SizedBox(
          width: 38,
          child: Text(DndRegras.formatarMod(DndRegras.modificador(valor))),
        ),
        IconButton(
          tooltip: 'Rolar 4d6 (descarta o menor)',
          icon: const Icon(Icons.casino_outlined),
          onPressed: () => setState(() => _atributos[k] = DndRegras.rolar4d6()),
        ),
      ],
    );
  }

  String _formatarRotuloMagia(MagiaApi m) =>
      m.nivel == 0 ? 'Truque: ${m.nome}' : '${m.nivel}º: ${m.nome}';

  void _alternarMagia(String rotulo) {
    setState(() {
      if (_magiasSelecionadas.contains(rotulo)) {
        _magiasSelecionadas.remove(rotulo);
      } else {
        _magiasSelecionadas.add(rotulo);
      }
    });
  }

  void _adicionarMagiaPersonalizada() {
    final nome = _magiaCustomNome.text.trim();
    if (nome.isEmpty) return;
    final rotulo = _magiaCustomCirculo == 0
        ? 'Truque: $nome'
        : '$_magiaCustomCirculoº: $nome';
    setState(() {
      _magiasSelecionadas.add(rotulo);
      _magiaCustomNome.clear();
    });
  }

  Widget _abaGeral(ThemeData theme) {
    final existeSub = _subclasses.any((s) => s.nome == _subclasseSelecionada);
    final valorSub = _subclasseSelecionada == _opcaoPersonalizada
        ? _opcaoPersonalizada
        : (existeSub ? _subclasseSelecionada : null);

    final existeAnt = DndRegras.antecedentesSugeridos
        .any((a) => a.nome == _antecedenteSelecionado);
    final valorAnt = _antecedenteSelecionado == _opcaoPersonalizada
        ? _opcaoPersonalizada
        : (existeAnt ? _antecedenteSelecionado : null);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        Editor(_nome, 'Nome do personagem', 'Ex.: Thorin', icone: Icons.person),
        _dropdown(
          rotulo: 'Raça',
          itens: _racas,
          valor: _raca,
          onChanged: _aoMudarRaca,
        ),
        if (_bonusRacial.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Bônus de atributo da raça: $_bonusRacial (some aos atributos na aba Atributos)',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        _dropdown(
          rotulo: 'Classe',
          itens: _classes,
          valor: _classe,
          onChanged: _aoMudarClasse,
        ),
        if (_dadoVida != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Dado de vida da classe: d$_dadoVida',
                style: theme.textTheme.bodyMedium),
          ),

        // Subclasse (sugerida da API + opção personalizada)
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: valorSub,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Subclasse (opcional)'),
            items: [
              for (final s in _subclasses)
                DropdownMenuItem(value: s.nome, child: Text(s.nome)),
              const DropdownMenuItem(
                value: _opcaoPersonalizada,
                child: Text('Outra / Personalizada'),
              ),
            ],
            onChanged: _aoMudarSubclasse,
          ),
        ),
        if (_subclasseSelecionada == _opcaoPersonalizada)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextFormField(
              controller: _subclasseCustom,
              decoration: const InputDecoration(
                labelText: 'Nome da subclasse personalizada',
                hintText: 'Ex.: Cavaleiro Arcano, Trapaceiro Arcano...',
              ),
              onChanged: (_) => _atualizarConjuracaoAutomatica(),
            ),
          ),

        _dropdown(
          rotulo: 'Alinhamento',
          itens: _alinhamentos,
          valor: _alinhamento,
          obrigatorio: false,
          onChanged: (v) => setState(() => _alinhamento = v),
        ),

        // Antecedente (sugerido + Outro / Personalizado)
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: valorAnt,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Antecedente (puxa perícias, itens e talento)',
            ),
            items: [
              for (final a in DndRegras.antecedentesSugeridos)
                DropdownMenuItem(value: a.nome, child: Text(a.nome)),
              const DropdownMenuItem(
                value: _opcaoPersonalizada,
                child: Text('Outro / Personalizado'),
              ),
            ],
            onChanged: _aoMudarAntecedente,
          ),
        ),
        if (_antecedenteSelecionado == _opcaoPersonalizada)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextFormField(
              controller: _antecedenteCustom,
              decoration: const InputDecoration(
                labelText: 'Antecedente personalizado',
                hintText: 'Digite o nome do antecedente',
              ),
            ),
          ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('Nível: $_nivel', style: theme.textTheme.titleMedium),
        ),
        Slider(
          value: _nivel.toDouble(),
          min: 1,
          max: 20,
          divisions: 19,
          label: '$_nivel',
          onChanged: (v) {
            setState(() => _nivel = v.round());
            if (_conjurador) {
              setState(() {
                _espacosMagiaMax = DndRegras.calcularEspacosMagia(
                  classe: _classe ?? '',
                  subclasse: _subclasseEfetiva,
                  nivel: _nivel,
                );
              });
            }
          },
        ),
      ],
    );
  }

  Widget _abaAtributosPericias(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Atributos', style: theme.textTheme.titleMedium),
            ),
            TextButton.icon(
              icon: const Icon(Icons.casino_outlined),
              label: const Text('Rolar todos'),
              onPressed: () => setState(() {
                for (final k in DndRegras.chavesAtributos) {
                  _atributos[k] = DndRegras.rolar4d6();
                }
              }),
            ),
          ],
        ),
        for (final k in DndRegras.chavesAtributos) _linhaAtributo(k),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _campoNumero('PV máx.', _pvMax, min: 1)),
            const SizedBox(width: 8),
            Expanded(child: _campoNumero('CA', _ca)),
            const SizedBox(width: 8),
            Expanded(child: _campoNumero('Desloc. (ft)', _deslocamento)),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.favorite_outline),
            label: const Text('Calcular PV pela classe'),
            onPressed: _calcularPv,
          ),
        ),
        const SizedBox(height: 20),
        Text('Perícias proficientes', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final nome in DndRegras.pericias.keys)
              FilterChip(
                label: Text(nome),
                selected: _pericias.contains(nome),
                onSelected: (sel) => setState(() {
                  sel ? _pericias.add(nome) : _pericias.remove(nome);
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _abaEquipamentoTalentos() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        TextFormField(
          controller: _talentos,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Talentos e Características',
            hintText: 'Preenchido pelo antecedente ou editado manualmente',
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _equipamento,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Equipamento e Itens',
            hintText: 'Itens iniciais do antecedente, armas, armaduras...',
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _historia,
          minLines: 4,
          maxLines: 10,
          decoration: const InputDecoration(
            labelText: 'História e personalidade',
          ),
        ),
      ],
    );
  }

  Widget _abaMagias(ThemeData theme) {
    final limites = DndRegras.calcularLimitesMagias(
      classe: _classe ?? '',
      subclasse: _subclasseEfetiva,
      nivel: _nivel,
      atributos: _atributos,
    );
    final modConj = DndRegras.modificador(_atributos[limites.atributo] ?? 10);
    final cd = 8 + DndRegras.bonusProficiencia(_nivel) + modConj;
    final bAtk = DndRegras.bonusProficiencia(_nivel) + modConj;
    final maiorCirculo = _espacosMagiaMax.isEmpty
        ? 1
        : _espacosMagiaMax.keys.reduce((a, b) => a > b ? a : b);

    final truquesSelecionados =
        _magiasSelecionadas.where((m) => m.startsWith('Truque:')).length;
    final magiasCirculoSelecionadas =
        _magiasSelecionadas.length - truquesSelecionados;

    final query = _buscaMagia.text.trim().toLowerCase();
    final filtradas = _magiasApi.where((m) {
      if (!_mostrarTodosCirculos && m.nivel > maiorCirculo) return false;
      if (!_mostrarTodosCirculos && m.nivel == 0 && limites.truques == 0) {
        return false;
      }
      if (query.isNotEmpty && !m.nome.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Personagem conjurador (usa magias)'),
          subtitle: Text(
            DndRegras.ehClasseConjuradora(_classe ?? '', subclasse: _subclasseEfetiva)
                ? 'Ativado automaticamente pela classe/subclasse'
                : 'Ative manualmente se usar regras especiais ou multiclasse',
          ),
          value: _conjurador,
          onChanged: (v) {
            setState(() => _conjurador = v);
            if (v) {
              if (_espacosMagiaMax.isEmpty) {
                _espacosMagiaMax = DndRegras.calcularEspacosMagia(
                  classe: _classe ?? '',
                  subclasse: _subclasseEfetiva,
                  nivel: _nivel,
                );
              }
              _carregarMagiasApi();
            }
          },
        ),
        if (!_conjurador)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'Esta classe/subclasse não é conjuradora por padrão. '
              'Ative a opção acima caso queira gerenciar magias mesmo assim.',
            ),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resumo de Conjuração', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Atributo: ${DndRegras.siglas[limites.atributo]} (${DndRegras.formatarMod(modConj)}) • '
                    'CD: $cd • Ataque: ${DndRegras.formatarMod(bAtk)}',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Truques: $truquesSelecionados / ${limites.truques}  |  '
                    '${limites.rotuloMagias}: $magiasCirculoSelecionadas / ${limites.magias}',
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text('Espaços de Magia (editáveis)',
                    style: theme.textTheme.titleMedium),
              ),
              TextButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Recalcular'),
                onPressed: () => setState(() {
                  _espacosMagiaMax = DndRegras.calcularEspacosMagia(
                    classe: _classe ?? '',
                    subclasse: _subclasseEfetiva,
                    nivel: _nivel,
                  );
                }),
              ),
            ],
          ),
          for (int circulo = 1; circulo <= 9; circulo++)
            if ((_espacosMagiaMax[circulo] ?? 0) > 0 || circulo <= maiorCirculo)
              Row(
                children: [
                  SizedBox(width: 90, child: Text('$circuloº Círculo')),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: (_espacosMagiaMax[circulo] ?? 0) > 0
                        ? () => setState(() {
                              final novo = (_espacosMagiaMax[circulo] ?? 0) - 1;
                              if (novo <= 0) {
                                _espacosMagiaMax.remove(circulo);
                              } else {
                                _espacosMagiaMax[circulo] = novo;
                              }
                            })
                        : null,
                  ),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${_espacosMagiaMax[circulo] ?? 0}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setState(() {
                      _espacosMagiaMax[circulo] =
                          (_espacosMagiaMax[circulo] ?? 0) + 1;
                    }),
                  ),
                ],
              ),

          const SizedBox(height: 16),
          Text('Magias Selecionadas (${_magiasSelecionadas.length})',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_magiasSelecionadas.isEmpty)
            const Text('Nenhuma magia selecionada ainda.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final m in _magiasSelecionadas.toList()..sort())
                  InputChip(
                    label: Text(m),
                    onDeleted: () => setState(() => _magiasSelecionadas.remove(m)),
                  ),
              ],
            ),

          const SizedBox(height: 16),
          Text('Adicionar Magia Personalizada', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _magiaCustomNome,
                  decoration: const InputDecoration(
                    labelText: 'Nome da magia',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  // ignore: deprecated_member_use
                  value: _magiaCustomCirculo,
                  decoration: const InputDecoration(labelText: 'Círculo'),
                  items: [
                    const DropdownMenuItem(value: 0, child: Text('Truque')),
                    for (int c = 1; c <= 9; c++)
                      DropdownMenuItem(value: c, child: Text('$cº')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _magiaCustomCirculo = v);
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_box),
                tooltip: 'Adicionar magia',
                onPressed: _adicionarMagiaPersonalizada,
              ),
            ],
          ),

          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Lista da API de D&D',
                    style: theme.textTheme.titleMedium),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _mostrarTodosCirculos = !_mostrarTodosCirculos),
                child: Text(_mostrarTodosCirculos
                    ? 'Filtrar por nível'
                    : 'Mostrar todas'),
              ),
            ],
          ),
          TextField(
            controller: _buscaMagia,
            decoration: const InputDecoration(
              labelText: 'Buscar magia da classe',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          if (_carregandoMagias)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtradas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Nenhuma magia encontrada para esta classe/filtro.'),
            )
          else
            for (final m in filtradas)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(m.nome),
                subtitle: Text(m.nivel == 0 ? 'Truque' : '${m.nivel}º círculo'),
                value: _magiasSelecionadas.contains(_formatarRotuloMagia(m)),
                onChanged: (_) => _alternarMagia(_formatarRotuloMagia(m)),
              ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editando ? 'Editar personagem' : 'Novo personagem'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Geral'),
              Tab(text: 'Atributos'),
              Tab(text: 'Equip. & Talentos'),
              Tab(text: 'Magias'),
            ],
          ),
        ),
        body: _carregandoApi
            ? const Center(child: CircularProgressIndicator())
            : _erroApi != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_erroApi!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _carregarApi,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Form(
                    key: _formKey,
                    child: TabBarView(
                      children: [
                        _abaGeral(Theme.of(context)),
                        _abaAtributosPericias(Theme.of(context)),
                        _abaEquipamentoTalentos(),
                        _abaMagias(Theme.of(context)),
                      ],
                    ),
                  ),
        bottomNavigationBar: _carregandoApi || _erroApi != null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('IA'),
                          onPressed: _pedirIa,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          icon: _salvando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.save),
                          label: Text(_editando ? 'Salvar' : 'Criar ficha'),
                          onPressed: _salvando ? null : _salvar,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
