import 'package:flutter/material.dart';

class SubmitAnswerWidget extends StatefulWidget {
  final Map<String, dynamic> questionData;
  final int currentRound;
  final String sessionId;
  final Function(int) onSubmit;

  const SubmitAnswerWidget({
    super.key,
    required this.questionData,
    required this.currentRound,
    required this.sessionId,
    required this.onSubmit,
  });

  @override
  State<SubmitAnswerWidget> createState() => _SubmitAnswerWidgetState();
}

class _SubmitAnswerWidgetState extends State<SubmitAnswerWidget> {
  int _answerNumber = 0;
  double _sumScale = 1.0;
  double _submitScale = 1.0;

  void _increment() {
    setState(() {
      _answerNumber += 1;
    });
  }

  void _submit() {
    widget.onSubmit(_answerNumber);
    setState(() {
      _answerNumber = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double buttonHeight = screenHeight * 0.1;
    if (buttonHeight > 200) {
      buttonHeight = 200;
    }
    double numberHeight = screenHeight * 0.05;
    if (numberHeight > 200) {
      numberHeight = 200;
    }
    double numberWidth = screenWidth * 0.2;
    if (numberWidth > 200) {
      numberWidth = 200;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Nút tăng số
        InkWell(
          onTap: _increment,
          onHighlightChanged: (isPressed) {
            setState(() {
              _sumScale = isPressed ? 0.9 : 1.0;
            });
          },
          child: AnimatedScale(
            scale: _sumScale,
            duration: const Duration(milliseconds: 100),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  "assets/png/sum.png",
                  height: buttonHeight,
                  width: buttonHeight,
                  fit: BoxFit.fill,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Hiển thị số
        Container(
          width: numberWidth,
          height: numberHeight,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/png/button.png'),
              fit: BoxFit.fill,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '$_answerNumber',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Nút submit
        InkWell(
          onTap: _submit,
          onHighlightChanged: (isPressed) {
            setState(() {
              _submitScale = isPressed ? 0.9 : 1.0;
            });
          },
          child: AnimatedScale(
            scale: _submitScale,
            duration: const Duration(milliseconds: 100),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  "assets/png/submit.png",
                  height: buttonHeight,
                  width: buttonHeight,
                  fit: BoxFit.fill,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
