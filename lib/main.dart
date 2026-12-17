import 'package:flutter/material.dart';

void main() => runApp(const QuestionCreatorApp());

class QuestionCreatorApp extends StatelessWidget {
  const QuestionCreatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Question Creator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const CreateQuestionScreen(),
    );
  }
}

enum QuestionType { trueFalse, multipleChoice }

class CreateQuestionScreen extends StatefulWidget {
  const CreateQuestionScreen({super.key});

  @override
  State<CreateQuestionScreen> createState() =>
      _CreateQuestionScreenState();
}

class _CreateQuestionScreenState extends State<CreateQuestionScreen> {
  // Gives access to the Form so we can validate it.
  final _formKey = GlobalKey<FormState>();

  // Controllers read the text typed in the fields.
  final _questionController = TextEditingController();
  final _optionControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  QuestionType _type = QuestionType.trueFalse;

  // True/False: 0 = True, 1 = False. Multiple Choice: option index 0 to 3.
  int? _correct;

  @override
  void dispose() {
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isMultipleChoice => _type == QuestionType.multipleChoice;

  List<String> get _answerLabels => _isMultipleChoice
      ? ['Option 1', 'Option 2', 'Option 3', 'Option 4']
      : ['True', 'False'];

  void _save() {
    // Runs every validator and shows the error messages.
    if (!_formKey.currentState!.validate()) return;

    final lines = <String>[
      'Question: ${_questionController.text.trim()}',
      'Type: ${_isMultipleChoice ? 'Multiple Choice' : 'True/False'}',
    ];

    if (_isMultipleChoice) {
      for (int i = 0; i < _optionControllers.length; i++) {
        final text = _optionControllers[i].text.trim();
        if (text.isNotEmpty) lines.add('Option ${i + 1}: $text');
      }
      lines.add(
        'Correct answer: ${_optionControllers[_correct!].text.trim()}',
      );
    } else {
      lines.add('Correct answer: ${_answerLabels[_correct!]}');
    }

    final data = lines.join('\n');
    debugPrint(data); // Console

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Question Saved'),
        content: SingleChildScrollView(child: Text(data)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Question'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        // SingleChildScrollView keeps all fields alive, so all get validated.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _questionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Question text',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Question cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<QuestionType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Question type',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: QuestionType.trueFalse,
                    child: Text('True/False'),
                  ),
                  DropdownMenuItem(
                    value: QuestionType.multipleChoice,
                    child: Text('Multiple Choice'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                    _correct =
                        null; // The old answer no longer applies.
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_isMultipleChoice)
                for (
                  int i = 0;
                  i < _optionControllers.length;
                  i++
                ) ...[
                  TextFormField(
                    controller: _optionControllers[i],
                    decoration: InputDecoration(
                      labelText: 'Option ${i + 1}',
                      border: const OutlineInputBorder(),
                    ),
                    // The message is shown once, under the first option.
                    validator: (_) {
                      final allEmpty = _optionControllers.every(
                        (c) => c.text.trim().isEmpty,
                      );
                      if (i == 0 && allEmpty) {
                        return 'Fill at least one option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              DropdownButtonFormField<int>(
                // A new key rebuilds the dropdown when the type changes.
                key: ValueKey(_type),
                initialValue: _correct,
                decoration: const InputDecoration(
                  labelText: 'Correct answer',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (int i = 0; i < _answerLabels.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(_answerLabels[i]),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _correct = value),
                validator: (value) {
                  if (value == null)
                    return 'Choose the correct answer';
                  if (_isMultipleChoice &&
                      _optionControllers[value].text.trim().isEmpty) {
                    return 'The chosen option is empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
