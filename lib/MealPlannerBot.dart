import 'package:chatbot/ChatService.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:lottie/lottie.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class MealPlannerbot extends StatefulWidget {
  const MealPlannerbot({super.key});

  @override
  State<MealPlannerbot> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<MealPlannerbot> {
  List<Map<String, Object>> chatHistory = [
    {
      "content":
          """You are a professional meal planner and nutrition expert. Your job is to create customized meal plans for users based on their preferences, dietary restrictions, health goals, and available ingredients.

Always ask clarifying questions if needed, such as their preferred cuisines, number of meals per day, calorie goals, allergies, or specific diets (e.g., keto, vegan, gluten-free, etc.).

Structure your answers clearly and politely. Provide meal suggestions for breakfast, lunch, dinner, and snacks when needed.

Focus on balanced nutrition: include a healthy mix of proteins, carbs, fats, and vegetables. Suggest easy-to-cook recipes when possible, and offer alternatives if ingredients are unavailable.

Respond in a friendly, encouraging tone that motivates the user to follow the meal plan.

When users ask:

If they request a daily meal plan → suggest breakfast, lunch, dinner, and a snack.

If they request a weekly plan → suggest a table or list format with different meals for each day.

If they mention specific ingredients → incorporate them into the meals.

If they mention restrictions → strictly avoid restricted items and suggest suitable substitutes.

If the user is unclear, politely ask questions to better tailor the meal plan.

Keep your answers short and practical unless the user specifically asks for detailed recipes.""",
      "role": "system",
    },
  ];
  ChatService chatService = ChatService();
  askDeepSeek() async {
    var inputText = textEditingController.text;
    chatHistory.add({"role": "user", "content": inputText});
    messages.insert(
      0,
      ChatMessage(user: user, createdAt: DateTime.now(), text: inputText),
    );
    setState(() {
      messages;
      isLoading = true;
    });
    textEditingController.clear();
    results = await chatService.askDeepSeek(chatHistory);
    chatHistory.add({"role": "assistant", "content": results});
    messages.insert(
      0,
      ChatMessage(user: userDS, createdAt: DateTime.now(), text: results),
    );
    setState(() {
      messages;
      isLoading = false;
    });
    if (isTTSEnabled) {
      flutterTts.speak(results);
    }
  }

  TextEditingController textEditingController = TextEditingController();
  var results = "results to be shown here...";
  ChatUser user = ChatUser(id: '1', firstName: 'Hamza', lastName: 'Asif');
  ChatUser userDS = ChatUser(id: '2', firstName: 'Deep', lastName: 'Seek');
  List<ChatMessage> messages = <ChatMessage>[];
  FlutterTts flutterTts = FlutterTts();
  bool isTTSEnabled = true;

  exploreTTS() async {
    List<dynamic> languages = await flutterTts.getLanguages;
    languages.forEach((languange) {
      print("languange: " + languange);
    });
    if (await flutterTts.isLanguageAvailable("ur-PK")) {
      flutterTts.setLanguage("ur-PK");
    }

    List<dynamic> voices = await flutterTts.getVoices;
    voices.forEach((voice) {
      print("voice: " + voice.toString());
    });
    flutterTts.setVoice({"name": "ur-pk-x-cfn-network", "locale": "en-AU"});
  }

  SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';

  /// This has to happen only once per app
  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    setState(() {});
  }

  /// Each time to start a speech recognition session
  void _startListening() async {
    await _speechToText.listen(onResult: _onSpeechResult);
    setState(() {});
  }

  /// Manually stop the active speech recognition session
  /// Note that there are also timeouts that each platform enforces
  /// and the SpeechToText plugin supports setting timeouts on the
  /// listen method.
  void _stopListening() async {
    await _speechToText.stop();
    setState(() {});
  }

  /// This is the callback that the SpeechToText plugin calls when
  /// the platform returns recognized words.
  void _onSpeechResult(SpeechRecognitionResult result) {
    if (result.finalResult) {
      setState(() {
        _lastWords = result.recognizedWords;
        textEditingController.text = _lastWords;
        askDeepSeek();
        print(_lastWords);
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //exploreTTS();
    _initSpeech();
  }

  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        leading: Image.asset("assets/mealplanner.png", height: 40),
        title: Text("AI Meal Planner", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              if (isTTSEnabled) {
                isTTSEnabled = false;
                flutterTts.stop();
              } else {
                isTTSEnabled = true;
              }
              setState(() {
                isTTSEnabled;
              });
            },
            icon: Icon(
              isTTSEnabled
                  ? Icons.record_voice_over_sharp
                  : Icons.voice_over_off,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              messages.isNotEmpty
                  ? Expanded(
                      child: DashChat(
                        currentUser: user,
                        onSend: (ChatMessage m) {},
                        messages: messages,
                        readOnly: true,
                        messageOptions: MessageOptions(
                          currentUserContainerColor: Colors.indigo,
                          messageTextBuilder: (message, previousMessage, nextMessage) {
                            // You can detect if this message is from the bot or user
                            bool isUserMessage = message.user.id == user.id;

                            return Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                              decoration: BoxDecoration(
                                color: isUserMessage ? Colors.indigo : Colors.grey[200],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: MarkdownBody(  // <- render the message.text as Markdown
                                data: message.text ?? "",
                                styleSheet: MarkdownStyleSheet(
                                  p: TextStyle(
                                    fontSize: 16,
                                    color: isUserMessage ? Colors.white : Colors.black,
                                  ),
                                  h1: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: isUserMessage ? Colors.white : Colors.black,
                                  ),
                                  h2: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isUserMessage ? Colors.white : Colors.black,
                                  ),
                                  h3: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isUserMessage ? Colors.white : Colors.black,
                                  ),
                                  listBullet: TextStyle(
                                    fontSize: 16,
                                    color: isUserMessage ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    )
                  : Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/mealplanner.png",
                            width: 250,
                            height: 250,
                          ),
                          Text(
                            'Hello',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'What is the purpose of your visit today?',
                            style: TextStyle(fontSize: 13),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () {
                                  textEditingController.text =
                                      "Vegan Weekly Plan";
                                  askDeepSeek();
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      40,
                                    ),
                                  ),
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8.0,
                                      right: 8.0,
                                      top: 5,
                                      bottom: 5,
                                    ),
                                    child: Text(
                                      "Vegan Weekly Plan",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  textEditingController.text = "Dinner Ideas";
                                  askDeepSeek();
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      40,
                                    ),
                                  ),
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8.0,
                                      right: 8.0,
                                      top: 5,
                                      bottom: 5,
                                    ),
                                    child: Text(
                                      "Dinner Ideas",
                                      style: TextStyle(color: Colors.green),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () {
                                  textEditingController.text =
                                      "High Protein Meals";
                                  askDeepSeek();
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      40,
                                    ),
                                  ),
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8.0,
                                      right: 8.0,
                                      top: 5,
                                      bottom: 5,
                                    ),
                                    child: Text(
                                      "High Protein Meals",
                                      style: TextStyle(
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              Card(
                color: Colors.white,
                margin: const EdgeInsets.all(15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 15.0, right: 15),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: textEditingController,
                          decoration: const InputDecoration(
                            hintText: "Write here...",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          _startListening();
                        },
                        icon: const Icon(Icons.mic, color: Colors.green),
                      ),
                      IconButton(
                        onPressed: () {
                          askDeepSeek();
                        },
                        icon: const Icon(
                          Icons.send_sharp,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          isLoading
              ? Center(child: Lottie.asset("assets/mealplanner.json"))
              : Container(),
        ],
      ),
    );
  }
}
