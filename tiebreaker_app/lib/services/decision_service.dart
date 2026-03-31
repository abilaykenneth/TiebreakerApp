import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/decision_result.dart';
import 'package:flutter/foundation.dart';

class DecisionService extends ChangeNotifier {
  DecisionResult? currentResult;
  bool isLoading = false;
  String? errorMessage;

  final String _apiKey = "";

  Future<void> analyzeDecision(String decisionPrompt) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );

      final prompt = '''
You are an expert decision-making assistant.

The user is trying to decide: "$decisionPrompt".

Respond ONLY in valid JSON format like this:

{
  "prosAndCons": "markdown text here",
  "comparisonTable": "markdown table here",
  "swotAnalysis": "markdown text here"
}

Rules:
- Do NOT include any extra text
- Do NOT wrap in markdown (no ``` blocks)
- Keep formatting clean and readable
''';

      final response =
      await model.generateContent([Content.text(prompt)]);

      final text = response.text ?? "";

      final Map<String, dynamic> data = jsonDecode(text);

      currentResult = DecisionResult(
        decision: decisionPrompt,
        prosAndCons: data["prosAndCons"] ?? "NO DATA",
        comparisonTable: data["comparisonTable"] ?? "NO TABLE",
        swotAnalysis: data["swotAnalysis"] ?? "NO SWOT",
      );
    } catch (e) {
      errorMessage = 'Failed: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}