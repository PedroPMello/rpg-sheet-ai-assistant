import 'dart:math';

class AntecedentePredefinido {
  final String nome;
  final List<String> pericias;
  final String equipamento;
  final String talento;

  const AntecedentePredefinido({
    required this.nome,
    required this.pericias,
    required this.equipamento,
    required this.talento,
  });
}

class LimitesMagia {
  final int truques;
  final int magias;
  final String rotuloMagias;
  final String atributo;

  const LimitesMagia({
    required this.truques,
    required this.magias,
    required this.rotuloMagias,
    required this.atributo,
  });
}

/// Regras básicas de D&D 5e usadas pelo app (cálculos e constantes).
class DndRegras {
  DndRegras._();

  static const List<String> chavesAtributos = [
    'for', 'des', 'con', 'int', 'sab', 'car'
  ];

  static const Map<String, String> siglas = {
    'for': 'FOR', 'des': 'DES', 'con': 'CON',
    'int': 'INT', 'sab': 'SAB', 'car': 'CAR',
  };

  static const Map<String, String> nomes = {
    'for': 'Força', 'des': 'Destreza', 'con': 'Constituição',
    'int': 'Inteligência', 'sab': 'Sabedoria', 'car': 'Carisma',
  };

  /// Índices da API (inglês) -> chaves usadas no app.
  static const Map<String, String> apiParaChave = {
    'str': 'for', 'dex': 'des', 'con': 'con',
    'int': 'int', 'wis': 'sab', 'cha': 'car',
  };

  /// Perícia -> atributo-base.
  static const Map<String, String> pericias = {
    'Acrobacia': 'des',
    'Adestrar Animais': 'sab',
    'Arcanismo': 'int',
    'Atletismo': 'for',
    'Atuação': 'car',
    'Enganação': 'car',
    'Furtividade': 'des',
    'História': 'int',
    'Intimidação': 'car',
    'Intuição': 'sab',
    'Investigação': 'int',
    'Medicina': 'sab',
    'Natureza': 'int',
    'Percepção': 'sab',
    'Persuasão': 'car',
    'Prestidigitação': 'des',
    'Religião': 'int',
    'Sobrevivência': 'sab',
  };

  /// Antecedentes clássicos de D&D 5e com perícias, itens e talento/característica.
  static const List<AntecedentePredefinido> antecedentesSugeridos = [
    AntecedentePredefinido(
      nome: 'Acólito',
      pericias: ['Intuição', 'Religião'],
      equipamento: 'Símbolo sagrado, livro de preces, 5 varetas de incenso, vestes comuns, algibeira com 15 po',
      talento: 'Abrigo dos Fiéis (e Iniciado em Magia como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Artesão de Guilda',
      pericias: ['Intuição', 'Persuasão'],
      equipamento: 'Ferramentas de artesão, carta de apresentação da guilda, roupas de viajante, algibeira com 15 po',
      talento: 'Associado de Guilda (e Artífice como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Artista',
      pericias: ['Acrobacia', 'Atuação'],
      equipamento: 'Instrumento musical, favor de um admirador, fantasia, algibeira com 15 po',
      talento: 'Pela Demanda Popular (e Músico como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Charlatão',
      pericias: ['Enganação', 'Prestidigitação'],
      equipamento: 'Roupas finas, kit de disfarce, ferramentas de trapaça, algibeira com 15 po',
      talento: 'Identidade Falsa (e Habilidoso como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Criminoso',
      pericias: ['Enganação', 'Furtividade'],
      equipamento: 'Pé de cabra, roupas escuras comuns com capuz, algibeira com 15 po',
      talento: 'Contato Criminal (e Alerta como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Eremita',
      pericias: ['Medicina', 'Religião'],
      equipamento: 'Estojo de pergaminho com anotações, cobertor de inverno, roupas comuns, kit de herbalismo, 5 po',
      talento: 'Descoberta (e Curandeiro como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Forasteiro',
      pericias: ['Atletismo', 'Sobrevivência'],
      equipamento: 'Cajado, armadilha de caça, troféu de animal, roupas de viajante, algibeira com 10 po',
      talento: 'Andarilho (e Duro de Matar como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Herói do Povo',
      pericias: ['Adestrar Animais', 'Sobrevivência'],
      equipamento: 'Ferramentas de artesão, pá, panela de ferro, roupas comuns, algibeira com 10 po',
      talento: 'Hospitalidade Rústica (e Duro de Matar como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Marinheiro',
      pericias: ['Atletismo', 'Percepção'],
      equipamento: 'Malagueta (clava), 15 metros de corda de seda, amuleto da sorte, roupas comuns, algibeira com 10 po',
      talento: 'Passagem de Navio (e Valentão de Taverna como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Nobre',
      pericias: ['História', 'Persuasão'],
      equipamento: 'Roupas finas, anel de sinete, pergaminho de linhagem, algibeira com 25 po',
      talento: 'Posição de Privilégio (e Habilidoso como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Órfão',
      pericias: ['Furtividade', 'Prestidigitação'],
      equipamento: 'Faca pequena, mapa da cidade natal, rato de estimação, lembrança dos pais, roupas comuns, 10 po',
      talento: 'Segredos da Cidade (e Sortudo como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Sábio',
      pericias: ['Arcanismo', 'História'],
      equipamento: 'Vidro de tinta escura, pena, faca pequena, carta de colega falecido, roupas comuns, algibeira com 10 po',
      talento: 'Pesquisador (e Iniciado em Magia como talento de origem opcional)',
    ),
    AntecedentePredefinido(
      nome: 'Soldado',
      pericias: ['Atletismo', 'Intimidação'],
      equipamento: 'Insígnia de patente, troféu de inimigo caído, jogo de dados ou baralho, roupas comuns, algibeira com 10 po',
      talento: 'Patente Militar (e Atacante Selvagem como talento de origem opcional)',
    ),
  ];

