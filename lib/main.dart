
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ElahCalculatorApp());
}

class ElahCalculatorApp extends StatelessWidget {
  const ElahCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'الإله حاسبه',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0B0F),
        fontFamily: 'sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4AF37),
          brightness: Brightness.dark,
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String display = '0';
  double? firstNumber;
  String? operation;
  bool waitingForNumber = false;

  void inputNumber(String number) {
    setState(() {
      if (waitingForNumber) {
        display = number;
        waitingForNumber = false;
      } else if (display == '0') {
        display = number;
      } else {
        display += number;
      }
    });
  }

  void inputDecimal() {
    setState(() {
      if (waitingForNumber) {
        display = '0.';
        waitingForNumber = false;
      } else if (!display.contains('.')) {
        display += '.';
      }
    });
  }

  void chooseOperation(String op) {
    setState(() {
      firstNumber = double.tryParse(display) ?? 0;
      operation = op;
      waitingForNumber = true;
    });
  }

  void calculate() {
    if (firstNumber == null || operation == null) return;

    final secondNumber = double.tryParse(display) ?? 0;
    double result;

    switch (operation) {
      case '+':
        result = firstNumber! + secondNumber;
        break;
      case '-':
        result = firstNumber! - secondNumber;
        break;
      case '×':
        result = firstNumber! * secondNumber;
        break;
      case '÷':
        if (secondNumber == 0) {
          setState(() {
            display = 'خطأ';
            firstNumber = null;
            operation = null;
          });
          return;
        }
        result = firstNumber! / secondNumber;
        break;
      default:
        return;
    }

    setState(() {
      display = result % 1 == 0
          ? result.toInt().toString()
          : result.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '');
      firstNumber = null;
      operation = null;
      waitingForNumber = true;
    });
  }

  void clear() {
    setState(() {
      display = '0';
      firstNumber = null;
      operation = null;
      waitingForNumber = false;
    });
  }

  void deleteLast() {
    setState(() {
      if (display.length > 1) {
        display = display.substring(0, display.length - 1);
      } else {
        display = '0';
      }
    });
  }

  void handleButton(String value) {
    HapticFeedback.lightImpact();

    if (value == 'C') {
      clear();
    } else if (value == '⌫') {
      deleteLast();
    } else if (value == '.') {
      inputDecimal();
    } else if (value == '=') {
      calculate();
    } else if (['+', '-', '×', '÷'].contains(value)) {
      chooseOperation(value);
    } else {
      inputNumber(value);
    }
  }

  Widget calcButton(String text, {bool gold = false, bool wide = false}) {
    return Expanded(
      flex: wide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: ElevatedButton(
          onPressed: () => handleButton(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: gold
                ? const Color(0xFFD4AF37)
                : const Color(0xFF202027),
            foregroundColor: gold ? Colors.black : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: gold
                    ? const Color(0xFFFFD966)
                    : const Color(0xFF303039),
              ),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111117),
        centerTitle: true,
        title: const Text(
          'الإله حاسبه',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomRight,
                decoration: BoxDecoration(
                  color: const Color(0xFF15151D),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: const Color(0xFF5E4B1B),
                    width: 1.5,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    display,
                    style: const TextStyle(
                      color: Color(0xFFFFD966),
                      fontSize: 54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                calcButton('C', gold: true),
                calcButton('⌫'),
                calcButton('÷', gold: true),
              ],
            ),
            Row(
              children: [
                calcButton('7'),
                calcButton('8'),
                calcButton('9'),
                calcButton('×', gold: true),
              ],
            ),
            Row(
              children: [
                calcButton('4'),
                calcButton('5'),
                calcButton('6'),
                calcButton('-', gold: true),
              ],
            ),
            Row(
              children: [
                calcButton('1'),
                calcButton('2'),
                calcButton('3'),
                calcButton('+', gold: true),
              ],
            ),
            Row(
              children: [
                calcButton('0', wide: true),
                calcButton('.'),
                calcButton('=', gold: true),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}