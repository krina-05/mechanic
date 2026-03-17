import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:http/http.dart' as http;
import 'dart:convert';

class CustomerChatScreen extends StatefulWidget {

  final String customerId;
  final String mechanicId;
  final String mechanicName;

  const CustomerChatScreen({
    super.key,
    required this.customerId,
    required this.mechanicId,
    required this.mechanicName,
  });

  @override
  State<CustomerChatScreen> createState() => _CustomerChatScreenState();
}

class _CustomerChatScreenState extends State<CustomerChatScreen> {

  List<Map<String,dynamic>> messages = [];
  final TextEditingController controller = TextEditingController();

  late IO.Socket socket;
  late String roomId;

  String myRole = "Customer";

  @override
  void initState() {
    super.initState();

    List<String> ids = [widget.customerId, widget.mechanicId];
    // Sort as numbers if IDs are numeric
    ids.sort();
    roomId = "${ids[0]}_${ids[1]}";
    
    _fetchChatHistory();

    socket = IO.io(
      "http://192.168.1.6:3000",
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .build(),
    );

    socket.connect();

    socket.onConnect((_) {
      print("Connected: ${socket.id}");
      print("Customer Connected");
      print("Room ID: $roomId");
      socket.emit("join_room", roomId);
    });

    socket.on("receive_message", (data){
      print("Received: $data");

      setState(() {
        messages.add({
          "text": data["message"],
          "isMe": data["name"] == myRole
        });
      });

    });

  }

  Future<void> _fetchChatHistory() async {
    try {
      final response = await http.get(Uri.parse("http://192.168.1.6:3000/api/messages/$roomId"));
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          final List fetchedMessages = data['data'];
          setState(() {
            messages = fetchedMessages.map((msg) => {
              "text": msg['message'],
              "isMe": msg['senderName'] == myRole
            }).toList();
          });
        }
      } else {
        print("Failed to load history: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching chat history: $e");
    }
  }

  void sendMessage(){

    if(controller.text.trim().isEmpty) return;

    String msg = controller.text.trim();

    socket.emit("send_message",{
      "room": roomId,
      "message": msg,
      "name": myRole
    });

    setState(() {
      messages.add({
        "text": msg,
        "isMe": true
      });
    });

    controller.clear();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.mechanicName),
        backgroundColor: const Color(0xFF1E5C63),
      ),

      body: Column(
        children: [

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context,index){

                bool isMe = messages[index]["isMe"];

                return Align(
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical:5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe
                          ? const Color(0xFF1E5C63)
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      messages[index]["text"],
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: "Type message...",
                      border: OutlineInputBorder()
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendMessage,
                )

              ],
            ),
          )

        ],
      ),

    );
  }
}