  static AntecedentePredefinido? buscarAntecedente(String nome) {
    final lower = nome.trim().toLowerCase();
    for (final a in antecedentesSugeridos) {
      if (a.nome.toLowerCase() == lower) return a;
    }
    return null;
  }

  /// Tabela padrão de espaços de magia (Full Caster, níveis 1 a 20).
  static const List<Map<int, int>> _tabelaFullCaster = [
    {1: 2}, // Nv 1
    {1: 3}, // Nv 2
    {1: 4, 2: 2}, // Nv 3
    {1: 4, 2: 3}, // Nv 4
    {1: 4, 2: 3, 3: 2}, // Nv 5
    {1: 4, 2: 3, 3: 3}, // Nv 6
    {1: 4, 2: 3, 3: 3, 4: 1}, // Nv 7
    {1: 4, 2: 3, 3: 3, 4: 2}, // Nv 8
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 1}, // Nv 9
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2}, // Nv 10
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1}, // Nv 11
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1}, // Nv 12
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1, 7: 1}, // Nv 13
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1, 7: 1}, // Nv 14
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1, 7: 1, 8: 1}, // Nv 15
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1, 7: 1, 8: 1}, // Nv 16
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 2, 6: 1, 7: 1, 8: 1, 9: 1}, // Nv 17
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 3, 6: 1, 7: 1, 8: 1, 9: 1}, // Nv 18
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 3, 6: 2, 7: 1, 8: 1, 9: 1}, // Nv 19
    {1: 4, 2: 3, 3: 3, 4: 3, 5: 3, 6: 2, 7: 2, 8: 1, 9: 1}, // Nv 20
  ];

  static String _norm(String s) => s.trim().toLowerCase();

  static bool _ehFullCaster(String c) => const {
        'bard', 'bardo',
        'cleric', 'clérigo', 'clerigo',
        'druid', 'druida',
        'sorcerer', 'feiticeiro',
        'wizard', 'mago',
      }.contains(c);

  static bool _ehHalfCaster(String c) => const {
        'paladin', 'paladino',
        'ranger', 'patrulheiro', 'guardião', 'guardiao',
      }.contains(c);

  static bool _ehWarlock(String c) => const {
        'warlock', 'bruxo',
      }.contains(c);

  static bool _ehThirdCasterSubclasse(String sub) =>
      sub.contains('eldritch knight') ||
      sub.contains('cavaleiro arcano') ||
      sub.contains('arcane trickster') ||
      sub.contains('trapaceiro arcano');

  /// Indica se a classe/subclasse possui conjuração por padrão.
  static bool ehClasseConjuradora(String classe, {String subclasse = ''}) {
    final c = _norm(classe);
    final s = _norm(subclasse);
    return _ehFullCaster(c) ||
        _ehHalfCaster(c) ||
        _ehWarlock(c) ||
        _ehThirdCasterSubclasse(s);
  }

  /// Índice da classe na API dnd5eapi.co para buscar a lista de magias.
  static String? classeParaApiMagias(String classe, {String subclasse = ''}) {
    final c = _norm(classe);
    final s = _norm(subclasse);
    if (_ehThirdCasterSubclasse(s)) return 'wizard';
    const mapa = {
      'bard': 'bard',
      'bardo': 'bard',
      'cleric': 'cleric',
      'clérigo': 'cleric',
      'clerigo': 'cleric',
      'druid': 'druid',
      'druida': 'druid',
      'paladin': 'paladin',
      'paladino': 'paladin',
      'ranger': 'ranger',
      'patrulheiro': 'ranger',
      'sorcerer': 'sorcerer',
      'feiticeiro': 'sorcerer',
      'warlock': 'warlock',
      'bruxo': 'warlock',
      'wizard': 'wizard',
      'mago': 'wizard',
    };
    return mapa[c];
  }

  /// Chave do atributo de conjuração da classe/subclasse.
  static String atributoConjuracao(String classe, {String subclasse = ''}) {
    final c = _norm(classe);
    final s = _norm(subclasse);
    if (_ehThirdCasterSubclasse(s) || c == 'wizard' || c == 'mago') {
      return 'int';
    }
    if (c == 'cleric' ||
        c == 'clérigo' ||
        c == 'clerigo' ||
        c == 'druid' ||
        c == 'druida' ||
        c == 'ranger' ||
        c == 'patrulheiro') {
      return 'sab';
    }
    return 'car';
  }

  /// Calcula automaticamente os espaços de magia por círculo (1..9).
  static Map<int, int> calcularEspacosMagia({
    required String classe,
    String subclasse = '',
    required int nivel,
  }) {
    final nv = nivel.clamp(1, 20);
    final c = _norm(classe);
    final s = _norm(subclasse);

    if (_ehWarlock(c)) {
      final qtd = nv == 1
          ? 1
          : nv <= 10
              ? 2
              : nv <= 16
                  ? 3
                  : 4;
      final circulo = ((nv + 1) ~/ 2).clamp(1, 5);
      return {circulo: qtd};
    }

    if (_ehFullCaster(c)) {
      return Map<int, int>.from(_tabelaFullCaster[nv - 1]);
    }

    if (_ehHalfCaster(c)) {
      if (nv < 2) return {};
      final efetivo = ((nv + 1) ~/ 2).clamp(1, 10);
      return Map<int, int>.from(_tabelaFullCaster[efetivo - 1]);
    }

    if (_ehThirdCasterSubclasse(s)) {
      if (nv < 3) return {};
      final efetivo = ((nv + 2) ~/ 3).clamp(1, 7);
      return Map<int, int>.from(_tabelaFullCaster[efetivo - 1]);
    }

    return {};
  }

  /// Calcula quantos truques e magias conhecidas/preparadas a classe pode ter.
  static LimitesMagia calcularLimitesMagias({
    required String classe,
    String subclasse = '',
    required int nivel,
    required Map<String, int> atributos,
  }) {
    final nv = nivel.clamp(1, 20);
    final c = _norm(classe);
    final s = _norm(subclasse);
    final attr = atributoConjuracao(classe, subclasse: subclasse);
    final modAttr = modificador(atributos[attr] ?? 10);

    // Truques
    int truques = 0;
    if (c == 'bard' || c == 'bardo' || c == 'druid' || c == 'druida' || c == 'warlock' || c == 'bruxo') {
      truques = nv < 4 ? 2 : (nv < 10 ? 3 : 4);
    } else if (c == 'cleric' || c == 'clérigo' || c == 'clerigo' || c == 'wizard' || c == 'mago') {
      truques = nv < 4 ? 3 : (nv < 10 ? 4 : 5);
    } else if (c == 'sorcerer' || c == 'feiticeiro') {
      truques = nv < 4 ? 4 : (nv < 10 ? 5 : 6);
    } else if (_ehThirdCasterSubclasse(s)) {
      if (nv >= 3) {
        final base = s.contains('arcane trickster') || s.contains('trapaceiro') ? 3 : 2;
        truques = nv < 10 ? base : base + 1;
      }
    }

    // Magias preparadas vs conhecidas
    if (c == 'cleric' || c == 'clérigo' || c == 'clerigo' ||
        c == 'druid' || c == 'druida' ||
        c == 'wizard' || c == 'mago') {
      final prep = (modAttr + nv) < 1 ? 1 : (modAttr + nv);
      return LimitesMagia(
        truques: truques,
        magias: prep,
        rotuloMagias: 'Magias preparadas',
        atributo: attr,
      );
    }

    if (c == 'paladin' || c == 'paladino') {
      final prep = nv < 2 ? 0 : ((modAttr + (nv ~/ 2)) < 1 ? 1 : (modAttr + (nv ~/ 2)));
      return LimitesMagia(
        truques: 0,
        magias: prep,
        rotuloMagias: 'Magias preparadas',
        atributo: attr,
      );
    }

    if (c == 'ranger' || c == 'patrulheiro') {
      const conhecidasRanger = [0, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11];
      return LimitesMagia(
        truques: 0,
        magias: conhecidasRanger[nv - 1],
        rotuloMagias: 'Magias conhecidas',
        atributo: attr,
      );
    }

    if (c == 'bard' || c == 'bardo') {
      const conhecidasBardo = [4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 15, 16, 18, 19, 19, 20, 22, 22, 22];
      return LimitesMagia(
        truques: truques,
        magias: conhecidasBardo[nv - 1],
        rotuloMagias: 'Magias conhecidas',
        atributo: attr,
      );
    }

    if (c == 'sorcerer' || c == 'feiticeiro') {
      const conhecidasFeit = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 12, 13, 13, 14, 14, 15, 15, 15, 15];
      return LimitesMagia(
        truques: truques,
        magias: conhecidasFeit[nv - 1],
        rotuloMagias: 'Magias conhecidas',
        atributo: attr,
      );
    }

    if (_ehWarlock(c)) {
      const conhecidasBruxo = [2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14, 15, 15];
      return LimitesMagia(
        truques: truques,
        magias: conhecidasBruxo[nv - 1],
        rotuloMagias: 'Magias conhecidas',
        atributo: attr,
      );
    }

    if (_ehThirdCasterSubclasse(s)) {
      const conhecidasThird = [0, 0, 3, 4, 4, 4, 5, 6, 6, 7, 8, 8, 9, 10, 10, 11, 11, 11, 12, 13];
      return LimitesMagia(
        truques: truques,
        magias: conhecidasThird[nv - 1],
        rotuloMagias: 'Magias conhecidas',
        atributo: attr,
      );
    }

    return LimitesMagia(
      truques: truques,
      magias: (modAttr + nv) < 1 ? 1 : (modAttr + nv),
      rotuloMagias: 'Magias selecionadas',
      atributo: attr,
    );
  }

  /// Modificador = (valor - 10) / 2, arredondado para baixo.
  static int modificador(int valor) => ((valor - 10) / 2).floor();

  /// Bônus de proficiência: +2 no nível 1, +1 a cada 4 níveis.
  static int bonusProficiencia(int nivel) => 2 + ((nivel - 1) ~/ 4);

  static String formatarMod(int m) => m >= 0 ? '+$m' : '$m';

  /// Rola 4d6 e descarta o menor dado.
  static int rolar4d6() {
    final r = Random();
    final d = List.generate(4, (_) => r.nextInt(6) + 1)..sort();
    return d[1] + d[2] + d[3];
  }

  /// PV: nível 1 = dado de vida máximo + mod. CON;
  /// níveis seguintes = média do dado (dado/2 + 1) + mod. CON.
  static int calcularPv({
    required int dadoVida,
    required int nivel,
    required int modCon,
  }) {
    final pv = (dadoVida + modCon) + (nivel - 1) * ((dadoVida ~/ 2) + 1 + modCon);
    return pv < nivel ? nivel : pv;
  }
}
