/// Đọc con số và thời gian người dùng đã nói trong một tin nhắn tiếng Việt.
///
/// Dùng để bỏ số lượng và hạn do AI tự đoán (spec 0004, AC-20 và AC-21). Luật
/// cố ý nghiêng về phía không nhận: đọc không chắc thì coi như chưa nói.
class StatedAmountHelper {
  /// Mọi số lượng được nói trong [message]. [unitNames] là tên đơn vị của
  /// server, cộng thêm vào danh sách đơn vị cố định.
  static StatedNumbers statedNumbers(
    String message,
    Iterable<String> unitNames,
  ) {
    final units = {
      ..._fixedUnits,
      for (final name in unitNames) ?_firstWord(name),
    };
    return _NumberReader(_tokenize(message), units).read();
  }

  /// `true` khi [message] có nhắc thời gian cho phép giữ hạn [expiry] (chỉ xét
  /// ngày, tháng, năm).
  static bool allowsExpiry(String message, DateTime expiry) {
    final tokens = _tokenize(message);
    final dates = [
      for (final token in tokens)
        if (token.kind == _Kind.date) token,
    ];
    if (dates.isNotEmpty) {
      return dates.any(
        (d) =>
            d.day == expiry.day &&
            d.month == expiry.month &&
            (d.year == null || d.year == expiry.year),
      );
    }

    for (final (i, token) in tokens.indexed) {
      final before = i > 0 && tokens[i - 1].touchesNext ? tokens[i - 1] : null;
      final after = token.touchesNext ? tokens[i + 1] : null;
      switch (token.text) {
        case 'hạn' || 'hsd' || 'date' || 'mai' || 'mốt':
          return true;
        case 'chủ' when after?.text == 'nhật':
          return true;
        case 'thứ' when _weekdays.contains(after?.text):
          return true;
        case 'kia' when before?.text == 'ngày' || before?.text == 'hôm':
          return true;
        case 'ngày' || 'tuần' || 'tháng' || 'hôm':
          final counted =
              before != null &&
              (before.kind == _Kind.number ||
                  _numberWords.containsKey(before.text) ||
                  before.text == 'chục' ||
                  before.text == 'mươi');
          if (counted || _timeFollowers.contains(after?.text)) return true;
      }
    }
    return false;
  }

  /// Chữ thường, mỗi chữ có dấu là một ký tự, giữ nguyên dấu.
  static List<String> words(String text) => [
    for (final token in _tokenize(text))
      if (token.kind == _Kind.word) token.text,
  ];

  static String? _firstWord(String name) => words(name).firstOrNull;

  static const _fixedUnits = {
    'kg', 'g', 'quả', 'hộp', 'bó', 'chai', 'lít', 'phần', 'cân', 'ký', 'kí', //
    'ki', 'lạng', 'gam', 'gram', 'trái', 'củ', 'mớ', 'lon', 'gói', 'bịch',
    'túi', 'khay', 'vỉ', 'miếng', 'thìa', 'muỗng', 'bát', 'chén', 'cốc', 'ly',
    'cây', 'nhánh', 'tép', 'bìa', 'lát', 'khúc', 'con', 'nải', 'cái', 'hũ',
  };

  static const _weekdays = {
    'hai', 'ba', 'tư', 'năm', 'sáu', 'bảy', '2', '3', '4', '5', '6', '7', //
  };

  static const _timeFollowers = {'sau', 'tới', 'nữa', 'này'};

  static const _numberWords = <String, double>{
    'một': 1,
    'hai': 2,
    'ba': 3,
    'bốn': 4,
    'năm': 5,
    'sáu': 6,
    'bảy': 7,
    'tám': 8,
    'chín': 9,
    'mười': 10,
    'nửa': 0.5,
  };

  // Ngày: dạng dài đứng trước để được lấy trọn.
  static final _token = RegExp(
    r'(?<![0-9])(?:'
    r'(?<y1>[0-9]{4})-(?<m1>[0-9]{1,2})-(?<d1>[0-9]{1,2})'
    r'|(?<d2>[0-9]{1,2})(?<s2>[/-])(?<m2>[0-9]{1,2})\k<s2>(?<y2>[0-9]{4})'
    r'|(?<d3>[0-9]{1,2})(?<s3>[/-])(?<m3>[0-9]{1,2})'
    r')(?![0-9])'
    r'|(?<number>[0-9]+(?:[.,][0-9]+)*)'
    r'|(?<word>[\p{L}\p{M}]+)',
    unicode: true,
  );

  static final _letterBefore = RegExp(r'[\p{L}\p{M}]$', unicode: true);

