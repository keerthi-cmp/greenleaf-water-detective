import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const GreenleafApp());
}

class GreenleafApp extends StatelessWidget {
  const GreenleafApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Greenleaf Water Detective',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF168568),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F8F3),
      ),
      home: const GamePage(),
    );
  }
}

class Puzzle {
  final String story;
  final String question;
  final int answer;
  final List<int> options;
  final String explanation;

  const Puzzle({
    required this.story,
    required this.question,
    required this.answer,
    required this.options,
    required this.explanation,
  });
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final Random random = Random();

  int difficulty = 1;
  int questionNumber = 0;
  int score = 0;
  int? selectedAnswer;
  bool answered = false;
  bool finished = false;

  List<Puzzle> puzzles = [];

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    final newPuzzles = List.generate(
      5,
      (_) => generatePuzzle(difficulty),
    );

    setState(() {
      puzzles = newPuzzles;
      questionNumber = 0;
      score = 0;
      selectedAnswer = null;
      answered = false;
      finished = false;
    });
  }

  Puzzle generatePuzzle(int level) {
    late int tank;
    late int usage;
    late int hours;

    if (level == 1) {
      tank = 20 + random.nextInt(21);
      usage = 2 + random.nextInt(4);
      hours = 1 + random.nextInt(4);
    } else if (level == 2) {
      tank = 60 + random.nextInt(41);
      usage = 4 + random.nextInt(7);
      hours = 2 + random.nextInt(5);
    } else {
      tank = 120 + random.nextInt(81);
      usage = 7 + random.nextInt(9);
      hours = 3 + random.nextInt(7);
    }

    // Ensure the tank contains enough water for the scenario.
    while (tank - usage * hours < 0) {
      tank += 10;
    }

    final answer = tank - usage * hours;
    final options = <int>{answer};

    // Create three distinct incorrect options.
    while (options.length < 4) {
      final offset = 1 + random.nextInt(12);
      final candidate = random.nextBool()
          ? answer + offset
          : max(0, answer - offset);

      options.add(candidate);
    }

    final shuffledOptions = options.toList()..shuffle(random);

    return Puzzle(
      story: 'The greenhouse tank contains $tank litres of water. '
          'The plants use $usage litres every hour.',
      question: 'How many litres remain after $hours hours?',
      answer: answer,
      options: shuffledOptions,
      explanation: '$tank − ($usage × $hours) = $answer litres remain.',
    );
  }

  void chooseAnswer(int answer) {
    if (answered || finished) return;

    setState(() {
      selectedAnswer = answer;
      answered = true;

      if (answer == puzzles[questionNumber].answer) {
        score += 10;
      }
    });
  }

  void nextQuestion() {
    if (questionNumber == puzzles.length - 1) {
      setState(() {
        finished = true;
      });
      return;
    }

    setState(() {
      questionNumber++;
      selectedAnswer = null;
      answered = false;
    });
  }

  void changeDifficulty(int? value) {
    if (value == null || value == difficulty) return;

    setState(() {
      difficulty = value;
    });

    startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Greenleaf Detective',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFE0F2E8),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: finished ? buildResults() : buildGame(),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildGame() {
    final puzzle = puzzles[questionNumber];

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF168568),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CASE FILE 001',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 8),
              Text(
                'Save the Greenhouse!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Study the evidence. Solve the water puzzle.',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Difficulty level',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: difficulty,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
          items: const [
            DropdownMenuItem(
              value: 1,
              child: Text('Level 1 — Junior Detective'),
            ),
            DropdownMenuItem(
              value: 2,
              child: Text('Level 2 — Field Investigator'),
            ),
            DropdownMenuItem(
              value: 3,
              child: Text('Level 3 — Master Investigator'),
            ),
          ],
          onChanged: changeDifficulty,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Puzzle ${questionNumber + 1} of ${puzzles.length}'),
            Text(
              'Score: $score',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF168568),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (questionNumber + 1) / puzzles.length,
          minHeight: 7,
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFF168568),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE8DF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🔎 EVIDENCE FOUND',
                style: TextStyle(
                  color: Color(0xFF168568),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                puzzle.story,
                style: const TextStyle(fontSize: 17, height: 1.5),
              ),
              const SizedBox(height: 18),
              Text(
                puzzle.question,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Choose your answer',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...puzzle.options.map(buildOption),
        if (answered) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selectedAnswer == puzzle.answer
                  ? const Color(0xFFDDF5E5)
                  : const Color(0xFFFFE9D9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedAnswer == puzzle.answer
                      ? 'Correct! +10 points'
                      : 'Not quite — check the calculation.',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(puzzle.explanation),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: nextQuestion,
            child: Text(
              questionNumber == puzzles.length - 1
                  ? 'View case results'
                  : 'Next puzzle',
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget buildOption(int option) {
    final puzzle = puzzles[questionNumber];
    final isCorrect = option == puzzle.answer;
    final isSelected = option == selectedAnswer;

    Color background = Colors.white;
    Color borderColor = const Color(0xFFDCE8DF);

    if (answered && isCorrect) {
      background = const Color(0xFFDDF5E5);
      borderColor = const Color(0xFF168568);
    } else if (answered && isSelected) {
      background = const Color(0xFFFFE9D9);
      borderColor = Colors.deepOrange;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: borderColor),
          ),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFE0F2E8),
              child: Text('${puzzle.options.indexOf(option) + 1}'),
            ),
            title: Text('$option litres'),
            trailing: answered && isCorrect
                ? const Icon(
                    Icons.check_circle,
                    color: Color(0xFF168568),
                  )
                : null,
            onTap: answered ? null : () => chooseAnswer(option),
          ),
        ),
      ),
    );
  }

  Widget buildResults() {
    final percentage = (score / (puzzles.length * 10) * 100).round();

    final String message;
    if (percentage == 100) {
      message = 'Amazing detective work!';
    } else if (percentage >= 60) {
      message = 'Great effort, investigator!';
    } else {
      message = 'Keep practising. Every clue helps!';
    }

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: max(
            0.0,
            MediaQuery.sizeOf(context).height - 180,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.eco,
              size: 82,
              color: Color(0xFF168568),
            ),
            const SizedBox(height: 16),
            const Text(
              'Case complete!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    '$score / ${puzzles.length * 10}',
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF168568),
                    ),
                  ),
                  const Text('Total points'),
                  const SizedBox(height: 14),
                  Text('$percentage% accuracy'),
                  const SizedBox(height: 8),
                  Text('Difficulty level: $difficulty'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: startGame,
                icon: const Icon(Icons.refresh),
                label: const Text('Play again'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  final nextLevel = difficulty == 3 ? 1 : difficulty + 1;
                  changeDifficulty(nextLevel);
                },
                child: const Text('Try another difficulty'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}