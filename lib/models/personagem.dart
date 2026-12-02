import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/dnd_regras.dart';

class Personagem {
  String? id;
  String nome;
  String raca;
  String classe;
  String subclasse;
  String antecedente;
  String alinhamento;
  int nivel;
  Map<String, int> atributos;
  int pvMax;
  int pvAtual;
  int ca;
  int deslocamento;
  List<String> pericias;
  String equipamento;
  String talentos;
  String historia;
  bool conjurador;
  Map<int, int> espacosMagiaMax;
  Map<int, int> espacosMagiaUsados;
  List<String> magias;

  Personagem({
    this.id,
    required this.nome,
    required this.raca,
    required this.classe,
    this.subclasse = '',
    this.antecedente = '',
    this.alinhamento = '',
    this.nivel = 1,
    required this.atributos,
    this.pvMax = 10,
    this.pvAtual = 10,
    this.ca = 10,
    this.deslocamento = 30,
    this.pericias = const [],
    this.equipamento = '',
    this.talentos = '',
    this.historia = '',
    this.conjurador = false,
    this.espacosMagiaMax = const {},
    this.espacosMagiaUsados = const {},
    this.magias = const [],
  });

  int mod(String chave) => DndRegras.modificador(atributos[chave] ?? 10);

  int get bonusProficiencia => DndRegras.bonusProficiencia(nivel);

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'raca': raca,
        'classe': classe,
        'subclasse': subclasse,
        'antecedente': antecedente,
        'alinhamento': alinhamento,
        'nivel': nivel,
        'atributos': atributos,
        'pvMax': pvMax,
        'pvAtual': pvAtual,
        'ca': ca,
        'deslocamento': deslocamento,
        'pericias': pericias,
        'equipamento': equipamento,
        'talentos': talentos,
        'historia': historia,
        'conjurador': conjurador,
        'espacosMagiaMax': {
          for (final e in espacosMagiaMax.entries) '${e.key}': e.value,
        },
        'espacosMagiaUsados': {
          for (final e in espacosMagiaUsados.entries) '${e.key}': e.value,
        },
        'magias': magias,
      };

  static Map<int, int> _parseIntMap(dynamic raw) {
    if (raw is! Map) return {};
    final out = <int, int>{};
    for (final e in raw.entries) {
      final k = int.tryParse('${e.key}');
      final v = e.value is int ? e.value as int : int.tryParse('${e.value}');
      if (k != null && v != null && v > 0) {
        out[k] = v;
      }
    }
    return out;
  }

  factory Personagem.fromSnap(DocumentSnapshot<Map<String, dynamic>> snap) {
    final d = snap.data() ?? {};
    final at = (d['atributos'] as Map?) ?? {};
    final classe = (d['classe'] ?? '') as String;
    final subclasse = (d['subclasse'] ?? '') as String;
    final magias = List<String>.from(d['magias'] ?? const []);
    final espacosMax = _parseIntMap(d['espacosMagiaMax']);
    final espacosUsados = _parseIntMap(d['espacosMagiaUsados']);
    final conj = d['conjurador'] is bool
        ? d['conjurador'] as bool
        : (DndRegras.ehClasseConjuradora(classe, subclasse: subclasse) ||
            magias.isNotEmpty ||
            espacosMax.isNotEmpty);

    return Personagem(
      id: snap.id,
      nome: d['nome'] ?? '',
      raca: d['raca'] ?? '',
      classe: classe,
      subclasse: subclasse,
      antecedente: d['antecedente'] ?? '',
      alinhamento: d['alinhamento'] ?? '',
      nivel: (d['nivel'] ?? 1) as int,
      atributos: {
        for (final k in DndRegras.chavesAtributos) k: (at[k] ?? 10) as int,
      },
      pvMax: (d['pvMax'] ?? 1) as int,
      pvAtual: (d['pvAtual'] ?? 1) as int,
      ca: (d['ca'] ?? 10) as int,
      deslocamento: (d['deslocamento'] ?? 30) as int,
      pericias: List<String>.from(d['pericias'] ?? const []),
      equipamento: d['equipamento'] ?? '',
      talentos: d['talentos'] ?? '',
      historia: d['historia'] ?? '',
      conjurador: conj,
      espacosMagiaMax: espacosMax,
      espacosMagiaUsados: espacosUsados,
      magias: magias,
    );
  }

  /// Texto enviado ao Gemini como contexto do personagem.
  String resumo() {
    final attrs = DndRegras.chavesAtributos
        .map((k) => '${DndRegras.siglas[k]} ${atributos[k]} '
            '(${DndRegras.formatarMod(mod(k))})')
        .join(', ');
    final sub = subclasse.isEmpty ? '' : ' ($subclasse)';
    return 'Nome: ${nome.isEmpty ? "(sem nome)" : nome}\n'
        'Raça: ${raca.isEmpty ? "(não escolhida)" : raca}\n'
        'Classe: ${classe.isEmpty ? "(não escolhida)" : "$classe$sub"}\n'
        'Nível: $nivel\n'
        'Antecedente: ${antecedente.isEmpty ? "(não definido)" : antecedente}\n'
        'Alinhamento: ${alinhamento.isEmpty ? "(não definido)" : alinhamento}\n'
        'Atributos: $attrs\n'
        'PV: $pvMax | CA: $ca | Deslocamento: $deslocamento ft\n'
        'Perícias proficientes: ${pericias.isEmpty ? "(nenhuma)" : pericias.join(", ")}\n'
        'Talentos/Características: ${talentos.isEmpty ? "(nenhum)" : talentos}\n'
        'Equipamento: ${equipamento.isEmpty ? "(nenhum)" : equipamento}'
        '${conjurador ? "\nMagias: ${magias.isEmpty ? "(nenhuma)" : magias.join(", ")}" : ""}';
  }
}
