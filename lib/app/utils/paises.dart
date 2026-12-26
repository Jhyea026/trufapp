/// Um país para o telefone: nome, sigla, bandeira, DDI e quantos dígitos
/// o número tem (sem o DDI). Usado no seletor de DDI e na validação.
class Pais {
  final String nome;
  final String sigla;
  final String bandeira;
  final String ddi;
  final int minDigitos;
  final int maxDigitos;

  const Pais(this.nome, this.sigla, this.bandeira, this.ddi, this.minDigitos, this.maxDigitos);

  bool get brasil => sigla == 'BR';

  /// "9 dígitos" ou "de 10 a 11 dígitos".
  String get textoDigitos =>
      minDigitos == maxDigitos ? '$minDigitos dígitos' : 'de $minDigitos a $maxDigitos dígitos';
}

/// Todos os países (Brasil primeiro; depois em ordem alfabética).
///
///   Paises.brasil            // padrão (+55)
///   Paises.porSigla('PT')    // Portugal
///   Paises.porDdi('351')     // o primeiro com esse DDI
///   Paises.buscar('port')    // por nome ou código
///
/// A quantidade de dígitos é uma faixa (mínimo e máximo) por país: pega
/// número com dígito faltando ou sobrando, mas não todas as regras de cada
/// país.
class Paises {
  Paises._();

  static const brasil = Pais('Brasil', 'BR', '🇧🇷', '55', 10, 11);

