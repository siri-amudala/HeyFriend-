import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Voice System Language Detection Tests', () {
    String detectLanguage(String text) {
      if (RegExp(r'[\u0C00-\u0C7F]').hasMatch(text)) {
        return 'Telugu';
      } else if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) {
        return 'Hindi';
      }
      return 'English';
    }

    test('Should detect English correctly', () {
      expect(detectLanguage('Hello, how are you today?'), equals('English'));
      expect(detectLanguage('I am doing great!'), equals('English'));
    });

    test('Should detect Telugu correctly', () {
      expect(detectLanguage('ఎలా ఉన్నారు?'), equals('Telugu'));
      expect(detectLanguage('నా పేరు రాము.'), equals('Telugu'));
      expect(detectLanguage('హలో ఎలా ఉన్నారు'), equals('Telugu'));
    });

    test('Should detect Hindi correctly', () {
      expect(detectLanguage('आप कैसे हैं?'), equals('Hindi'));
      expect(detectLanguage('मेरा नाम अमित है।'), equals('Hindi'));
      expect(detectLanguage('नमस्ते दोस्त'), equals('Hindi'));
    });
  });
}
