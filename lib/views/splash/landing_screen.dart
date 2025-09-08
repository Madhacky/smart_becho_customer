import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

class LandingPageScreen extends StatefulWidget {
  const LandingPageScreen({Key? key}) : super(key: key);

  @override
  State<LandingPageScreen> createState() => _LandingPageScreenState();
}

class _LandingPageScreenState extends State<LandingPageScreen> {
  int currentImageIndex = 0;
  Timer? timer;
  
  // You can replace these with your actual image URLs or assets
  final List<String> backgroundImages = [
    'https://t4.ftcdn.net/jpg/05/64/57/55/360_F_564575593_jimI9UNyjKJqzs1vXO7XJ8EiSKjzRX1t.jpg',
    'https://img.freepik.com/free-vector/payment-background-design_1212-511.jpg?semt=ais_hybrid&w=740&q=80',
    'https://img.freepik.com/premium-vector/paying-bills-concept-illustration_114360-22927.jpg',

  ];

  @override
  void initState() {
    super.initState();
    startImageTimer();
  }

  void startImageTimer() {
    timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        currentImageIndex = (currentImageIndex + 1) % backgroundImages.length;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image with fade transition
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Container(
              key: ValueKey(currentImageIndex),
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(backgroundImages[currentImageIndex],scale: 100),
                  fit: BoxFit.fill,
                ),
              ),
            ),

          ),
          
          // Gradient overlay
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.7),
                  const Color(0xFF6366F1).withOpacity(0.9),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand section
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient:  LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                     // color: const Color(0xFFD4AF37),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Text(
                      'Smart Becho',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Main title
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'My',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1,
                          ),
                        ),
                        TextSpan(
                          text: 'Shop',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Description
                  const Text(
                    'All your bills, one smart app.Never miss a payment again.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Get Started button
                  Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient:  LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                      //color: const Color(0xFFD4AF37),
                      borderRadius: BorderRadius.circular(27),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          // Navigate to login screen
                          Get.toNamed('/login'); // Replace with your login route
                        },
                        borderRadius: BorderRadius.circular(27),
                        child: const Center(
                          child: Text(
                            'Get Started',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
          
          // Page indicators
          Positioned(
            bottom: 180,
            left: Get.width*0.38,
            child: Row(
              children: List.generate(
                backgroundImages.length,
                (index) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  width: currentImageIndex == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentImageIndex == index
                        ? const Color.fromARGB(255, 250, 249, 248)
                        : Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}