  static const todos = <Pais>[
    brasil,
  Pais('Afeganistão', 'AF', '🇦🇫', '93', 9, 9),
  Pais('África do Sul', 'ZA', '🇿🇦', '27', 9, 9),
  Pais('Albânia', 'AL', '🇦🇱', '355', 8, 9),
  Pais('Alemanha', 'DE', '🇩🇪', '49', 6, 13),
  Pais('Andorra', 'AD', '🇦🇩', '376', 6, 9),
  Pais('Angola', 'AO', '🇦🇴', '244', 9, 9),
  Pais('Anguila', 'AI', '🇦🇮', '1', 10, 10),
  Pais('Antígua e Barbuda', 'AG', '🇦🇬', '1', 10, 10),
  Pais('Arábia Saudita', 'SA', '🇸🇦', '966', 8, 9),
  Pais('Argélia', 'DZ', '🇩🇿', '213', 8, 9),
  Pais('Argentina', 'AR', '🇦🇷', '54', 10, 11),
  Pais('Armênia', 'AM', '🇦🇲', '374', 8, 8),
  Pais('Aruba', 'AW', '🇦🇼', '297', 7, 7),
  Pais('Austrália', 'AU', '🇦🇺', '61', 9, 9),
  Pais('Áustria', 'AT', '🇦🇹', '43', 4, 13),
  Pais('Azerbaijão', 'AZ', '🇦🇿', '994', 9, 9),
  Pais('Bahamas', 'BS', '🇧🇸', '1', 10, 10),
  Pais('Bahrein', 'BH', '🇧🇭', '973', 8, 8),
  Pais('Bangladesh', 'BD', '🇧🇩', '880', 8, 10),
  Pais('Barbados', 'BB', '🇧🇧', '1', 10, 10),
  Pais('Bélgica', 'BE', '🇧🇪', '32', 8, 9),
  Pais('Belize', 'BZ', '🇧🇿', '501', 7, 7),
  Pais('Benin', 'BJ', '🇧🇯', '229', 8, 10),
  Pais('Bermudas', 'BM', '🇧🇲', '1', 10, 10),
  Pais('Bielorrússia', 'BY', '🇧🇾', '375', 9, 10),
  Pais('Bolívia', 'BO', '🇧🇴', '591', 8, 8),
  Pais('Bósnia e Herzegovina', 'BA', '🇧🇦', '387', 8, 9),
  Pais('Botsuana', 'BW', '🇧🇼', '267', 7, 8),
  Pais('Brunei', 'BN', '🇧🇳', '673', 7, 7),
  Pais('Bulgária', 'BG', '🇧🇬', '359', 7, 9),
  Pais('Burkina Faso', 'BF', '🇧🇫', '226', 8, 8),
  Pais('Burundi', 'BI', '🇧🇮', '257', 8, 8),
  Pais('Butão', 'BT', '🇧🇹', '975', 7, 8),
  Pais('Cabo Verde', 'CV', '🇨🇻', '238', 7, 7),
  Pais('Camarões', 'CM', '🇨🇲', '237', 8, 9),
  Pais('Camboja', 'KH', '🇰🇭', '855', 8, 9),
  Pais('Canadá', 'CA', '🇨🇦', '1', 10, 10),
  Pais('Catar', 'QA', '🇶🇦', '974', 8, 8),
  Pais('Cazaquistão', 'KZ', '🇰🇿', '7', 10, 10),
  Pais('Chade', 'TD', '🇹🇩', '235', 8, 8),
  Pais('Chile', 'CL', '🇨🇱', '56', 9, 9),
  Pais('China', 'CN', '🇨🇳', '86', 10, 11),
  Pais('Chipre', 'CY', '🇨🇾', '357', 8, 8),
  Pais('Colômbia', 'CO', '🇨🇴', '57', 10, 10),
  Pais('Comores', 'KM', '🇰🇲', '269', 7, 7),
  Pais('Congo', 'CG', '🇨🇬', '242', 9, 9),
  Pais('Coreia do Norte', 'KP', '🇰🇵', '850', 8, 10),
  Pais('Coreia do Sul', 'KR', '🇰🇷', '82', 9, 10),
  Pais('Costa do Marfim', 'CI', '🇨🇮', '225', 10, 10),
  Pais('Costa Rica', 'CR', '🇨🇷', '506', 8, 8),
  Pais('Croácia', 'HR', '🇭🇷', '385', 8, 9),
  Pais('Cuba', 'CU', '🇨🇺', '53', 8, 8),
  Pais('Curaçao', 'CW', '🇨🇼', '599', 7, 8),
  Pais('Dinamarca', 'DK', '🇩🇰', '45', 8, 8),
  Pais('Djibuti', 'DJ', '🇩🇯', '253', 8, 8),
  Pais('Dominica', 'DM', '🇩🇲', '1', 10, 10),
  Pais('Egito', 'EG', '🇪🇬', '20', 9, 10),
  Pais('El Salvador', 'SV', '🇸🇻', '503', 8, 8),
  Pais('Emirados Árabes Unidos', 'AE', '🇦🇪', '971', 8, 9),
  Pais('Equador', 'EC', '🇪🇨', '593', 8, 9),
  Pais('Eritreia', 'ER', '🇪🇷', '291', 7, 7),
  Pais('Eslováquia', 'SK', '🇸🇰', '421', 9, 9),
  Pais('Eslovênia', 'SI', '🇸🇮', '386', 8, 8),
  Pais('Espanha', 'ES', '🇪🇸', '34', 9, 9),
  Pais('Estados Unidos', 'US', '🇺🇸', '1', 10, 10),
  Pais('Estônia', 'EE', '🇪🇪', '372', 7, 8),
  Pais('Essuatíni', 'SZ', '🇸🇿', '268', 8, 8),
  Pais('Etiópia', 'ET', '🇪🇹', '251', 9, 9),
  Pais('Fiji', 'FJ', '🇫🇯', '679', 7, 7),
  Pais('Filipinas', 'PH', '🇵🇭', '63', 10, 10),
  Pais('Finlândia', 'FI', '🇫🇮', '358', 5, 12),
  Pais('França', 'FR', '🇫🇷', '33', 9, 9),
  Pais('Gabão', 'GA', '🇬🇦', '241', 7, 8),
  Pais('Gâmbia', 'GM', '🇬🇲', '220', 7, 7),
  Pais('Gana', 'GH', '🇬🇭', '233', 9, 9),
  Pais('Geórgia', 'GE', '🇬🇪', '995', 9, 9),
  Pais('Gibraltar', 'GI', '🇬🇮', '350', 8, 8),
  Pais('Granada', 'GD', '🇬🇩', '1', 10, 10),
  Pais('Grécia', 'GR', '🇬🇷', '30', 10, 10),
  Pais('Groenlândia', 'GL', '🇬🇱', '299', 6, 6),
  Pais('Guadalupe', 'GP', '🇬🇵', '590', 9, 9),
  Pais('Guam', 'GU', '🇬🇺', '1', 10, 10),
  Pais('Guatemala', 'GT', '🇬🇹', '502', 8, 8),
  Pais('Guiana', 'GY', '🇬🇾', '592', 7, 7),
  Pais('Guiana Francesa', 'GF', '🇬🇫', '594', 9, 9),
  Pais('Guiné', 'GN', '🇬🇳', '224', 9, 9),
  Pais('Guiné Equatorial', 'GQ', '🇬🇶', '240', 9, 9),
  Pais('Guiné-Bissau', 'GW', '🇬🇼', '245', 9, 9),
  Pais('Haiti', 'HT', '🇭🇹', '509', 8, 8),
  Pais('Honduras', 'HN', '🇭🇳', '504', 8, 8),
  Pais('Hong Kong', 'HK', '🇭🇰', '852', 8, 8),
  Pais('Hungria', 'HU', '🇭🇺', '36', 8, 9),
  Pais('Iêmen', 'YE', '🇾🇪', '967', 9, 9),
  Pais('Ilhas Cayman', 'KY', '🇰🇾', '1', 10, 10),
  Pais('Ilhas Faroé', 'FO', '🇫🇴', '298', 6, 6),
  Pais('Ilhas Virgens Americanas', 'VI', '🇻🇮', '1', 10, 10),
  Pais('Ilhas Virgens Britânicas', 'VG', '🇻🇬', '1', 10, 10),
  Pais('Índia', 'IN', '🇮🇳', '91', 10, 10),
  Pais('Indonésia', 'ID', '🇮🇩', '62', 9, 12),
  Pais('Irã', 'IR', '🇮🇷', '98', 10, 10),
  Pais('Iraque', 'IQ', '🇮🇶', '964', 10, 10),
  Pais('Irlanda', 'IE', '🇮🇪', '353', 7, 9),
  Pais('Islândia', 'IS', '🇮🇸', '354', 7, 7),
  Pais('Israel', 'IL', '🇮🇱', '972', 8, 9),
  Pais('Itália', 'IT', '🇮🇹', '39', 6, 11),
  Pais('Jamaica', 'JM', '🇯🇲', '1', 10, 10),
  Pais('Japão', 'JP', '🇯🇵', '81', 9, 10),
  Pais('Jordânia', 'JO', '🇯🇴', '962', 8, 9),
  Pais('Kosovo', 'XK', '🇽🇰', '383', 8, 8),
  Pais('Kuwait', 'KW', '🇰🇼', '965', 8, 8),
  Pais('Laos', 'LA', '🇱🇦', '856', 8, 10),
  Pais('Lesoto', 'LS', '🇱🇸', '266', 8, 8),
  Pais('Letônia', 'LV', '🇱🇻', '371', 8, 8),
  Pais('Líbano', 'LB', '🇱🇧', '961', 7, 8),
  Pais('Libéria', 'LR', '🇱🇷', '231', 7, 9),
  Pais('Líbia', 'LY', '🇱🇾', '218', 9, 9),
  Pais('Liechtenstein', 'LI', '🇱🇮', '423', 7, 9),
  Pais('Lituânia', 'LT', '🇱🇹', '370', 8, 8),
  Pais('Luxemburgo', 'LU', '🇱🇺', '352', 6, 11),
  Pais('Macau', 'MO', '🇲🇴', '853', 8, 8),
  Pais('Macedônia do Norte', 'MK', '🇲🇰', '389', 8, 8),
  Pais('Madagascar', 'MG', '🇲🇬', '261', 9, 9),
  Pais('Malásia', 'MY', '🇲🇾', '60', 9, 10),
  Pais('Malawi', 'MW', '🇲🇼', '265', 9, 9),
  Pais('Maldivas', 'MV', '🇲🇻', '960', 7, 7),
  Pais('Mali', 'ML', '🇲🇱', '223', 8, 8),
  Pais('Malta', 'MT', '🇲🇹', '356', 8, 8),
  Pais('Marrocos', 'MA', '🇲🇦', '212', 9, 9),
  Pais('Martinica', 'MQ', '🇲🇶', '596', 9, 9),
  Pais('Maurícia', 'MU', '🇲🇺', '230', 7, 8),
  Pais('Mauritânia', 'MR', '🇲🇷', '222', 8, 8),
  Pais('México', 'MX', '🇲🇽', '52', 10, 10),
  Pais('Mianmar', 'MM', '🇲🇲', '95', 8, 10),
  Pais('Moçambique', 'MZ', '🇲🇿', '258', 8, 9),
  Pais('Moldávia', 'MD', '🇲🇩', '373', 8, 8),
  Pais('Mônaco', 'MC', '🇲🇨', '377', 8, 9),
  Pais('Mongólia', 'MN', '🇲🇳', '976', 8, 8),
  Pais('Montenegro', 'ME', '🇲🇪', '382', 8, 8),
  Pais('Namíbia', 'NA', '🇳🇦', '264', 8, 9),
  Pais('Nepal', 'NP', '🇳🇵', '977', 8, 10),
  Pais('Nicarágua', 'NI', '🇳🇮', '505', 8, 8),
  Pais('Níger', 'NE', '🇳🇪', '227', 8, 8),
  Pais('Nigéria', 'NG', '🇳🇬', '234', 8, 10),
  Pais('Noruega', 'NO', '🇳🇴', '47', 8, 8),
  Pais('Nova Caledônia', 'NC', '🇳🇨', '687', 6, 6),
  Pais('Nova Zelândia', 'NZ', '🇳🇿', '64', 8, 10),
  Pais('Omã', 'OM', '🇴🇲', '968', 8, 8),
  Pais('Países Baixos', 'NL', '🇳🇱', '31', 9, 9),
  Pais('Panamá', 'PA', '🇵🇦', '507', 7, 8),
  Pais('Papua-Nova Guiné', 'PG', '🇵🇬', '675', 7, 8),
  Pais('Paquistão', 'PK', '🇵🇰', '92', 9, 10),
  Pais('Paraguai', 'PY', '🇵🇾', '595', 9, 9),
  Pais('Peru', 'PE', '🇵🇪', '51', 8, 9),
  Pais('Polinésia Francesa', 'PF', '🇵🇫', '689', 6, 8),
  Pais('Polônia', 'PL', '🇵🇱', '48', 9, 9),
  Pais('Porto Rico', 'PR', '🇵🇷', '1', 10, 10),
  Pais('Portugal', 'PT', '🇵🇹', '351', 9, 9),
  Pais('Quênia', 'KE', '🇰🇪', '254', 9, 10),
  Pais('Quirguistão', 'KG', '🇰🇬', '996', 9, 9),
  Pais('Reino Unido', 'GB', '🇬🇧', '44', 9, 10),
  Pais('República Centro-Africana', 'CF', '🇨🇫', '236', 8, 8),
  Pais('República Democrática do Congo', 'CD', '🇨🇩', '243', 9, 9),
  Pais('República Dominicana', 'DO', '🇩🇴', '1', 10, 10),
  Pais('República Tcheca', 'CZ', '🇨🇿', '420', 9, 9),
  Pais('Reunião', 'RE', '🇷🇪', '262', 9, 9),
  Pais('Romênia', 'RO', '🇷🇴', '40', 9, 9),
  Pais('Ruanda', 'RW', '🇷🇼', '250', 9, 9),
  Pais('Rússia', 'RU', '🇷🇺', '7', 10, 10),
  Pais('Samoa', 'WS', '🇼🇸', '685', 5, 7),
  Pais('San Marino', 'SM', '🇸🇲', '378', 6, 10),
  Pais('Santa Lúcia', 'LC', '🇱🇨', '1', 10, 10),
  Pais('São Cristóvão e Névis', 'KN', '🇰🇳', '1', 10, 10),
  Pais('São Tomé e Príncipe', 'ST', '🇸🇹', '239', 7, 7),
  Pais('São Vicente e Granadinas', 'VC', '🇻🇨', '1', 10, 10),
  Pais('Senegal', 'SN', '🇸🇳', '221', 9, 9),
  Pais('Serra Leoa', 'SL', '🇸🇱', '232', 8, 8),
  Pais('Sérvia', 'RS', '🇷🇸', '381', 8, 9),
  Pais('Seychelles', 'SC', '🇸🇨', '248', 7, 7),
  Pais('Singapura', 'SG', '🇸🇬', '65', 8, 8),
  Pais('Síria', 'SY', '🇸🇾', '963', 9, 9),
  Pais('Somália', 'SO', '🇸🇴', '252', 7, 9),
  Pais('Sri Lanka', 'LK', '🇱🇰', '94', 9, 9),
  Pais('Sudão', 'SD', '🇸🇩', '249', 9, 9),
  Pais('Sudão do Sul', 'SS', '🇸🇸', '211', 9, 9),
  Pais('Suécia', 'SE', '🇸🇪', '46', 7, 9),
  Pais('Suíça', 'CH', '🇨🇭', '41', 9, 9),
  Pais('Suriname', 'SR', '🇸🇷', '597', 6, 7),
  Pais('Tailândia', 'TH', '🇹🇭', '66', 8, 9),
  Pais('Taiwan', 'TW', '🇹🇼', '886', 8, 9),
  Pais('Tajiquistão', 'TJ', '🇹🇯', '992', 9, 9),
  Pais('Tanzânia', 'TZ', '🇹🇿', '255', 9, 9),
  Pais('Timor-Leste', 'TL', '🇹🇱', '670', 7, 8),
  Pais('Togo', 'TG', '🇹🇬', '228', 8, 8),
  Pais('Tonga', 'TO', '🇹🇴', '676', 5, 7),
  Pais('Trinidad e Tobago', 'TT', '🇹🇹', '1', 10, 10),
  Pais('Tunísia', 'TN', '🇹🇳', '216', 8, 8),
  Pais('Turcomenistão', 'TM', '🇹🇲', '993', 8, 8),
  Pais('Turquia', 'TR', '🇹🇷', '90', 10, 10),
  Pais('Ucrânia', 'UA', '🇺🇦', '380', 9, 9),
  Pais('Uganda', 'UG', '🇺🇬', '256', 9, 9),
  Pais('Uruguai', 'UY', '🇺🇾', '598', 8, 8),
  Pais('Uzbequistão', 'UZ', '🇺🇿', '998', 9, 9),
  Pais('Vanuatu', 'VU', '🇻🇺', '678', 5, 7),
  Pais('Venezuela', 'VE', '🇻🇪', '58', 10, 10),
  Pais('Vietnã', 'VN', '🇻🇳', '84', 9, 10),
  Pais('Zâmbia', 'ZM', '🇿🇲', '260', 9, 9),
  Pais('Zimbábue', 'ZW', '🇿🇼', '263', 9, 10),
  ];

  static Pais porSigla(String? sigla) =>
      todos.firstWhere((p) => p.sigla == sigla, orElse: () => brasil);

  /// Países com o mesmo DDI (ex.: +1 = EUA, Canadá...): devolve o primeiro
  /// em ordem alfabética, ou o Brasil se não achar.
  static Pais porDdi(String? ddi) {
    if (ddi == null || ddi.isEmpty || ddi == '55') return brasil;
    if (ddi == '1') return porSigla('US');
    if (ddi == '7') return porSigla('RU');
    if (ddi == '44') return porSigla('GB');
    return todos.firstWhere((p) => p.ddi == ddi, orElse: () => brasil);
  }

  /// Busca por nome (sem acento) ou pelo código ("351", "+351").
  static List<Pais> buscar(String termo) {
    final t = _normal(termo.replaceAll('+', '').trim());
    if (t.isEmpty) return todos;
    return todos
        .where((p) => _normal(p.nome).contains(t) || p.ddi.startsWith(t) || p.sigla.toLowerCase() == t)
        .toList();
  }

  static String _normal(String s) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const para = 'aaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = de.indexOf(ch);
      b.write(i >= 0 ? para[i] : ch);
    }
    return b.toString();
  }
}
