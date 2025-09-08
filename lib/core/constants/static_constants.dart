final Map<String, String> categoryImageMap = {
  // Smartphone - Modern black smartphone
  "SMARTPHONE": "https://opsg-img-cdn-gl.heytapimg.com/epb/202407/25/XR1jPDUegtdkCOl5.png",
  
  // Memory Card - SD card close-up
  "MEMORY_CARD": "https://images.pexels.com/photos/356056/pexels-photo-356056.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  
  // Tablet - Modern tablet device
  "TABLET": "https://images.pexels.com/photos/1334597/pexels-photo-1334597.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  
  // Charger - USB charging adapter
  "CHARGER": "https://image.made-in-china.com/2f0j00GvfURQYBRLoM/Travel-Charger-Adapter-Mobile-Phone-Charger-with-V8-Android-Micro-USB-Cable.webp",
  
  // USB Cable - Lightning cable
  "USB_CABLE": "https://images.pexels.com/photos/163049/iphone-charger-cable-lightning-163049.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  
  // Additional categories you might need:
  "MOBILE": "https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "PHONE": "https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "ACCESSORY": "https://images.pexels.com/photos/163049/iphone-charger-cable-lightning-163049.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "EARPHONES": "https://images.pexels.com/photos/205926/pexels-photo-205926.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "HEADPHONES": "https://images.pexels.com/photos/205926/pexels-photo-205926.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "POWER_BANK": "https://images.pexels.com/photos/7047682/pexels-photo-7047682.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "SCREEN_PROTECTOR": "https://images.pexels.com/photos/4968386/pexels-photo-4968386.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
  "CASE": "https://images.pexels.com/photos/1092644/pexels-photo-1092644.jpeg?auto=compress&cs=tinysrgb&w=400&h=300&fit=crop",
};


  String getCategoryImage(String category) {
    return categoryImageMap[category.toUpperCase()] ??
        'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=800&q=80'; // default
  }