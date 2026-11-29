const List<String> kMeses = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

// 0 = domingo
const List<String> kDiasSemanaCurtos = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

const List<String> kDiasSemana = [
  'Domingo',
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
];

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

// formato dd/mm/aaaa
String formatarData(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}/${d.year}';

// chave aaaa-mm-dd para agrupar por dia
String chaveData(DateTime d) =>
    '${d.year}-${_doisDigitos(d.month)}-${_doisDigitos(d.day)}';

String nomeDiaSemana(DateTime d) => kDiasSemana[d.weekday % 7];

bool mesmoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime apenasData(DateTime d) => DateTime(d.year, d.month, d.day);