  static List<_Token> _tokenize(String message) {
    final text = _compose(message.toLowerCase());
    final tokens = <_Token>[];
    var end = 0;

    void add(_Token token, int start, int stop) {
      if (tokens.isNotEmpty) {
        tokens.last.touchesNext = text.substring(end, start).trim().isEmpty;
      }
      tokens.add(token);
      end = stop;
    }

    for (final match in _token.allMatches(text)) {
      final raw = match[0]!;
      final word = match.namedGroup('word');
      final number = match.namedGroup('number');
      if (word != null) {
        add(_Token(_Kind.word, word), match.start, match.end);
      } else if (number != null) {
        // "F2", "x2" là mã, không phải số lượng.
        final attached = _letterBefore.hasMatch(
          text.substring(0, match.start),
        );
        add(
          _Token(_Kind.number, number)
            ..values = attached ? const [] : _parseNumber(number),
          match.start,
          match.end,
        );
      } else {
        final day = int.parse(
          match.namedGroup('d1') ??
              match.namedGroup('d2') ??
              match.namedGroup('d3')!,
        );
        final month = int.parse(
          match.namedGroup('m1') ??
              match.namedGroup('m2') ??
              match.namedGroup('m3')!,
        );
        final year = match.namedGroup('y1') ?? match.namedGroup('y2');
        final previous =
            tokens.isNotEmpty && text.substring(end, match.start).trim().isEmpty
            ? tokens.last.text
            : null;
        final fraction =
            match.namedGroup('s3') == '/' &&
            day > 0 &&
            day < month &&
            month <= 4 &&
            previous != 'hạn' &&
            previous != 'ngày';

        if (fraction) {
          add(
            _Token(_Kind.number, raw)
              ..values = [day / month]
              ..fraction = true,
            match.start,
            match.end,
          );
        } else if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
          add(
            _Token(_Kind.date, raw)
              ..day = day
              ..month = month
              ..year = year == null ? null : int.parse(year),
            match.start,
            match.end,
          );
        } else {
          // Không phải ngày thì từng cụm chữ số là một số.
          for (final part in RegExp('[0-9]+').allMatches(raw)) {
            add(
              _Token(_Kind.number, part[0]!)..values = _parseNumber(part[0]!),
              match.start + part.start,
              match.start + part.end,
            );
          }
        }
      }
    }
    return tokens;
  }

  /// "1.000" có thể là một nghìn hoặc một, nên trả cả hai.
  static List<double> _parseNumber(String text) {
    if (RegExp(r'^[0-9]+(?:[.,][0-9]+)?$').hasMatch(text)) {
      final parts = text.split(RegExp('[.,]'));
      return [
        double.parse(parts.join('.')),
        if (parts.length == 2 && parts[1].length == 3)
          double.parse(parts.join()),
      ];
    }
    if (RegExp(r'^[0-9]+(?:[.,][0-9]{3})+$').hasMatch(text)) {
      return [double.parse(text.replaceAll(RegExp('[.,]'), ''))];
    }
    return const [];
  }

  // Mỗi chuỗi: không dấu, huyền, sắc, hỏi, ngã, nặng.
  static const _vowels = {
    'a': 'aàáảãạ',
    'ă': 'ăằắẳẵặ',
    'â': 'âầấẩẫậ',
    'e': 'eèéẻẽẹ',
    'ê': 'êềếểễệ',
    'i': 'iìíỉĩị',
    'o': 'oòóỏõọ',
    'ô': 'ôồốổỗộ',
    'ơ': 'ơờớởỡợ',
    'u': 'uùúủũụ',
    'ư': 'ưừứửữự',
    'y': 'yỳýỷỹỵ',
  };

  static const _tones = ['̀', '́', '̉', '̃', '̣'];
  static const _modifiers = ['̂', '̆', '̛'];

  static final _parts = <String, ({String base, String mod, String tone})>{
    for (final MapEntry(:key, :value) in _vowels.entries)
      for (var i = 0; i < value.length; i++)
        value[i]: (
          base: key[0],
          mod: key.substring(1),
          tone: i == 0 ? '' : _tones[i - 1],
        ),
  };

  /// Ghép dấu rời vào chữ cái (NFC cho chữ tiếng Việt), không thêm thư viện.
  static String _compose(String text) {
    final result = StringBuffer();
    var i = 0;
    while (i < text.length) {
      var char = text[i];
      var next = i + 1;
      final parts = _parts[char];
      if (parts != null) {
        var mod = parts.mod;
        var tone = parts.tone;
        while (next < text.length) {
          final mark = text[next];
          if (mod.isEmpty && _modifiers.contains(mark)) {
            mod = mark;
          } else if (tone.isEmpty && _tones.contains(mark)) {
            tone = mark;
          } else {
            break;
          }
          next++;
        }
        final composed = _vowels['${parts.base}$mod'];
        if (composed != null) {
          char = composed[tone.isEmpty ? 0 : _tones.indexOf(tone) + 1];
        } else {
          next = i + 1;
        }
      }
      result.write(char);
      i = next;
    }
    return result.toString();
  }
}

/// Tập số đã nói trong một tin nhắn.
class StatedNumbers {
  StatedNumbers._(this._exact, this._fractions);

