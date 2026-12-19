import 'package:fasa/fasa.dart';
import 'package:test/test.dart';

void main() {
  group('Test parsing LTR expressions', () {
    setUp(() {
      // Additional setup goes here.
    });

    test('Entry should be parsed from regular text', () {
      var expressions = [
        '3k potatoes',
        '3.0k potatoes',
        '3000 potatoes',
        '3000.00 potatoes',
      ];
      for (var expr in expressions) {
        // print('trying to parse $expr');
        var entry = Entry.parseLine(expr);
        expect(entry.amount, 3000.00, reason: "failed with expression $expr");
        expect(entry.description, 'potatoes', reason: "failed with expression $expr");
      }
    });

    test('Description shorthand should not be treated as denomination', () {
      var expressions = {
        '3000 3m metal': 3000.00,
        '3k 3m metal': 3000.00,
        '2500 3m metal': 2500.00,
        '3k 3m metal and sheets': 3000.00,
      };
      expressions.forEach((expr, expectedAmount) {
        var entry = Entry.tryParse(expr);
        expect(entry.amount, expectedAmount,
            reason: "failed with expression $expr");
        expect(entry.description, expr.split(' ').skip(1).join(' '),
            reason: "failed with expression $expr");
      });
    });
  });

  group('Test parsing RTL expressions', () {
    setUp(() {
      // Additional setup goes here.
    });

    test('Entry should be parsed from regular text', () {
      var expressions = [
        'potatoes 3k',
        'potatoes 3000',
        'potatoes 3.0k',
        'potatoes 3000.00',
        'potatoes 3k',
        'potatoes 3k',
        'potatoes 3j',
        'potatoes 3l',
      ];
      for (var expr in expressions) {
        var entry = Entry.parseLineRTL(expr);
        expect(entry.amount, 3000.00, reason: "failed with expression $expr");
        expect(entry.description, 'potatoes', reason: "failed with expression $expr");
      }
    });

    test('Description shorthand should not be treated as denomination', () {
      var expressions = [
        'metal 3m 3000',
        'metal 3m 3k',
      ];
      for (var expr in expressions) {
        var entry = Entry.tryParse(expr);
        expect(entry.amount, 3000.00, reason: "failed with expression $expr");
        expect(entry.description, 'metal 3m',
            reason: "failed with expression $expr");
      }
    });
  });

  group('test tryParse logic with shorthand expansion', () {
    var expressions = [
      '3k*3',
      '3000*3',
      '3.0k*3',
      '0.15*20*3k',
    ];
    for (var expr in expressions) {
      test('should expand shorthand and evaluate: $expr', () {
        // print('trying to parse $expr');
        var entry = Entry.tryParse(expr);
        expect(entry.amount, 9000.00, reason: "failed with expression $expr");

      },);
    }
  });
  group('Test tag parsing logic', () {
    setUp(() {
      // Additional setup goes here.
    });

    test('Empty tags when text is empty', () {
      expect([], parseTags(""));
    });
    test('Tags can be parsed from text', () {
      expect(['food', 'groceries', 'stuff'], parseTags("[food,groceries,stuff]"));
    });
    test('Weird tags', () {
      expect(['food', 'groceries', 'stuff'], parseTags("[[food],[groceries],[stuff]]"));
    });
    test('Weird tags with empty tags', () {
      expect(['food', 'groceries', 'stuff'], parseTags("[[food],,,,,,[groceries],[stuff]]"));
    });

    test('Tags are trimmed can be parsed from text', () {
      expect(['food', 'groceries', 'stuff'], parseTags("[food    ,   groceries,   stuff  ]"));
    });
  });


}
