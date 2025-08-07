import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TranslatorScreen(),
    );
  }
}

class TranslatorScreen extends StatefulWidget {
  @override
  _TranslatorScreenState createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final SpeechToText _speech = SpeechToText();
  String _text = "";
  String _translation = "";
  String _sourceLang = "en";
  String _targetLang = "es";
  final TextEditingController _textController = TextEditingController(); // Added controller

  Future<void> _translateText() async {
    final response = await http.post(
      Uri.parse("http://10.0.2.2:8000/translate"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "text": _text,
        "source_lang": _sourceLang,
        "target_lang": _targetLang,
      }),
    );

    if (response.statusCode == 200) {
      setState(() {
        _translation = jsonDecode(response.body)["translation"];
      });
    }
  }

  void _listen() async {
    if (!_speech.isListening) {
      bool available = await _speech.initialize();
      if (available) {
        _speech.listen(
          onResult: (result) => setState(() {
            _text = result.recognizedWords;
            _textController.text = _text; // Update controller text
          }),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AI Translator")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _textController, // Use the controller
              onChanged: (text) => _text = text,
              decoration: InputDecoration( // Optional: Add decoration
                border: OutlineInputBorder(),
                labelText: 'Enter text',
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _listen,
              child: Text("🎤 Speak"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _translateText,
              child: Text("Translate"),
            ),
            SizedBox(height: 20),
            Text("Translation:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(_translation),
          ],
        ),
      ),
    );
  }
}