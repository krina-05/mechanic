import 'package:flutter/material.dart';
import 'customer_dashboard.dart';

class RequestServiceScreen extends StatefulWidget {
  const RequestServiceScreen({super.key});

  @override
  State<RequestServiceScreen> createState() => _RequestServiceScreenState();
}

class _RequestServiceScreenState extends State<RequestServiceScreen> {

  int step = 1;

  void nextStep() {
    setState(() {
      step++;
    });
  }

  void showRatingDialog() {

    int rating = 0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {

        return StatefulBuilder(
          builder: (context, setState) {

            return Dialog(

              backgroundColor: Colors.white,

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    const Icon(Icons.check_circle,color: Colors.green,size: 60),

                    const SizedBox(height: 10),

                    const Text(
                      "Service Completed",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text("Please rate your mechanic"),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {

                        return IconButton(
                          icon: Icon(
                            index < rating ? Icons.star : Icons.star_border,
                            color: Colors.orange,
                          ),
                          onPressed: () {
                            setState(() {
                              rating = index + 1;
                            });
                          },
                        );

                      }),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(

                        onPressed: () {

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CustomerDashboard(),
                            ),
                            (route) => false,
                          );

                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0B6E6E),
                        ),

                        child: const Text(
                          "Submit Rating",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    )

                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text("Request Service"),
        backgroundColor: const Color(0xFF0B6E6E),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            /// STEP 1
            if (step == 1) ...[
              const Text(
                "1 Describe Issue",
                style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "What seems to be the problem?",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: nextStep,
                child: const Text("Continue"),
              ),
            ],

            /// STEP 2
            if (step == 2) ...[
              const Text(
                "2 Mechanic Confirmation",
                style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              const LinearProgressIndicator(),

              const SizedBox(height: 10),

              const Text("Waiting for mechanic to accept..."),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: nextStep,
                child: const Text("Continue"),
              ),
            ],

            /// STEP 3
            if (step == 3) ...[
              const Text(
                "3 Track Service",
                style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey.shade300,
                child: const Icon(Icons.map,size: 50),
              ),

              const SizedBox(height: 10),

              const LinearProgressIndicator(),

              const SizedBox(height: 10),

              const Center(child: Text("Mechanic is 5 mins away")),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: showRatingDialog,
                child: const Text("Continue"),
              ),
            ]

          ],
        ),
      ),
    );
  }
}