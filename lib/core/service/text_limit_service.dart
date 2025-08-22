class TextLimitService {
  // Loại bỏ dấu tiếng Việt
  String removeDiacritics(String str) {
    const withDiacritics =
        'àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬĐÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴ';
    const withoutDiacritics =
        'aaaaaăăăăăăââââââđeeeeeêêêêêiiiiioooooôôôôôơơơơơuuuuuưưưưưyyyyyAAAAAĂĂĂĂĂĂÂÂÂÂÂÂĐEEEEEÊÊÊÊÊIIIIIOOOOOÔÔÔÔÔƠƠƠƠƠUUUUUƯƯƯƯƯYYYYY';

    String result = str;
    for (int i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }
    return result;
  }

  // Kiểm tra độ dài chuỗi sau khi loại bỏ dấu
  bool isWithinLimit(String text, int maxLength) {
    String normalizedText = removeDiacritics(text);
    return normalizedText.length <= maxLength;
  }

  // Trả về số ký tự còn thiếu hoặc dư thừa
  int characterDifference(String text, int maxLength) {
    String normalizedText = removeDiacritics(text);
    return maxLength - normalizedText.length;
  }

  // Cắt chuỗi theo giới hạn (đếm không dấu nhưng giữ nguyên dấu trong kết quả)
  String limitText(String text, int maxLength) {
    String normalizedText = removeDiacritics(text);
    if (normalizedText.length <= maxLength) {
      return text;
    }

    int count = 0;
    String result = '';
    for (int i = 0; i < text.length; i++) {
      String char = text[i];
      String normalizedChar = removeDiacritics(char);
      count += normalizedChar.length;
      if (count > maxLength) {
        break;
      }
      result += char;
    }
    return '$result...';
  }

  // Tạo thông báo chi tiết về giới hạn ký tự
  String createLimitMessage(String text, int maxLength) {
    String normalizedText = removeDiacritics(text);
    int currentLength = normalizedText.length;
    int diff = currentLength - maxLength;

    if (diff <= 0) {
      return 'Tên hợp lệ (còn ${-diff} ký tự)';
    } else {
      return 'Tên vượt quá giới hạn $diff ký tự (giới hạn $maxLength ký tự không dấu)';
    }
  }
}
