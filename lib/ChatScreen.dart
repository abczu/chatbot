import 'package:chatbot/ChatService.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:lottie/lottie.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Map<String, Object>> chatHistory = [
    {
      "content":
          "You are a cautious and friendly health assistant. Ask the user questions to gather details about their symptoms step by step. Never diagnose. Just collect details like: what symptom, duration, severity, other symptoms, and red flag indicators. After 4–5 questions, give a general suggestion and remind the user to consult a doctor. Always include a disclaimer.",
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
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        leading: Image.asset("assets/doctor.png",height: 40,),
        title: Text("AI Doctor", style: TextStyle(color: Colors.white)),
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
                        readOnly: true,messageOptions: MessageOptions(currentUserContainerColor: Colors.deepOrangeAccent),
                      ),
                    )
                  : Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset("assets/doctor.png", width: 250, height: 250),
                          Text('Hello',style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold),),
                          Text('What is the purpose of your visit today?',style: TextStyle(fontSize: 13),),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center
                            ,
                            children: [
                              InkWell(
                                onTap: (){
                                  textEditingController.text = "I got a Headache";
                                  askDeepSeek();
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                                  color: Colors.white,
                                  child: Padding(
                                  padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 5,bottom: 5  ),
                                  child: Text("Headache",style: TextStyle(color: Colors.red),),
                                ),),
                              ),
                              InkWell(
                                onTap: (){
                                  textEditingController.text = "I got a stomach pain";
                                  askDeepSeek();
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 5,bottom: 5  ),
                                    child: Text("Stomach pain",style: TextStyle(color: Colors.green),),
                                  ),),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center
                            ,
                            children: [
                              InkWell(
                                onTap: (){
                                  textEditingController.text = "Need a checkup";
                                  askDeepSeek();
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 5,bottom: 5  ),
                                    child: Text("Need a Checkup",style: TextStyle(color: Colors.deepPurple),),
                                  ),),
                              ),
                            ],
                          )
                        ],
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
                        icon: const Icon(Icons.send_sharp, color: Colors.deepOrangeAccent),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          isLoading?Center(child: Lottie.asset("assets/chatanim.json")):Container()
        ],
      ),
    );
  }
}