  final Set<double> _exact;
  final Set<double> _fractions;

  Set<double> get values => {..._exact, ..._fractions};

  /// Số từ phân số cho sai số 0,01 ("1/3" và 0,33), số khác phải bằng đúng.
  bool allows(double quantity) =>
      _exact.any((v) => (v - quantity).abs() <= 1e-9) ||
      _fractions.any((v) => (v - quantity).abs() <= 0.01);
}

enum _Kind { word, number, date }

class _Token {
  _Token(this.kind, this.text);

  final _Kind kind;
  final String text;

  /// Chỉ có khoảng trắng (hoặc không gì) giữa token này và token sau.
  bool touchesNext = false;
  List<double> values = const [];
  bool fraction = false;
  int day = 0;
  int month = 0;
  int? year;
}

/// Ghép các cụm số rồi loại số không phải số lượng.
class _NumberReader {
  _NumberReader(this.tokens, this.units);

  final List<_Token> tokens;
  final Set<String> units;

  final _exact = <double>{};
  final _fractions = <double>{};

  static const _bigWords = {'mươi', 'trăm', 'nghìn', 'ngàn'};
  static const _notAfter = {'ngày', 'tháng', 'năm', 'thứ'};
  static const _notBefore = {
    'ngày', 'tuần', 'tháng', 'hôm', 'giờ', 'phút', 'người', 'món', 'bữa', //
  };

  /// Chữ của token liền sau [i], `null` khi không liền kề.
  String? _after(int i) => tokens[i].touchesNext ? tokens[i + 1].text : null;

  String? _before(int i) =>
      i > 0 && tokens[i - 1].touchesNext ? tokens[i - 1].text : null;

  bool _isNumberWord(String? text) =>
      StatedAmountHelper._numberWords.containsKey(text);

  StatedNumbers read() {
    var i = 0;
    while (i < tokens.length) {
      i = _readAt(i);
    }
    return StatedNumbers._(_exact, _fractions);
  }

  /// Đọc cụm bắt đầu ở [i], trả vị trí đọc tiếp.
  int _readAt(int i) {
    final token = tokens[i];

    if (token.kind == _Kind.number) {
      final (end, add, multiply) = _tail(i);
      for (final value in token.values) {
        _keep(i, end, value * multiply + add, fraction: token.fraction);
      }
      return end + 1;
    }
    if (token.kind == _Kind.date) return i + 1;

    final word = token.text;
    if (_isNumberWord(word)) {
      if (word == 'một' && _after(i) == 'nửa') {
        final (end, add, multiply) = _tail(i + 1);
        _keep(i, end, 0.5 * multiply + add);
        return end + 1;
      }
      // "mười hai", "hai ba": không đọc được, bỏ cả cụm.
      var last = i;
      while (_isNumberWord(_after(last))) {
        last++;
      }
      if (last > i || _bigWords.contains(_after(i))) return _tail(last).$1 + 1;

      final (end, add, multiply) = _tail(i);
      final alone = end == i;
      final needsUnit = word == 'một' || word == 'chín';
      final calendarYear =
          word == 'năm' &&
          (const {'mới', 'nay', 'ngoái'}.contains(_after(i)) ||
              RegExp(r'^[0-9]{4}$').hasMatch(_after(i) ?? ''));
      if (!calendarYear &&
          !(alone && needsUnit && !units.contains(_after(i)))) {
        _keep(i, end, StatedAmountHelper._numberWords[word]! * multiply + add);
      }
      return end + 1;
    }

    final loose = !_bigWords.contains(_before(i));
    if (word == 'chục' && loose) {
      final half = _after(i) == 'rưỡi';
      final end = half ? i + 1 : i;
      _keep(i, end, half ? 15 : 10);
      return end + 1;
    }
    if (units.contains(word) && _after(i) == 'rưỡi' && loose) {
      _keep(i, i + 1, 1.5);
      return i + 2;
    }
    return i + 1;
  }

  /// Phần đuôi sau con số ở [i]: "chục", "rưỡi", "<đơn vị> rưỡi". Giá trị cuối
  /// là `số * multiply + add`.
  (int end, double add, double multiply) _tail(int i) {
    final next = _after(i);
    if (next == 'chục') {
      return _after(i + 1) == 'rưỡi' ? (i + 2, 5, 10) : (i + 1, 0, 10);
    }
    if (next == 'rưỡi') return (i + 1, 0.5, 1);
    if (units.contains(next) && _after(i + 1) == 'rưỡi') {
      return (i + 2, 0.5, 1);
    }
    return (i, 0, 1);
  }

  void _keep(int start, int end, double value, {bool fraction = false}) {
    if (_notAfter.contains(_before(start)) ||
        _notBefore.contains(_after(end))) {
      return;
    }
    (fraction ? _fractions : _exact).add(value);
  }
}
