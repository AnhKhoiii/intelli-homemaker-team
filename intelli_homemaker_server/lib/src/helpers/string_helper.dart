class StringHelper {
  static String removeDiacritics(String str) {
    const vietnameseMap = {
      'a': 'á,à,ả,ã,ạ,ă,ắ,ằ,ẳ,ẵ,ặ,â,ấ,ầ,ẩ,ẫ,ậ',
      'e': 'é,è,ẻ,ẽ,ẹ,ê,ế,ề,ể,ễ,ệ',
      'i': 'í,ì,ỉ,ĩ,ị',
      'o': 'ó,ò,ỏ,õ,ọ,ô,ố,ồ,ổ,ỗ,ộ,ơ,ớ,ờ,ở,ỡ,ợ',
      'u': 'ú,ù,ủ,ũ,ụ,ư,ứ,ừ,ử,ữ,ự',
      'y': 'ý,ỳ,ỷ,ỹ,ỵ',
      'd': 'đ',
    };

    var result = str.toLowerCase();
    vietnameseMap.forEach((nonDiacritic, diacritics) {
      for (var char in diacritics.split(',')) {
        result = result.replaceAll(char, nonDiacritic);
      }
    });
    return result;
  }

  static String normalizeString(String str) {
    return removeDiacritics(str).toLowerCase().trim();
  }

  static bool equalsNormalized(String a, String b) {
    return normalizeString(a) == normalizeString(b);
  }

  static bool containsNormalized(String source, String keyword) {
    return normalizeString(source).contains(normalizeString(keyword));
  }
}
