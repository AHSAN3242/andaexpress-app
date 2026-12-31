import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AppRates {
  // 1. प्लेटफॉर्म फीस स्लैब (प्रति बर्ड्स और प्रति कैरेट्स)
  static double getPlatformUnitFee(int qty) {
  double oldFee = 0.50; // 1000 से ऊपर 50 पैसे
  if (qty <= 5) {
    oldFee = 15.0;
  } else if (qty <= 10) {
    oldFee = 10.0;
  } else if (qty <= 15) {
    oldFee = 7.0;
  } else if (qty <= 20) {
    oldFee = 6.0;
  } else if (qty <= 50) {
    oldFee = 4.0;
  } else if (qty <= 100) {
    oldFee = 3.0;
  } else if (qty <= 200) {
    oldFee = 2.5;
  } else if (qty <= 1000) {
    oldFee = 1.0;
  }
  double quarterFee = oldFee / 4.0;
  return (quarterFee % 1 <= 0.50) ? quarterFee.floorToDouble() : quarterFee.ceilToDouble();
}

static double calculatePlatformFee(int qty) {
  return qty * getPlatformUnitFee(qty);
}

  // 2. कम्यूटर फीस स्लैब (साधारण ऑर्डर 1-20 बर्ड्स/कैरेट्स — एकतरफा भाड़ा)
  static double getCommuterUnitFee(int qty) {
    if (qty <= 7) return 50.0;
    if (qty <= 12) return 45.0;
    return 40.0; // 13 से 20 तक
  }

  static double calculateCommuterOneWay(int qty, {bool isHomeDelivery = false}) {
    double base = qty * getCommuterUnitFee(qty);
    if (isHomeDelivery) base += 30.0;
    return base;
  }

  // 3. मिनी बल्क ऑर्डर (21+ बर्ड्स/कैरेट्स)
  static double singleMiniBulkAutoBase = 500.0;
  static double singleMiniBulkCommuterBase = 230.0; // ₹200 + ₹30 वापसी
  static double singleMiniBulkOneWay = 730.0;
}

class AppState {
  static dynamic orders = [];
  static double sellerWallet = 500.0;
  static double buyerWallet = 0.0;
  static double commuterWallet = 0.0;
  static double escrowHold = 0.0;
static String lang = "hi";
  // Admin / Platform Official Payment Config (Locked to Admin)
  static String adminPhone = "9876543210"; // अपना असली एडमिन मोबाइल नंबर यहाँ सेट करें
  static String adminName = "Anda Express Official";
  static String adminUpi = "andaexpress@upi";
  static String adminBank = "SBI Bank • A/C: XXXX1234 • IFSC: SBIN0001234";

  // Unified User Profile (Buyer + Farmer + Seller + Commuter + Marketplace)
   static List marketplaceItems = [];
  static Map<String, dynamic> userProfile = {
    "userId": "AE-USR-1001",
    "fullName": "",
    "shopOrFarmName": "",
    "email": "",
    "areaType": "गाँव (Village)", // या "शहर (City)"
    "cityOrTaluka": "",
    "pincode": "",
    "nearestBusStop": "",
    "optionalIdType": "ड्राइविंग लाइसेंस / वोटर ID",
    "optionalIdLast4": "",
    "travelMode": "two_wheeler", // two_wheeler, four_wheeler, bus, train
    "dailyRoute": "",
    "canCarryReturnLoad": true,
    "marketplaceHandover": "bus_stop", // bus_stop या doorstep
    "bankHolder": "",
    "bankAccount": "",
    "bankIfsc": "",
    "upiId": "",
    "isVerified": false,
  };
}

String tr(String hi) {
  if (AppState.lang == "hi") return hi;
  const Map<String, Map<String, String>> dict = {
    "अंडा एक्सप्रेस (Anda Express)": {"en": "Anda Express", "mr": "अंडा एक्सप्रेस"},
    "👤 माय प्रोफाइल": {"en": "👤 My Profile", "mr": "👤 माझे प्रोफाइल"},
    "🧾 मेरे ऑर्डर": {"en": "🧾 My Orders", "mr": "🧾 माझे ऑर्डर"},
    "📦 किसान के ऑर्डर": {"en": "📦 Farmer Orders", "mr": "📦 शेतकऱ्याचे ऑर्डर"},
    "🛵 कम्यूटर डिलीवरी": {"en": "🛵 Commuter Delivery", "mr": "🛵 कम्यूटर डिलिव्हरी"},
    "💰 ऐप वॉलेट": {"en": "💰 App Wallet", "mr": "💰 ॲप वॉलेट"},
    "📜 आवर पॉलिसी": {"en": "📜 Our Policy", "mr": "📜 आमची पॉलिसी"},
    "किसान डैशबोर्ड": {"en": "Farmer Dashboard", "mr": "शेतकरी डॅशबोर्ड"},
    "कम्यूटर डिलीवरी": {"en": "Commuter Delivery", "mr": "कम्यूटर डिलिव्हरी"},
    "होम": {"en": "Home", "mr": "होम"},
    "मार्केटप्लेस": {"en": "Marketplace", "mr": "मार्केटप्लेस"},
    "मेरा प्रोफ़ाइल": {"en": "My Profile", "mr": "माझे प्रोफाइल"},
    "मेरे ऑर्डर": {"en": "My Orders", "mr": "माझे ऑर्डर"},
    "ऐप वॉलेट": {"en": "App Wallet", "mr": "ॲप वॉलेट"},
    "सख्त पॉलिसी": {"en": "Strict Policy", "mr": "कडक पॉलिसी"},
    "ग्राहक": {"en": "Buyer", "mr": "ग्राहक"},
    "किसान": {"en": "Farmer", "mr": "शेतकरी"},
    "कम्यूटर": {"en": "Commuter", "mr": "कम्यूटर"},
    "सभी": {"en": "All", "mr": "सर्व"},
    "अंडे": {"en": "Eggs", "mr": "अंडी"},
    "देसी चिकन": {"en": "Desi Chicken", "mr": "गावठी चिकन"},
    "बॉयलर चिकन": {"en": "Broiler Chicken", "mr": "बॉयलर चिकन"},
    "कड़कनाथ": {"en": "Kadaknath", "mr": "कडकनाथ"},
    "खरीदें": {"en": "Buy Now", "mr": "खरेदी करा"},
    "🔥 लेटेस्ट लाइव विज्ञापन (सीधे फार्म से)": {"en": "🔥 Latest Live Ads (Direct from Farm)", "mr": "🔥 नवीनतम थेट जाहिराती (थेट फार्मवरून)"},
    "🔥 लेटेस्ट लाइव विज्ञापन (सीधे मार्केटप्लेस से)": {"en": "🔥 Latest Live Ads (Direct from Marketplace)", "mr": "🔥 नवीनतम थेट जाहिराती (मार्केटप्लेसमधून)"},
    "सभी उपलब्ध उत्पाद (टैप कर सीधे खरीदें)": {"en": "All Available Products (Tap to Buy)", "mr": "सर्व उपलब्ध उत्पादने (खरेदीसाठी टॅप करा)"},
    "लिस्टिंग": {"en": "Add Listing", "mr": "लिस्टिंग जोडा"},
    "न्यू": {"en": "New", "mr": "नवीन"},
    "ओल्ड": {"en": "Old", "mr": "जुने"},
    "प्रोडक्ट": {"en": "Product", "mr": "प्रॉडक्ट"},
    "ब्यूटी प्रोडक्ट": {"en": "Beauty Products", "mr": "ब्युटी प्रॉडक्ट"},
    "क्लोथ्स": {"en": "Clothes", "mr": "कपडे"},
    "फूड व डिशेज़": {"en": "Food & Dishes", "mr": "फूड व डिशेस"},
    "फ्रूट्स": {"en": "Fruits", "mr": "फळे"},
    "इलेक्ट्रॉनिक्स": {"en": "Electronics", "mr": "इलेक्ट्रॉनिक्स"},
    "व्हीकल": {"en": "Vehicles", "mr": "वाहने"},
    "फैशन व एक्सेसरीज़": {"en": "Fashion & Accessories", "mr": "फॅशन व ॲक्सेसरीज"},
    "अदर": {"en": "Other", "mr": "इतर"},
      "मार्केटप्लेस में नया या पुराना सामान खोजें...": {"en": "Search new or old items in marketplace...", "mr": "मार्केटप्लेसमध्ये नवीन किंवा जुने सामान शोधा..."},
    "विज्ञापन लाइव करें": {"en": "Publish Ad Live", "mr": "जाहिरात लाईव्ह करा"},
       "खत्म हुआ": {"en": "Out of Stock", "mr": "संपले आहे"},
    "माल पैक हो गया (ऐप व ऑटो का समय बचाएं)": {"en": "Order Packed (Save App & Auto Time)", "mr": "माल पॅक झाला आहे (ॲप व ऑटोचा वेळ वाचवा)"},
    "डिलीवरी का माध्यम चुनें": {"en": "Select Delivery Mode", "mr": "डिलिव्हरीचे माध्यम निवडा"},
    "रद्द करें": {"en": "Cancel", "mr": "रद्द करा"},
    "कन्फर्म करें": {"en": "Confirm", "mr": "कन्फर्म करा"},
    "देशी": {"en": "Desi", "mr": "गावरान"},
    "डबल": {"en": "Double", "mr": "डबल"},
    "ब्राउन": {"en": "Brown", "mr": "ब्राउन"},
    "सफेद": {"en": "White", "mr": "पांढरे"},
    "बत्तख": {"en": "Duck", "mr": "बदक"},
        "प्रोफ़ाइल सेव करें": {"en": "Save Profile", "mr": "प्रोफाईल सेव्ह करा"},
    "प्रोफ़ाइल एडिट करें (Edit Profile)": {"en": "Edit Profile", "mr": "प्रोफाईल एडिट करा"},
    "आपके अभी कोई ऑर्डर नहीं हैं": {"en": "You have no orders yet", "mr": "तुमची अद्याप कोणतीही ऑर्डर नाही"},
    "किसान / सेलर": {"en": "Farmer / Seller", "mr": "शेतकरी / विक्रेता"},
    "1. व्यक्तिगत व लोकेशन विवरण": {"en": "1. Personal & Location Details", "mr": "1. वैयक्तिक व लोकेशन तपशील"},
    "2. रिफंड व वॉलेट निकासी (UPI / बैंक)": {"en": "2. Refund & Wallet Withdrawal (UPI / Bank)", "mr": "2. परतावा व वॉलेट पैसे काढणे (UPI / बँक)"},
    "2. पेमेंट प्राप्ति, बैंक व सुरक्षित QR स्कैनर": {"en": "2. Payment Receipt, Bank & Secure QR Scanner", "mr": "2. पेमेंट प्राप्ती, बँक व सुरक्षित QR स्कॅनर"},
    "एक्टिव फार्म लिस्टिंग:": {"en": "Active Farm Listings:", "mr": "सक्रिय फार्म लिस्टिंग:"},
    "नया बैच जोड़ें": {"en": "Add New Batch", "mr": "नवीन बॅच जोडा"},
    "कम्यूटर एक्सप्रेस वॉलेट": {"en": "Commuter Express Wallet", "mr": "कम्यूटर एक्सप्रेस वॉलेट"},
    "उपलब्ध डिलीवरी कार्य:": {"en": "Available Delivery Tasks:", "mr": "उपलब्ध डिलिव्हरी कामे:"},
    "15 Min WhatsApp Alert भेजें": {"en": "Send 15 Min WhatsApp Alert", "mr": "15 मिनिटे WhatsApp अलर्ट पाठवा"},
    "डिलीवरी पूर्ण करें": {"en": "Complete Delivery", "mr": "डिलिव्हरी पूर्ण करा"},
    "पिकअप कन्फर्म करें": {"en": "Confirm Pickup", "mr": "पिकअप कन्फर्म करा"},
    "अंडे, देसी चिकन, कड़कनाथ, बर्ड्स खोजें...": {"en": "Search eggs, desi chicken, kadaknath, birds...", "mr": "अंडी, गावरान चिकन, कडकनाथ, पक्षी शोधा..."},
        "शुद्ध देसी अंडे (तारीख मुद्रित)": {"en": "Pure Desi Eggs (Date Stamped)", "mr": "शुद्ध गावरान अंडी (तारीख छापलेली)"},
    "कड़कनाथ ओरिजिनल अंडे (तारीख मुद्रित)": {"en": "Original Kadaknath Eggs (Date Stamped)", "mr": "अस्सल कडकनाथ अंडी (तारीख छापलेली)"},
    "वनराजा / ग्रामप्रिया": {"en": "Vanaraja / Gramapriya", "mr": "वनराजा / ग्रामप्रिया"},
    "ताज़ा हापुस आम (1 किलो बॉक्स)": {"en": "Fresh Alphonso Mangoes (1 Kg Box)", "mr": "ताजा हापूस आंबा (1 किलो बॉक्स)"},
    "चिकन शोरमा रोल (स्पेशल पैक)": {"en": "Chicken Shawarma Roll (Special Pack)", "mr": "चिकन शॉर्मा रोल (स्पेशल पॅक)"},
       "आवर पॉलिसी": {"en": "Our Policy", "mr": "आमचे धोरण"},
    "कैलेंडर खोलें": {"en": "Open Calendar", "mr": "कॅलेंडर उघडा"},
    "दोपहर का ऑर्डर": {"en": "Afternoon Order", "mr": "दुपारची ऑर्डर"},
    "शाम का ऑर्डर": {"en": "Evening Order", "mr": "संध्याकाळची ऑर्डर"},
    "होम डिलीवरी": {"en": "Home Delivery", "mr": "होम डिलिव्हरी"},
    "सेलर होम डिलीवरी": {"en": "Seller Home Delivery", "mr": "विक्रेता होम डिलिव्हरी"},
    "सेल्फ़-पिकअप (₹0)": {"en": "Self-Pickup (₹0)", "mr": "सेल्फ-पिकअप (₹0)"},
    "फार्म से स्वयं पिकअप (Self Pickup)": {"en": "Self Pickup from Farm", "mr": "फार्मवरून स्वतः पिकअप करा"},
    "बस स्टॉप / मुख्य सड़क": {"en": "Bus Stop / Main Road (Commuter UPI)", "mr": "बस स्टॉप / मुख्य रस्ता (कम्यूटर UPI)"},
    "घर / दुकान डिलीवरी": {"en": "Home / Shop Delivery", "mr": "घर / दुकान डिलिव्हरी"},
    "Pay After Delivery via UPI (अनुशंसित)": {"en": "Pay After Delivery via UPI (Recommended)", "mr": "डिलिव्हरीनंतर UPI द्वारे पेमेंट (शिफारस केलेले)"},
    "Cash on Delivery (किसान द्वारा स्वीकृत)": {"en": "Cash on Delivery (Approved by Farmer)", "mr": "कॅश ऑन डिलिव्हरी (शेतकऱ्याने मंजूर केलेले)"},
    "कार्ट में जोड़ें": {"en": "Add to Cart", "mr": "कार्टमध्ये जोडा"},
    "अभी खरीदें": {"en": "Buy Now", "mr": "आत्ताच खरेदी करा"},
    "अग्रिम जमा कर ऑर्डर बुक करें": {"en": "Advance Deposit & Book Order", "mr": "आगाऊ रक्कम भरून ऑर्डर बुक करा"},
    "खेप तुरंत लाइव करें": {"en": "Publish Batch Live", "mr": "बॅच त्वरित लाइव्ह करा"},
    };
  return dict[hi]?[AppState.lang] ?? hi;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    title: "Anda Express",
    debugShowCheckedModeBanner: false,
    home: AndaRoot(),
  ));
}

class AndaRoot extends StatefulWidget {
  const AndaRoot({super.key});
  @override
  State<AndaRoot> createState() => _AndaRootState();
}

class _AndaRootState extends State<AndaRoot> {
  String _role = "";
  final _phone = TextEditingController(), _otp = TextEditingController();
  bool _sent = false;
  bool _agreeAllRules = false;

  final Map<String, List<String>> _t = {
    "hi": ["अंडा एक्सप्रेस", "खेत से ताज़ा अंडे और चिकन", "खरीदार", "किसान", "कम्यूटर", "10 अंकों का फोन नंबर", "ओटीपी प्राप्त करें", "लॉगिन करें"],
    "en": ["Anda Express", "Farm Fresh Eggs & Chicken", "Buyer", "Seller", "Commuter", "10-digit Phone", "Get OTP", "Login"],
    "mr": ["अंडा एक्सप्रेस", "ताजी अंडी आणि चिकन", "ग्राहक", "शेतकरी", "कम्यूटर", "10 अंकी फोन नंबर", "ओटीपी मिळवा", "लॉगिन करा"],
  };

  Widget _buildUnifiedGuidelines() {
        String roleRespTitle = "ग्राहक सुरक्षा व फ्रॉड से बचाव (Pay After Delivery via UPI):";
    List<String> rolePoints = [
      "1. 🔒 100% सटीक नाम नीति: प्रोफ़ाइल में बैंक खाते और पहचान पत्र अनुसार सटीक नाम दर्ज करें।",
      "2. 🚫 कैश ऑन डिलीवरी (COD) केवल अनुमति पर: COD तभी चुनें जब किसान ने स्पष्ट अनुमति दी हो; अन्यथा UPI अनिवार्य है।",
      "3. 🛡️ पिन डालने से पहले नाम मिलान: कम्यूटर के फोन में ऐप द्वारा जनरेटेड किसान का QR कोड ही स्कैन करें। PhonePe/GPay पर किसान का सत्यापित बैंक नाम देखकर ही पिन डालें।",
      "4. 🔢 4-अंकों का डिलीवरी कोड: यह कोड बैंक OTP नहीं है। माल की भौतिक जांच और ऑनलाइन भुगतान पूरा होने के बाद ही कम्यूटर को बताएं।",
      "5. ⏱️ 10 मिनट डिलीवरी नियम व माल जांच: लोकेशन पर 10 मिनट में न आने पर या बिना वैध कारण माल लौटाने पर 2-तरफा भाड़ा ग्राहक भरेगा।",
      "6. ⚖️ कानूनी जिम्मेदारी: किसान व कम्यूटर के साथ किसी भी प्रकार का दुर्व्यवहार या धोखाधड़ी करने पर ग्राहक स्वयं पूर्ण जिम्मेदार होगा।",
      "7. ⚖️ शेयरिंग ऑटो समान बंटवारा नियम: मिनी-बल्क ऑर्डर में वाहन शेयर होने पर कुल साझा भाड़े को सभी ग्राहकों में बराबर (पूर्ण ₹ में राउंड-अप कर) बांटा जाता है, और बचा हुआ रिफंड सभी ग्राहकों के वॉलेट में एक समान वापस जमा होता है।",
      "8. 🏠 होम डिलीवरी तभी चुने जब किसान इसकी अनुमति दे।",
      "9. ✅ ग्राहक द्वारा किसान के स्कैनर पर पेमेंट करने पर किसान का व्हॉट्सऐप कन्फर्मेशन मिलने के बाद ही ऑर्डर कंप्लीट माना जाएगा।।",
      "10.🛴 साधारण और छोटे ऑर्डर पर आप के दिए गए डिलिवरी लोकेशन को कम्यूटर 500 मीटर के अंदर कही भी बदल सकता है।",
   ];

        if (_role == "seller") {
      roleRespTitle = "किसान सुरक्षा व फ्रॉड से बचाव (Zero-Loss Rules):";
      rolePoints = [
        "1. 🔒 100% सटीक नाम नीति: प्रोफ़ाइल नाम और बैंक खाता नाम समान रखें, ताकि ग्राहक को सत्यापित खाता दिखे और भुगतान सुरक्षित रहे।",
        "2. 💳 सीधा बैंक भुगतान (No Cash): ग्राहक द्वारा माल का भुगतान सीधे आपके सत्यापित बैंक UPI/QR पर आएगा। नकद मांगने या लेने की अनुमति नहीं है।",
        "3. 🔐 2-स्टेप सुरक्षा लॉक: अपना QR कोड या बैंक-लिंक्ड मोबाइल नंबर बदलने का अधिकार केवल आपका है, जिसके लिए रजिस्टर्ड नंबर पर 2-Step OTP अनिवार्य है।",
        "4. 📸 सटीक माल, तारीख व GPS फोटो: जिस बर्ड (टैग सहित) का फोटो डाला है वही भेजें। अंडों पर प्राप्ति की तारीख मुद्रित होनी चाहिए तथा बिना एडिटिंग की लाइव GPS फोटो अपलोड करना अनिवार्य है।",
        "5. ⚖️ अनिवार्य मार्जिन व टैग: बटेर में ±60g / अंडे में ±5g तथा मुर्गियों में ±150g / अंडे में ±10g मार्जिन व टैग अनिवार्य है।",
        "6. 🛺 ऑटो किराया व तय भाड़ा: ऑटो किसान द्वारा बुक होता है, अतः तय किराया किसान को ही देना होगा। कम्यूटर केवल अपना तय पारिश्रमिक लेगा।",
        "7. 🚜 सेल्फ डिलीवरी विकल्प: यदि आप खुद माल पहुंचा रहे हैं, तो लिस्टिंग में 'Self Delivery' चुनें ताकि कम्यूटर को व्यर्थ असाइन न हो।",
        "8. 🤝 विश्वसनीय COD: कम्यूटर पूर्णतः परिचित और भरोसेमंद होने पर ही Cash on Delivery (COD) की अनुमति दें।",
        "9. ⚠️ पैसे पाने के लिए पिन न डालें: पैसे खाते में आने के लिए कभी UPI PIN नहीं लगता। 'पैसे पाने हेतु पिन डालें' वाली कॉल 100% फ्रॉड है।",
        "10. 🤝 ग्राहक व कम्यूटर सम्मान: ग्राहक और कम्यूटर आपकी नियमित कमाई का मुख्य स्रोत हैं; इनके साथ किसी भी प्रकार की धोखाधड़ी या फसवणूक न करें और पूरी ईमानदारी बनाए रखें।",
        "11. 🏷️ पक्षी टैग अनिवार्यता: प्रत्येक पक्षी को स्पष्ट टैग लगाना अनिवार्य है ताकि ग्राहक गलत पक्षी भेजे जाने की तकरार न कर सके और रिटर्न की स्थिति में कम्यूटर या ग्राहक कोई दूसरा पक्षी बदलकर धोखा न दे पाएं—इससे आप और ग्राहक दोनों धोखाधड़ी से सुरक्षित रहेंगे।",
        "12.✅ पेमेंट कन्फर्मेशन अनिवार्य है: पेमेंट (COD और UPI पे आफ्टर डिलीवरी) मिल जाने पर तुरंत ऑर्डर कंप्लीट का व्हाट्स अप बटन दबा कर कन्फर्म करदे वरना ऑर्डर कंप्लीट नहीं हो पाएगा और कम्यूटर OTP कोड ऐप में डाल नहीं सकेगा।",
      ];
    } else if (_role == "commuter") {
      roleRespTitle = "कम्यूटर सुरक्षा व फ्रॉड से बचाव (Verified Wage Rules):";
      rolePoints = [
        "1. 🔒 100% सटीक नाम नीति: प्रोफ़ाइल नाम और बैंक खाता नाम एक ही रखें, ताकि मजदूरी व भाड़ा सीधे सही खाते में ट्रांसफर हो सके।",
        "2. 🚫 नकद लेना सख्त वर्जित: ग्राहक से नकद या अपने निजी खाते में माल के पैसे लेना गैर-कानूनी व गंभीर अपराध है।",
        "3. 📱 केवल सिस्टम QR दिखाएं: डिलीवरी पॉइंट पर ग्राहक को केवल ऐप में मौजूद किसान का डायनामिक QR कोड या नंबर ही दिखाएं।",
        "4. 📦 पिकअप के समय जांच: फार्म से माल उठाते वक्त टैग, एक्सपायरी तारीख व वजन जांच लें; गड़बड़ी होने पर पिकअप स्वीकार न करें। रास्ते में टूट-फूट से माल की पूरी सुरक्षा रखें।",
        "5. 🔢 वाहन नंबर दर्ज करना: मिनी-बल्क ऑर्डर में ऑटो/वाहन का नंबर ऐप में दर्ज करना अनिवार्य है ताकि शेयरिंग भाड़े का सही मिलान हो सके।",
        "6. 💵 केवल तय मजदूरी: कम्यूटर को केवल उसका ऐप-निर्धारित पारिश्रमिक मिलेगा। ऑटो का किराया किसान सीधे ऑटो चालक को देगा।",
        "7. 🔑 डिलीवरी कोड एंट्री: ग्राहक से 4 अंकों का डिलीवरी कोड लेने के बाद ही ऐप में ऑर्डर 'Delivered' मार्क करें।",
        "8. 🔐 2-स्टेप प्रोफाइल सुरक्षा: कम्यूटर का बैंक खाता या QR केवल उसके द्वारा 2-Step OTP वेरिफिकेशन के बाद ही बदला जा सकता है।",
        "9. 🤝 सद्भाव व व्यवहार: किसान व ग्राहक के साथ किसी भी प्रकार का दुर्व्यवहार न करें; अन्यथा आप स्वयं जिम्मेदार होंगे।",
        "10.✅ ग्राहक के किसान के स्कैनर से पेमेंट करने पर किसान का व्हॉट्सऐप कन्फर्मेशन मिलने पर ही ऑर्डर कंप्लीट माना जाएगा।।",
        "11.🛴 ग्राहक द्वारा बताए गए डिलीवरी लोकेशन को आप सिर्फ 500 मीटर के अंदर ही बदल सकते हो, जितना हो सके उतना ग्राहक द्वारा दी गई लोकेशन पर डिलीवरी पहचाने की कोशिश करो।",
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔴 यूनिवर्सल आधिकारिक साइबर सुरक्षा एवं नो-कैश चेतावनी
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Row(
                children: [
                  Icon(Icons.gpp_bad, color: Color(0xFFDC2626), size: 20),
                  SizedBox(width: 6),
                  Text("⚠️ ऑनलाइन फ्रॉड व साइबर हैकर से कैसे बचें:", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF991B1B), fontSize: 13)),
                ],
              ),
              SizedBox(height: 6),
              Text(
                "• 🚫 नो-कैश पॉलिसी: कैश ऑन डिलीवरी पूरी तरह बंद है। भुगतान केवल 'Pay After Delivery via UPI' द्वारा ही होगा। नकद लेन-देन करने पर प्लेटफ़ॉर्म की कोई ज़िम्मेदारी नहीं होगी।\n"
                "• 🔒 100% नाम मिलान: प्रोफ़ाइल में वही नाम भरें जो बैंक खाते और पहचान पत्र में है। भिन्नता होने पर पेमेंट रोक दिया जाएगा।\n"
                "• हमारा ऐप, वेबसाइट या कोई भी कर्मचारी कभी भी लॉगिन OTP, बैंक पासवर्ड या UPI PIN नहीं मांगता।\n"
                "• हम कभी भी WhatsApp या SMS पर किसी लिंक पर क्लिक करने को नहीं कहते। किसी अनजान लिंक पर कभी क्लिक न करें।\n"
                "• ग्राहक के पास केवल 4 अंकों का 'डिलीवरी कोड' होता है (यह बैंक OTP नहीं है), जो केवल डिलीवरी पूरी होने पर कम्यूटर को दिया जाता है।",
                style: TextStyle(fontSize: 11, color: Color(0xFF7F1D1D), height: 1.35, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text("📋 $roleRespTitle:", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF166534), fontSize: 13)),
        const SizedBox(height: 4),
        ...rolePoints.map((pt) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(pt, style: const TextStyle(fontSize: 12, color: Color(0xFF14532D))),
        )),
        const Divider(color: Color(0xFFBBF7D0), height: 16),
        const Text("⚖️ लीगल प्रक्रिया, मिनी-बल्क नीति व मध्यस्थता अस्वीकरण:", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF166534), fontSize: 13)),
        const SizedBox(height: 4),
        const Text(
          "1. सख्त फ्रॉड अस्वीकरण: यह प्लेटफ़ॉर्म किसी भी प्रकार की धोखाधड़ी को कतई मान्य नहीं करता। अनाधिकृत गतिविधि में पाए जाने पर उपयोगकर्ता स्वयं जिम्मेदार होगा।\n"
          "2. मध्यस्थता मात्र: 'अंडा एक्सप्रेस' केवल किसान, ग्राहक और कम्यूटर को जोड़ने वाला डिजिटल माध्यम है। किसी भी बाहरी वित्तीय लेन-देन के लिए ऐप जिम्मेदार नहीं होगा।\n"
          "3. शेयर्ड ऑटो किराया: दो ऑर्डर एक ऑटो में क्लब होने पर किराया ₹350+₹350 विभाजित होगा। दोहरा भाड़ा वसूलना सख्त प्रतिबंधित है।",
          style: TextStyle(fontSize: 11, color: Color(0xFF14532D), height: 1.3),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cur = _t[AppState.lang] ?? _t["hi"]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(cur[0]),
        backgroundColor: const Color(0xFF15803D),
        foregroundColor: Colors.white,
                  actions: [
            PopupMenuButton<String>(
              onSelected: (val) => setState(() => AppState.lang = val),
              color: Colors.white,
              padding: EdgeInsets.zero,
              itemBuilder: (_) => const [
                PopupMenuItem(value: "en", child: Text("English (EN)", style: TextStyle(fontSize: 12))),
                PopupMenuItem(value: "hi", child: Text("हिंदी (हिं)", style: TextStyle(fontSize: 12))),
                PopupMenuItem(value: "mr", child: Text("मराठी (मर)", style: TextStyle(fontSize: 12))),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppState.lang == "en" ? "EN" : (AppState.lang == "mr" ? "मर" : "हिं"),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, spreadRadius: 2),
                ],
                border: Border.all(color: const Color(0xFFFEF3C7), width: 3),
              ),
              child: const Center(
                child: Icon(Icons.egg_alt, size: 48, color: Color(0xFFF59E0B)),
              ),
            ),
            const SizedBox(height: 10),
            Text(cur[1], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
            const SizedBox(height: 16),
            Row(
              children: [
                _roleBox("buyer", cur[2], Icons.shopping_bag),
                const SizedBox(width: 8),
                _roleBox("seller", cur[3], Icons.storefront),
                const SizedBox(width: 8),
                _roleBox("commuter", cur[4], Icons.delivery_dining),
              ],
            ),
            const SizedBox(height: 16),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(prefixText: "+91 ", labelText: cur[5], border: const OutlineInputBorder())),
            if (_sent) ...[
              const SizedBox(height: 10),
              TextField(controller: _otp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "OTP (123456)", border: OutlineInputBorder())),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF86EFAC), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildUnifiedGuidelines(),
                  const Divider(color: Color(0xFFBBF7D0), height: 18),
                  InkWell(
                    onTap: () => setState(() => _agreeAllRules = !_agreeAllRules),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agreeAllRules,
                          activeColor: const Color(0xFF15803D),
                          checkColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF9F2089), width: 2),
                          onChanged: (v) => setState(() => _agreeAllRules = v ?? false),
                        ),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              "मैंने नो-कैश पॉलिसी, Pay After Delivery via UPI, सटीक नाम मिलान व साइबर फ्रॉड से बचाव के सभी नियम पढ़ लिए हैं, मुझे यह पूरी तरह मान्य हैं।",
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: (_role.isNotEmpty && _agreeAllRules) ? const Color(0xFF9F2089) : Colors.grey.shade400,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: (_role.isNotEmpty && _agreeAllRules)
                    ? () {
                        if (!_sent) {
                          if (_phone.text.length < 10) return;
                          setState(() { _sent = true; _otp.text = "123456"; });
                        } else {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => DashScreen(role: _role, phone: _phone.text, lang: AppState.lang)));
                        }
                      }
                    : null,
                child: Text(_sent ? cur[7] : cur[6], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            if (!_agreeAllRules)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text("⚠️ आगे बढ़ने के लिए सुरक्षा व नियम बॉक्स पर टिक करके सहमति दें।", style: TextStyle(fontSize: 11, color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _roleBox(String r, String txt, IconData ic) {
    final s = _role == r;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _role = r),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: s ? const Color(0xFFFDF2F8) : Colors.white, border: Border.all(color: s ? const Color(0xFF9F2089) : Colors.grey.shade300, width: s ? 2 : 1), borderRadius: BorderRadius.circular(8)),
          child: Column(children: [Icon(ic, color: s ? const Color(0xFF9F2089) : Colors.grey), const SizedBox(height: 4), Text(txt, style: TextStyle(fontWeight: s ? FontWeight.bold : FontWeight.normal))]),
        ),
      ),
    );
  }
}

class DashScreen extends StatefulWidget {
  final String role, phone, lang;
  const DashScreen({super.key, required this.role, required this.phone, required this.lang});
  @override
  State<DashScreen> createState() => _DashScreenState();
}
List globalSellerListings = [];
List globalAllProducts = [];

class _DashScreenState extends State<DashScreen> {
  final List<Map<String, dynamic>> _cartItems = [];
  String _selectedCategory = "अंडे";
  String _selectedEggSub = "सभी";
  String _selectedDeliveryMode = "bus_stop";
  final _buyerAddressCtl = TextEditingController();

  static Future<void> launchWhatsApp(String phone, String message) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final finalNumber = cleanPhone.length == 10 ? "91$cleanPhone" : cleanPhone;
    final encodedMsg = Uri.encodeComponent(message);
    final url = Uri.parse("https://wa.me/$finalNumber?text=$encodedMsg");
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  static Future<void> makePhoneCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final url = Uri.parse("tel:$cleanPhone");
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    } catch (_) {}
  }

  final List<Map<String, dynamic>> _mainCategories = [
    {"name": "अंडे", "icon": "🥚"},
    {"name": "देसी चिकन", "icon": "🐓"},
    {"name": "बॉयलर चिकन", "icon": "🐔"},
    {"name": "कड़कनाथ", "icon": "black_rooster"},
    {"name": "बतख", "icon": "🦆"},
    {"name": "बटेर", "icon": "🐦"},
    {"name": "ईमू", "icon": "🦤"},
    {"name": "अन्य", "icon": "✨"},
  ];

  final List<String> _eggSubCategories = ["सभी", "देसी अंडे", "कड़कनाथ अंडे", "टेबल एग्स", "बतख के अंडे", "बटेर अंडे", "ईमू अंडे", "अदर"];

  static Widget getItemIcon(String name, {double size = 24}) {
    final n = name.toLowerCase();
    if (n.contains("कड़कनाथ") && (n.contains("लाइव") || n.contains("ब्लैक") || n.contains("चिकन") || n.contains("पक्षी") || n == "black_rooster")) {
      return ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          -1.0, 0, 0, 0, 40,
          0, -1.0, 0, 0, 40,
          0, 0, -1.0, 0, 40,
          0, 0, 0, 1.0, 0,
        ]),
        child: Text("🐓", style: TextStyle(fontSize: size)),
      );
    } else if (n.contains("कड़कनाथ") && n.contains("अंडे")) {
      return Container(
        width: size, height: size * 1.25,
        decoration: BoxDecoration(color: const Color(0xFF262626), borderRadius: BorderRadius.all(Radius.elliptical(size, size * 1.25)), border: Border.all(color: Colors.black54, width: 1.5)),
      );
    } else if (n.contains("बटेर") && (n.contains("अंडे") || n.contains("quail"))) {
      return Container(
        width: size, height: size * 1.25,
        decoration: BoxDecoration(color: const Color(0xFFE5E5E5), borderRadius: BorderRadius.all(Radius.elliptical(size, size * 1.25)), border: Border.all(color: Colors.grey.shade600, width: 1)),
        child: Stack(children: [
          Positioned(top: 4, left: 4, child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle))),
          Positioned(bottom: 5, right: 5, child: Container(width: 5, height: 4, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle))),
          Positioned(top: 10, right: 4, child: Container(width: 3, height: 3, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle))),
        ]),
      );
    } else if (n.contains("ईमू") && n.contains("अंडे")) {
      return Container(
        width: size * 1.1, height: size * 1.35,
        decoration: BoxDecoration(color: const Color(0xFF0D5C58), borderRadius: BorderRadius.all(Radius.elliptical(size, size * 1.35)), border: Border.all(color: const Color(0xFF063533), width: 1.5)),
      );
    } else if (n.contains("टेबल") || (n.contains("व्हाइट") && n.contains("अंडे"))) {
      return Container(
        width: size, height: size * 1.25,
        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.all(Radius.elliptical(size, size * 1.25)), border: Border.all(color: Colors.grey.shade400, width: 1)),
      );
    } else if (n.contains("अंडे")) {
      return Container(
        width: size, height: size * 1.25,
        decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.all(Radius.elliptical(size, size * 1.25)), border: Border.all(color: const Color(0xFFB45309), width: 1)),
      );
    } else if (n.contains("बतख")) {
      return Text("🦆", style: TextStyle(fontSize: size));
    } else if (n.contains("बटेर")) {
      return Text("🐦", style: TextStyle(fontSize: size));
    } else if (n.contains("ईमू")) {
      return Text("🦤", style: TextStyle(fontSize: size));
    } else if (n.contains("बॉयलर")) {
      return Text("🐔", style: TextStyle(fontSize: size));
    } else if (n.contains("अन्य") || n == "✨") {
      return Text("✨", style: TextStyle(fontSize: size));
    }
    return Text("🐓", style: TextStyle(fontSize: size));
  }

  static Widget buildProductThumbnail(String name, {String? imagePath, String? gpsStamp, double? width, double height = 75, bool isDetailView = false, String? tagOrWeightInfo}) {
    Widget imageWidget;
    if (imagePath != null && imagePath.trim().isNotEmpty) {
      if (imagePath.startsWith("http")) {
        imageWidget = Image.network(imagePath, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallbackThumb(name, width ?? 75, height));
      } else {
        final f = File(imagePath);
        if (f.existsSync()) {
          imageWidget = Image.file(f, width: width, height: height, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallbackThumb(name, width ?? 75, height));
        } else {
          imageWidget = _fallbackThumb(name, width ?? 75, height);
        }
      }
    } else {
      imageWidget = _fallbackThumb(name, width ?? 75, height);
    }

    final stamp = (gpsStamp != null && gpsStamp.isNotEmpty) ? gpsStamp : "20.7002° N, 77.0082° E";
    final nowTime = DateFormat('dd-MMM-yyyy • hh:mm a').format(DateTime.now());

    return ClipRRect(
      borderRadius: BorderRadius.circular(isDetailView ? 14 : 10),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          imageWidget,
          Container(
            width: width ?? double.infinity,
            padding: EdgeInsets.symmetric(horizontal: isDetailView ? 10 : 4, vertical: isDetailView ? 6 : 2),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.92), Colors.black.withOpacity(0.6), Colors.transparent],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tagOrWeightInfo != null && tagOrWeightInfo.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(4)),
                    child: Text(tagOrWeightInfo, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                Row(
                  children: [
                    Icon(Icons.location_on, color: const Color(0xFFFACC15), size: isDetailView ? 14 : 10),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        "GPS: $stamp",
                        style: TextStyle(color: const Color(0xFFFACC15), fontSize: isDetailView ? 11 : 8, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (isDetailView) ...[
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("🕒 $nowTime", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(4)),
                        child: const Text("FARM & SCALE VERIFIED", style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _fallbackThumb(String name, double width, double height) {
    return Container(
      width: width, height: height,
      decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFFEF3C7))),
      child: Center(child: getItemIcon(name, size: 36)),
    );
  }
    final List<Map<String, dynamic>> _allProducts = [
    {"cat": "अंडे", "sub": "देसी अंडे", "item": "शुद्ध देसी अंडे (तारीख मुद्रित)", "unitType": "Crate", "piecesPerCrate": 30, "price": 190.0, "weight": "50-55g/अंडा (±15g मार्जिन)", "prodDate": "29-Oct-2026", "bestBefore": "उत्पादन से 30 दिन", "farm": "कृष्णा पोल्ट्री फार्म", "farmAddress": "गेट नं. 4, पारस रोड, अकोला", "dist": "2.1 किमी", "grade": "ताज़ा • तारीख मुहर सहित", "farmerPhone": "9876543210", "gallery": [
      "https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.7011° N, 77.0094° E"},
    {"cat": "अंडे", "sub": "कड़कनाथ अंडे", "item": "कड़कनाथ ओरिजिनल अंडे (तारीख मुद्रित)", "unitType": "Crate", "piecesPerCrate": 20, "price": 240.0, "weight": "45-50g/अंडा (±10g मार्जिन)", "prodDate": "29-Oct-2026", "bestBefore": "उत्पादन से 30 दिन", "farm": "आनंद पोल्ट्री फार्म", "farmAddress": "शिव मंदिर के पीछे, हाईवे नाका", "dist": "3.5 किमी", "grade": "High Protein A+", "farmerPhone": "9876543211", "gallery": [
      "https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6985° N, 77.0120° E"},
    {"cat": "अंडे", "sub": "टेबल एग्स", "item": "व्हाइट टेबल एग्स (ब्रायलर)", "unitType": "Crate", "piecesPerCrate": 30, "price": 155.0, "weight": "55-60g/अंडा (±10g मार्जिन)", "prodDate": "29-Oct-2026", "bestBefore": "उत्पादन से 30 दिन", "farm": "पाटिल पोल्ट्री हब", "dist": "5.0 किमी", "farmAddress": "पाटिल वाड़ी, बायपास रोड", "grade": "Commercial Fresh", "farmerPhone": "9876543212", "gallery": [
      "https://images.unsplash.com/photo-1506976785307-8732e854ad03?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.7050° N, 77.0180° E"},
    {"cat": "अंडे", "sub": "बतख के अंडे", "item": "ऑर्गेनिक बतख अंडे (तारीख मुद्रित)", "unitType": "Crate", "piecesPerCrate": 30, "price": 210.0, "weight": "65-70g/अंडा (±15g मार्जिन)", "prodDate": "29-Oct-2026", "bestBefore": "उत्पादन से 30 दिन", "farm": "रिवरसाइड डक फार्म", "farmAddress": "नहर पुलिया के पास, अकोला", "dist": "7.0 किमी", "grade": "Large Organic Size", "farmerPhone": "9876543213", "gallery": [
      "https://images.unsplash.com/photo-1498654896293-37aacf113fd9?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.7100° N, 77.0250° E"},
    {"cat": "अंडे", "sub": "बटेर अंडे", "item": "बटेर (Quail) औषधीय अंडे", "unitType": "Crate", "piecesPerCrate": 24, "price": 120.0, "weight": "12-15g/अंडा (±5g मार्जिन)", "prodDate": "29-Oct-2026", "bestBefore": "उत्पादन से 30 दिन", "farm": "ग्रीन वैली पोल्ट्री", "farmAddress": "एमआईडीसी गेट क्र. 2", "dist": "4.0 किमी", "grade": "चितकबरे स्पॉट Nutrient Rich", "farmerPhone": "9876543214", "gallery": [
      "https://images.unsplash.com/photo-1598965675045-45c5e72c7d05?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6950° N, 77.0040° E"},
    {"cat": "अंडे", "sub": "ईमू अंडे", "item": "ईमू जंबो औषधीय अंडे", "unitType": "Piece", "piecesPerCrate": 1, "price": 450.0, "weight": "550-600g/अंडा (±50g मार्जिन)", "prodDate": "29-Oct-2026", "bestBefore": "उत्पादन से 45 दिन", "farm": "महावीर ईमू फार्म", "dist": "12.0 किमी", "farmAddress": "महावीर नगर, वाशिम रोड", "grade": "Dark Green Shell", "farmerPhone": "9876543215", "gallery": [
      "https://images.unsplash.com/photo-1563245372-f21724e3856d?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6800° N, 77.0300° E"},
    {"cat": "अंडे", "sub": "अदर", "item": "टर्की / गिनी फाउल अंडे (ताज़ा फार्म)", "unitType": "Crate", "piecesPerCrate": 20, "price": 360.0, "gallery": [
  "https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=800&q=80",
], "gps": "20.7120° N, 77.0190° E"},
      {"cat": "देसी चिकन", "sub": "देसी", "item": "देसी रंगीन चिकन (नर ♂️)", "unitType": "Bird", "piecesPerCrate": 1, "price": 310.0, "weight": "1.8kg (±200g प्राकृतिक मार्जिन)", "tagPrefix": "D", "farm": "बालाजी फार्म", "farmAddress": "बालाजी मंदिर के सामने, ग्रामीण मार्ग", "dist": "6.0 किमी", "grade": "Natural Organic", "farmerPhone": "9876543216", "gallery": [
      "https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1612170153139-6f881ff067e0?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.7020° N, 77.0110° E"},
    {"cat": "बॉयलर चिकन", "sub": "बॉयलर", "item": "कमर्शियल व्हाइट बॉयलर (लाइव)", "unitType": "Bird", "piecesPerCrate": 1, "price": 135.0, "weight": "2.2kg (±200g प्राकृतिक मार्जिन)", "tagPrefix": "B", "farm": "स्टार पोल्ट्री", "farmAddress": "शेड नंबर 3, बस स्टैंड बैकसाइड", "dist": "3.0 किमी", "grade": "Standard Fresh Live", "farmerPhone": "9876543217", "gallery": [
      "https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6990° N, 77.0090° E"},
    {"cat": "कड़कनाथ", "sub": "कड़कनाथ", "item": "कड़कनाथ ब्लैक लाइव (नर ♂️)", "unitType": "Bird", "piecesPerCrate": 1, "price": 700.0, "weight": "1.5kg (±200g प्राकृतिक मार्जिन)", "tagPrefix": "K", "farm": "आनंद पोल्ट्री फार्म", "farmAddress": "शिव मंदिर के पीछे, हाईवे नाका", "dist": "3.5 किमी", "grade": "Pure Black Aseel", "farmerPhone": "9876543211", "gallery": [
      "https://images.unsplash.com/photo-1589923188900-85dae523342b?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1589923188900-85dae523342b?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6985° N, 77.0120° E"},
    {"cat": "बतख", "sub": "बतख", "item": "देसी / फार्म बतख (नर ♂️ Drake)", "unitType": "Bird", "piecesPerCrate": 1, "price": 350.0, "weight": "2.0kg (±200g प्राकृतिक मार्जिन)", "tagPrefix": "DK", "farm": "रिवरसाイド डक फार्म", "farmAddress": "नहर पुलिया के पास, अकोला", "dist": "7.0 किमी", "grade": "Healthy Live Duck", "farmerPhone": "9876543213", "gallery": [
      "https://images.unsplash.com/photo-1555861496-0666c8981751?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1555861496-0666c8981751?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.7100° N, 77.0250° E"},
    {"cat": "बटेर", "sub": "बटेर", "item": "जापानी बटेर लाइव (नर ♂️)", "unitType": "Bird", "piecesPerCrate": 1, "price": 70.0, "weight": "250g (±30g प्राकृतिक मार्जिन)", "tagPrefix": "Q", "farm": "ग्रीन वैली पोल्ट्री", "dist": "4.0 किमी", "farmAddress": "एमआईडीसी गेट क्र. 2", "grade": "Healthy Weight", "farmerPhone": "9876543214", "gallery": [
      "https://images.unsplash.com/photo-1598965675045-45c5e72c7d05?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1598965675045-45c5e72c7d05?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6950° N, 77.0040° E"},
    {"cat": "ईमू", "sub": "ईमू", "item": "ईमू लाइव वयस्क पक्षी", "unitType": "Bird", "piecesPerCrate": 1, "price": 3800.0, "weight": "35kg (±300g मार्जिन)", "tagPrefix": "EM", "farm": "महावीर ईमू फार्म", "dist": "12.0 किमी", "farmAddress": "महावीर नगर, वाशिम रोड", "grade": "Pure Breed 35kg+", "farmerPhone": "9876543215", "gallery": [
      "https://images.unsplash.com/photo-1563245372-f21724e3856d?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1563245372-f21724e3856d?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.6800° N, 77.0300° E"},
    {"cat": "अन्य", "sub": "अन्य", "item": "वनराजा / ग्रामप्रिया", "unitType": "Bird", "piecesPerCrate": 1, "price": 320.0, "weight": "1.9kg (±200g मार्जिन)", "tagPrefix": "V", "farm": "किसान स्पेशल फार्म", "dist": "5.0 किमी", "farmAddress": "ग्रामीण शेड नंबर 2", "grade": "देसी फ्री-रेंज", "farmerPhone": "9876543216", "gallery": [
      "https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=800&q=80"
    ], "gps": "20.7020° N, 77.0110° E"},
  ];

  late List<Map<String, dynamic>> _sellerListings;

    @override
  void initState() {
    super.initState();
    if (globalAllProducts.isEmpty) {
      globalAllProducts.addAll(_allProducts);
    }

    if (globalSellerListings.isEmpty) {
      _sellerListings = [
        {"item": "देसी पोल्ट्री अंडे (तारीख मुद्रित)", "type": "अंडे", "qty": "20 Crates", "price": 190.0, "pieces": 30, "weight": "50-55g/अंडा", "tagPrefix": "D", "farm": "आनंद पोल्ट्री फार्म (3.5 किमी)", "farmerPhone": "9876543210", "grade": "तारीख मुद्रित • 30 Days Fresh", "image": "https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=800&q=80", "gallery": ["https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=800&q=80"], "gps": "20.7011° N, 77.0084° E", "allowCod": false},
        {"item": "कड़कनाथ ओरिजिनल अंडे (तारीख मुद्रित)", "type": "अंडे", "qty": "10 Crates", "price": 240.0, "pieces": 20, "weight": "45g/अंडा", "tagPrefix": "K", "farm": "आनंद पोल्ट्री फार्म (3.5 किमी)", "farmerPhone": "9876543210", "grade": "तारीख मुद्रित • 30 Days Fresh", "image": "https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=800&q=80", "gallery": ["https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=800&q=80"], "gps": "20.6985° N, 77.0120° E", "allowCod": true},
        {"item": "कड़कनाथ ब्लैक लाइव (नर ♂)", "type": "पक्षी/मुर्गा", "qty": "15 Birds", "price": 700.0, "pieces": 1, "weight": "1.4kg", "tagPrefix": "KB", "farm": "आनंद पोल्ट्री फार्म (3.5 किमी)", "farmerPhone": "9876543210", "grade": "वजन समूह • टैग युक्त", "image": "https://images.unsplash.com/photo-1589923188900-85dae523342b?auto=format&fit=crop&w=800&q=80", "gallery": ["https://images.unsplash.com/photo-1589923188900-85dae523342b?auto=format&fit=crop&w=800&q=80"], "gps": "20.6985° N, 77.0120° E", "allowCod": true},
      ];
      globalSellerListings.addAll(_sellerListings);
    } else {
_sellerListings = [...globalSellerListings];
      
    }
  }
  
    void _showProductDetails(Map<String, dynamic> product) {
    final isEgg = product["unitType"] == "Crate" || (product["item"] as String).contains("अंडे");
    final pcs = (product["piecesPerCrate"] as int?) ?? 30;
    final price = (product["price"] as double?) ?? 0.0;
    final perPiece = isEgg && pcs > 0 ? (price / pcs).toStringAsFixed(2) : null;
    final weight = product["weight"] ?? (isEgg ? "50-55g/अंडा (±15g मार्जिन)" : "1.8kg (±200g मार्जिन)");
    final prodDate = product["prodDate"] ?? DateFormat('dd-MMM-yyyy').format(DateTime.now());
    final bestBefore = product["bestBefore"] ?? "उत्पादन से 30 दिन";
    final List<String> gallery = (product["gallery"] as List<String>?) ?? [product["image"] ?? ""];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.only(top: 12, left: 16, right: 16, bottom: 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 250,
                child: PageView.builder(
                  itemCount: max(1, gallery.length),
                  itemBuilder: (pCtx, pageIdx) {
                    final img = gallery.isNotEmpty ? gallery[pageIdx] : "";
                    String tagOverlay;
                    if (isEgg) {
                      tagOverlay = pageIdx == 0 ? "📦 कंबाइन लॉट (क्रेट्स) • मुद्रित तिथि: $prodDate" : "तारीख व वजन मुहर • अंडा #${pageIdx}";
                    } else {
                      tagOverlay = pageIdx == 0
                          ? "📸 पूरे लॉट का संयुक्त (कंबाइन) फोटो"
                          : "पक्षी #${pageIdx} • टैग #${product['tagPrefix'] ?? 'B'}-${100 + pageIdx} • कांटे पर वजन: $weight";
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: buildProductThumbnail(
                        product["item"] as String,
                        imagePath: img,
                        gpsStamp: product["gps"] as String?,
                        width: double.infinity,
                        height: 250,
                        isDetailView: true,
                        tagOrWeightInfo: tagOverlay,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              if (gallery.length > 1)
                const Center(
                  child: Text("👈 कंबाइन व अलग-अलग पक्षियों के कांटे पर वजन देखने के लिए स्वाइप करें 👉", style: TextStyle(fontSize: 11, color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(height: 12),
              Text(product["item"] as String, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              if (isEgg) ...[
                Text("दर: ₹${price.toStringAsFixed(0)} / Crate", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)),
                  child: Text("📦 1 क्रेट = $pcs अंडे (मात्र ₹$perPiece प्रति अंडा)", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                ),
              ] else ...[
                Text("दर: ₹${price.toStringAsFixed(0)} / Bird", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFBBF7D0))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("⚖️ वजन व ताज़गी गारंटी (पारदर्शिता विवरण):", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF15803D), fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.scale, size: 16, color: Color(0xFF15803D)),
                        const SizedBox(width: 6),
                        Expanded(child: Text("औसत वजन: $weight", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                      ],
                    ),
                    if (isEgg) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Color(0xFF15803D)),
                          const SizedBox(width: 6),
                          Text("उत्पादन तिथि: $prodDate", style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.timer, size: 16, color: Color(0xFFB45309)),
                          const SizedBox(width: 6),
                          Text("Best Before: $bestBefore", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified, color: Color(0xFF15803D), size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text("सत्यापित GPS: ${product['gps'] ?? '20.7002° N, 77.0082° E'}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF15803D), fontSize: 13))),
                      ],
                    ),
                    const Divider(height: 16),
                    Text("📍 फार्म नाम: ${product['farm']} (${product['dist']})", style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 3),
                    Text("🏠 पिकअप पता: ${product['farmAddress']}", style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                    const SizedBox(height: 3),
                    Text("✨ ताज़गी व ग्रेड: ${product['grade']}", style: const TextStyle(fontSize: 12, color: Color(0xFF9F2089), fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () {
                  Navigator.pop(ctx);
                  _addToCartWithQty(product);
                },
                child: const Text("मात्रा चुनें और खरीदें", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
    }
      void _addToCartWithQty(Map<String, dynamic> product) {
    int qty = 1;
    final isEgg = product["unitType"] == "Crate" || (product["item"] as String).contains("अंडे");
    final int maxAvailable = (product['availableQty'] ?? product['qty'] ?? (isEgg ? 50 : 100));
    final pcs = (product["piecesPerCrate"] as int?) ?? 30;
    final unit = isEgg ? "क्रेट / ट्रे" : "पंछी / नग";
    final price = (product["price"] as double?) ?? 0.0;
    final perPiece = isEgg && pcs > 0 ? (price / pcs).toStringAsFixed(2) : null;
    final prefix = (product["tagPrefix"] ?? "D").toString();
    final fPhone = (product["farmerPhone"] ?? "9876543210").toString();

    showDialog(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (context, setDState) {
                    List<String> birdTags = [];
          int tagOffset = (product['soldTagOffset'] ?? 0) as int;
          if (!isEgg) {
            List<String> allGeneratedPool = [];
            int totalNeeded = tagOffset + qty;
            List<String> parts = prefix.replaceAll('#', '').split(',');

            for (int pIdx = 0; pIdx < parts.length; pIdx++) {
              String part = parts[pIdx].trim();
              if (part.isEmpty) continue;

              // 1. नया स्लैश फॉर्मेट: जैसे TR-101/10 या TR-151/50 (शुरुआती नंबर + कुल बचे टैग)
              final countMatch = RegExp(r'^(.*?)(\d+)\s*/\s*(\d+)$').firstMatch(part);
              // 2. रेंज फॉर्मेट: जैसे TR-191..200 या TR-191-200
              final rangeMatch = RegExp(r'^(.*?)(\d+)\s*(?:\.\.|-|to|से)\s*(\d+)$').firstMatch(part);

              if (countMatch != null) {
                String textPart = countMatch.group(1)!;
                int startNum = int.parse(countMatch.group(2)!);
                int countLimit = int.parse(countMatch.group(3)!);
                for (int c = 0; c < countLimit && allGeneratedPool.length < totalNeeded; c++) {
                  allGeneratedPool.add("#$textPart${startNum + c}");
                }
              } else if (rangeMatch != null) {
                String textPart = rangeMatch.group(1)!;
                int startNum = int.parse(rangeMatch.group(2)!);
                int endNum = int.parse(rangeMatch.group(3)!);
                for (int n = startNum; n <= endNum && allGeneratedPool.length < totalNeeded; n++) {
                  allGeneratedPool.add("#$textPart$n");
                }
              } else {
                // 3. सिंगल या आखिरी बंडल: जैसे AJ-101
                final singleMatch = RegExp(r'^(.*?)(\d+)$').firstMatch(part);
                int k = 0;
                while (allGeneratedPool.length < totalNeeded) {
                  if (singleMatch != null) {
                    String textPart = singleMatch.group(1)!;
                    int startNum = int.parse(singleMatch.group(2)!);
                    allGeneratedPool.add("#$textPart${startNum + k}");
                  } else {
                    String base = part.endsWith('-') ? part.substring(0, part.length - 1) : part;
                    allGeneratedPool.add("#$base-${101 + k}");
                  }
                  k++;
                  if (pIdx < parts.length - 1) break;
                }
              }
            }

            for (int i = tagOffset; i < totalNeeded && i < allGeneratedPool.length; i++) {
              birdTags.add(allGeneratedPool[i]);
            }
          }

          return AlertDialog(
  scrollable: true,
            title: Text(product["item"] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
  child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("फार्म: ${product['farm']}", style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                const SizedBox(height: 8),
                Text("दर / Rates: ₹${price.toStringAsFixed(0)} / $unit", style: const TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.bold)),
                if (isEgg) ...[
                  const SizedBox(height: 4),
                  Text("1 क्रेट = $pcs अंडे (₹$perPiece/अंडा)", style: const TextStyle(color: Color(0xFFB45309), fontSize: 12, fontWeight: FontWeight.bold)),
                ],
                const SizedBox(height: 16),
                Text("ज़रूरी मात्रा / ($unit):", style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 30, color: Colors.red),
                      onPressed: () {
                        if (qty > 1) setDState(() => qty--);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(8)),
                      child: Text("$qty $unit", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 30, color: Color(0xFF15803D)),
                      onPressed: () => setDState(() { if (qty < maxAvailable) qty++; }),
                    ),
                  ],
                ),
                if (!isEgg) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("आवंटित अलग-अलग टैग ($qty पक्षी):", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                        const SizedBox(height: 4),
                        Text(birdTags.join(", "), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                                                            Builder(
                        builder: (_) {
                          final double goodsAmt = price * qty;
                          final double pFee = AppRates.calculatePlatformFee(qty);

                          // दूरी और मात्रा के अनुसार अनुमानित भाड़े की गणना
                          final String dStr = (product["dist"] ?? "5").toString().replaceAll(RegExp(r'[^0-9.]'), '');
                          final double distKm = double.tryParse(dStr) ?? 5.0;
                          final bool isMini = qty >= 21;

                          double oneWayFare = 0.0;
                          if (isMini) {
                            oneWayFare = AppRates.singleMiniBulkOneWay;
                            if (distKm > 30.0) {
                              oneWayFare += (((distKm - 30.0) / 10.0).ceil()) * 250.0;
                            }
                          } else {
                            oneWayFare = AppRates.calculateCommuterOneWay(qty);
                            if (distKm > 30.0) {
                              oneWayFare += (((distKm - 30.0) / 10.0).ceil()) * (qty * 10.0);
                            }
                          }

                          final double twoWayFare = oneWayFare * 2;
                          final double grandTotal = goodsAmt + pFee + twoWayFare;

                          return Container(
  padding: const EdgeInsets.all(10),
  decoration: BoxDecoration(
    color: const Color(0xFFF0FDF4),
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.4)),
  ),
  child: Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text("1. किसान माल कीमत (Item Price):", style: TextStyle(fontSize: 12.5)),
          ),
          Text("₹${goodsAmt.toStringAsFixed(0)}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 5),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "2. प्लेटफ़ॉर्म फ़ीस / Platform Fee (₹${AppRates.getPlatformUnitFee(qty)}/unit):",
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF15803D)),
            ),
          ),
          Text("+₹${pFee.toStringAsFixed(0)}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
        ],
      ),
      const SizedBox(height: 5),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text(
              "3. डिलीवरी भाड़ा / Delivery Fare (2X):",
              style: TextStyle(fontSize: 12.5, color: Colors.deepOrange),
            ),
          ),
          Text("+₹${twoWayFare.toStringAsFixed(0)}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        ],
      ),
      const SizedBox(height: 3),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          "(सफल डिलीवरी पर ₹${oneWayFare.toStringAsFixed(0)} वॉलेट में वापस / Wallet Refund)",
          style: const TextStyle(fontSize: 10.5, color: Colors.black54),
        ),
      ),
      const Divider(height: 14),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("कुल अमाउंट (Total):", style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
          Text("₹${grandTotal.toStringAsFixed(grandTotal % 1 == 0 ? 0 : 1)}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
        ],
      ),
    ],
  ),
);
                        },
                      ),
              ],
            ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dCtx), child: Text(tr("रद्द करें"))),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _cartItems.add({
                      "item": product["item"],
                      "farm": product["farm"],
                      "farmAddress": product["farmAddress"],
                      "farmerPhone": fPhone,
                      "dist": product["dist"],
                      "unitPrice": price,
                      "unitType": product["unitType"],
                      "piecesPerCrate": pcs,
                      "qty": qty,
                      "weight": product["weight"],
                      "allocatedTags": birdTags.join(", "),
                      "allowCod": product["allowCod"] == true,
                      "total": price * qty,
                    });
                    int updatedStock = maxAvailable - qty;
if (updatedStock < 0) updatedStock = 0;
product['availableQty'] = updatedStock;
product['qty'] = updatedStock;
  if (!isEgg) product['soldTagOffset'] = tagOffset + qty;
                    
                  });
                  Navigator.pop(dCtx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$qty $unit कार्ट में जोड़ा गया!"), duration: const Duration(seconds: 1)));
                },
                child: Text(tr("कार्ट में जोड़ें")),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white),
                onPressed: () {
                  setState(() {
                    _cartItems.clear();
                    _cartItems.add({
                      "item": product["item"],
                      "farm": product["farm"],
                      "farmAddress": product["farmAddress"],
                      "farmerPhone": fPhone,
                      "dist": product["dist"],
                      "unitPrice": price,
                      "unitType": product["unitType"],
                      "piecesPerCrate": pcs,
                      "qty": qty,
                      "weight": product["weight"],
                      "allocatedTags": birdTags.join(", "),
                      "allowCod": product["allowCod"] == true,
                      "total": price * qty,
                    });
                                          int updatedStock = maxAvailable - qty;
                      if (updatedStock < 0) updatedStock = 0;
                      product['availableQty'] = updatedStock;
                      product['qty'] = updatedStock;
                    if (!isEgg) product['soldTagOffset'] = tagOffset + qty;
                    
                  });
                  Navigator.pop(dCtx);
                  _showCheckout();
                },
                child: Text(tr("अभी खरीदें")),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCheckout() {
    if (_cartItems.isEmpty) return;

    double goodsTotal = 0;
    int totalUnits = 0;
    bool hasEggs = false;
    bool hasQuail = false;
    double maxDistanceKm = 0.0;
  bool isCodAllowed = true;
  String selectedPayOption = "upi"; // डिफ़ॉल्ट हमेशा Pay After Delivery via UPI
    final DateTime nowLocal = DateTime.now();
final DateTime todayOnly = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
    final List<DateTime> availDates = List.generate(30, (idx) => todayOnly.add(Duration(days: idx)));
int? selectedDateIdx;
    
    for (var itm in _cartItems) {
      goodsTotal += (itm["total"] as double);
      int q = (itm["qty"] as int);
      totalUnits += q;
      String itemName = itm["item"].toString().toLowerCase();
      if (itemName.contains("अंडे") || itm["unitType"] == "Crate") {
        hasEggs = true;
      }
      if (itemName.contains("बटेर") || itemName.contains("quail")) {
        hasQuail = true;
      }
      String dStr = itm["dist"].toString().replaceAll(RegExp(r'[^0-9.]'), '');
      double d = double.tryParse(dStr) ?? 5.0;
      if (d > maxDistanceKm) maxDistanceKm = d;
    }

    bool isMiniBulk = (totalUnits >= 21 && totalUnits <= 100);
final bool farmerAllowsHome = _cartItems.every((e) => e["allowHomeDelivery"] == true);
final bool isHomeDeliveryEligible = isMiniBulk || (totalUnits >= 6 && totalUnits <= 20 && farmerAllowsHome);
if (!isHomeDeliveryEligible && _selectedDeliveryMode == "home") {
  _selectedDeliveryMode = "bus_stop";
}
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setMState) {
          // 1. प्लेटफ़ॉर्म सेवा शुल्क गणना
                    double platformFee = AppRates.calculatePlatformFee(totalUnits);

          // 2. कम्यूटर व ऑटो भाड़ा गणना (1-20 साधारण बनाम 21+ मिनी-बल्क)
          double baseOneWayFare = 0.0;
          double extraDistanceFare = 0.0;

          if (_selectedDeliveryMode != "self") {
            if (isMiniBulk) {
              baseOneWayFare = AppRates.singleMiniBulkOneWay; // ₹500 ऑटो + ₹230 कम्यूटर = ₹730
              if (maxDistanceKm > 30.0) {
                int chunks = ((maxDistanceKm - 30.0) / 10.0).ceil();
                extraDistanceFare = chunks * 250.0; // ₹200 ऑटो + ₹50 कम्यूटर प्रति 10km
              }
            } else {
              baseOneWayFare = AppRates.calculateCommuterOneWay(
                totalUnits,
                isHomeDelivery: _selectedDeliveryMode == "home",
              );
              if (maxDistanceKm > 30.0) {
                int chunks = ((maxDistanceKm - 30.0) / 10.0).ceil();
                extraDistanceFare = chunks * (totalUnits * 10.0);
              }
            }
          }

          double finalOneWayFare = baseOneWayFare + extraDistanceFare;
          double twoWayFare = _selectedDeliveryMode == "self" ? 0.0 : (finalOneWayFare * 2);
          double advancePayNow = _selectedDeliveryMode == "self" ? platformFee : (twoWayFare + platformFee);
          double totalOrderBill = goodsTotal + twoWayFare + platformFee;
          double codPayToFarmer = goodsTotal;
          
          return Padding(
            padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                                Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("भुगतान / check-out (UPI Pay After Delivery)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              if (isMiniBulk)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFFFEFC7), borderRadius: BorderRadius.circular(6)),
                  child: const Text("📦 मिनी-बल्क (ऑटो ₹500 + कम्यूटर ₹230)", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              const Divider(),
              Text("कुल सामग्री/Qty: ${_cartItems.length} प्रकार (कुल $totalUnits नग/क्रेट)", style: const TextStyle(fontWeight: FontWeight.bold)),
            ..._cartItems.asMap().entries.map((entry) {
  final idx = entry.key;
  final ci = entry.value;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            "• ${ci['item']}: ${ci['qty']} ${ci['unitType']} = ₹${ci['total']}",
            style: const TextStyle(fontSize: 12),
          ),
        ),
        InkWell(
          onTap: () {
            setState(() {
              _cartItems.removeAt(idx);
            });
            if (_cartItems.isEmpty) {
              Navigator.pop(ctx);
            } else {
              setMState(() {});
            }
          },
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.delete_outline, color: Colors.red, size: 18),
          ),
        ),
      ],
    ),
  );
}),
              const SizedBox(height: 6),
              Text("📍 स्रोत फार्म / Farm's Name: ${_cartItems.first['farm']} (${maxDistanceKm.toStringAsFixed(1)} किमी)", style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text("📅 पसंदीदा डिलीवरी तारीख चुनें/Choose delivery date (30 दिन / Days):",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          backgroundColor: const Color(0xFFDCFCE7),
                        ),
                        icon: const Icon(Icons.calendar_month, size: 16, color: Color(0xFF15803D)),
                        label: Text(tr("Calendar"),
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDateIdx != null ? availDates[selectedDateIdx!] : todayOnly,
                            firstDate: todayOnly,
                            lastDate: todayOnly.add(const Duration(days: 29)),
                          );
                          if (picked != null) {
                            final diff = DateTime(picked.year, picked.month, picked.day).difference(todayOnly).inDays;
                            if (diff >= 0 && diff < availDates.length) {
                              setMState(() => selectedDateIdx = diff);
                            }
                          }
                        },
                      ),
                    ],
                  ),
                  
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(availDates.length, (idx) {
                              final d = availDates[idx];
                              final bool isSel = selectedDateIdx == idx;
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                            label: Text("${d.day}/${d.month} (${idx == 0 ? 'आज' : (idx == 1 ? 'कल' : '$idx दिन बाद')})", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSel ? Colors.white : Colors.black87)),
                                  selected: isSel,
                                  selectedColor: const Color(0xFF15803D),
                                  onSelected: (_) => setMState(() => selectedDateIdx = idx),
                                ),
                              );
                            }),
                          ),
                        ),
                        if (!isMiniBulk) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFCD34D)),
                            ),
                            child: const Text(
                              "🚌 Rules / मुख्य पॉइंट पिकअप नियम: छोटे ऑर्डर गांव से आने वाली बस/टैक्सी/कम्यूटर द्वारा तय तारीख पर भेजे जाते हैं। आपको बस स्टैंड या वाहन की बताई गई लोकेशन से माल पिकअप करना होगा, अन्यथा ऑर्डर कैंसिल हो सकता है।",
                              style: TextStyle(fontSize: 10.5, color: Color(0xFF92400E), fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                  const SizedBox(height: 10),
              const Text("डिलीवरी मोड चुनें / delivery Mode:", style: TextStyle(fontWeight: FontWeight.bold)),
              RadioListTile<String>(
                dense: true,
                title: Text(tr("फार्म से स्वयं पिकअप (Self Pickup from Farm)")),
                subtitle: Text("platforms fee: ₹${platformFee.toStringAsFixed(1)} (₹0 del charge)"),
                value: "self",
                groupValue: _selectedDeliveryMode,
                onChanged: (v) => setMState(() => _selectedDeliveryMode = v!),
              ),
                  RadioListTile<String>(
      dense: true,
      title: Text(isMiniBulk ? tr("मिनी-बल्क बस स्टॉप (सीधे किसान UPI Pay After Delivery)") : tr("बस स्टॉप / Bus Stop")),
      subtitle: Text(isMiniBulk ? "1-तरफ़ा ₹500 + कम्यूटर ₹230 = ₹730 (3-तरफ़ा) • फ़ीस: ₹${platformFee.toStringAsFixed(0)}" : "1-तरफ़ा ₹50 • फ़ीस: ₹${platformFee.toStringAsFixed(0)}"),
      value: "bus_stop",
                groupValue: _selectedDeliveryMode,
                onChanged: (v) => setMState(() => _selectedDeliveryMode = v!),
              ),
                                      if (isHomeDeliveryEligible)
                                  RadioListTile<String>(
          dense: true,
          title: Text(isMiniBulk ? tr("मिनी-बल्क घर तक (सीधे UPI Pay After Delivery)") : tr("घर / Home")),
          subtitle: Text(isMiniBulk ? "1-तरफ़ा ₹500 + कम्यूटर ₹230 = ₹730 (3-तरफ़ा) • फ़ीस: ₹${platformFee.toStringAsFixed(0)}" : "1-तरफ़ा ₹50 • फ़ीस: ₹${platformFee.toStringAsFixed(0)}"),
          value: "home",
                            groupValue: _selectedDeliveryMode,
                            onChanged: (v) => setMState(() => _selectedDeliveryMode = v!),
                          )
                        else
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              totalUnits <= 5
                                  ? "🔒 1 से 5 यूनिट पर होम डिलीवरी उपलब्ध नहीं है/No HOD— कृपया ऊपर 'बस स्टॉप / मुख्य पॉइंट' चुनें।"
                                  : "🔒 इस बैच पर किसान द्वारा 6–20 यूनिट की होम डिलीवरी बंद है/No HOD— कृपया 'बस स्टॉप / मुख्य पॉइंट' चुनें।",
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                            ),
                          ),
                  
              if (_selectedDeliveryMode != "self") ...[
                const SizedBox(height: 6),
                TextField(
                  controller: _buyerAddressCtl,
                  decoration: InputDecoration(
                    labelText: _selectedDeliveryMode == "bus_stop" ? "नज़दीकी बस स्टॉप/Nearest Bus stop" : "घर/Home add(अनिवार्य *)",
                    border: const OutlineInputBorder(),
                    isDense: true,
                    prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              // 💳 भुगतान का तरीका (Payment Mode)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF9F2089).withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "भुगतान का तरीका (Payment Mode):",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF9F2089)),
                    ),
                    const SizedBox(height: 6),
                    RadioListTile<String>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFF9F2089),
                      title: Text(tr("Pay After Delivery via UPI (अनुशंसित)"),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        "माल मिलने पर किसान के QR पर सुरक्षित बैंक भुगतान",
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      value: "upi",
                      groupValue: selectedPayOption,
                      onChanged: (v) {
                        setMState(() {
                          selectedPayOption = v ?? "upi";
                        });
                      },
                    ),
                    if (isCodAllowed) ...[
                      const Divider(height: 1),
                      RadioListTile<String>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: const Color(0xFF9F2089),
                        title: Text(tr("Cash on Delivery (किसान द्वारा स्वीकृत)"),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text(
                          "कम्यूटर को नकद दें (किसान व कम्यूटर का आपसी मामला)",
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        value: "cod",
                        groupValue: selectedPayOption,
                        onChanged: (v) {
                          setMState(() {
                            selectedPayOption = v ?? "cod";
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
                  
                  
                  const Divider(),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
                    child: Column(
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
  const Expanded(child: Text("1. माल की कीमत (Item Price):", style: TextStyle(fontSize: 12.5))),
  Text("₹${goodsTotal.toStringAsFixed(0)}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
]),
if (_selectedDeliveryMode != "self") ...[
  const SizedBox(height: 6),
  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Expanded(child: Text(isMiniBulk ? "2. सुरक्षा भाड़ा (Security Fare):" : "2. डिलीवरी भाड़ा (2 x ₹${finalOneWayFare.toStringAsFixed(0)}):", style: const TextStyle(fontSize: 12.5))),
    Text("₹${twoWayFare.toStringAsFixed(0)}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFEA580C))),
  ]),
  if (extraDistanceFare > 0)
    Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text("ℹ️ 30km से अधिक दूरी (+₹${extraDistanceFare.toStringAsFixed(0)}) भाड़े में शामिल", style: const TextStyle(fontSize: 10.5, color: Colors.black54)),
    ),
],
const SizedBox(height: 6),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
  Expanded(child: Text("3. प्लेटफ़ॉर्म फ़ीस (Platform Fee):", style: const TextStyle(fontSize: 12.5))),
  Text("₹${platformFee.toStringAsFixed(2)}", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF9F2089))),
]),
const Divider(height: 16),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
  const Text("कुल देय राशि (Total):", style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
  Text("₹${totalOrderBill.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
  const Expanded(child: Text("अभी ऑनलाइन अग्रिम (Online Advance):", style: TextStyle(fontSize: 12.5, color: Colors.blue, fontWeight: FontWeight.bold))),
  Text("₹${advancePayNow.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.blue)),
]),
const SizedBox(height: 5),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
  Expanded(child: Text(_selectedDeliveryMode == "self" ? "फार्म पर देय (Pay to Farmer):" : "डिलीवरी पर UPI देय (Pay on Delivery):", style: const TextStyle(fontSize: 12.5, color: Colors.black87, fontWeight: FontWeight.bold))),
  Text("₹${codPayToFarmer.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.black87)),
]),
                        if (_selectedDeliveryMode != "self") ...[
                          const SizedBox(height: 4),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            const Text("✅ सफल डिलीवरी पर वॉलेट में रिफंड/Refund:", style: TextStyle(color: Color(0xFF15803D), fontSize: 11, fontWeight: FontWeight.bold)),
                            Text("₹${finalOneWayFare.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF15803D))),
                          ]),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () {
                                           if (selectedDateIdx == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("⚠️ कृपया पहले पसंदीदा डिलीवरी तारीख चुनें/choose delivery date!"),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                                           }
                      if (_selectedDeliveryMode != "self" && _buyerAddressCtl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text("⚠️ डिलीवरी के लिए बस स्टॉप लैंडमार्क या पता दर्ज करना अनिवार्य है/Add is compulsory!"),
                          backgroundColor: Colors.red,
                        ));
                        return;
                      }

                          Navigator.pop(ctx);
    final orderId = 'AND-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    const _codeLetters = "ABCDEFGHJKLMNPQRSTUVWXYZ"; // I aur O hata diye taaki 1/0 se confusion na ho
final otp = "${100 + Random().nextInt(900)}${_codeLetters[Random().nextInt(_codeLetters.length)]}";
    final productSummary = _cartItems.map((e) => "${e['item']} (${e['qty']} ${e['unitType']})").join(", ");
    final firstFarm = _cartItems.first['farm'] as String;
    final firstFarmAddress = _cartItems.first['farmAddress'] as String;
    final farmerPhone = _cartItems.first['farmerPhone'] as String;
    final dist = _cartItems.first['dist'] as String;
    final allTags = _cartItems.map((e) => e['allocatedTags'] ?? "").where((t) => t.toString().isNotEmpty).join(" | ");
    final allWeights = _cartItems.map((e) => e['weight'] ?? "").join(", ");
    final dropAddress = _selectedDeliveryMode == "self" ? "फार्म पिकअप/Farm pickup by you (स्वयं लें)" : _buyerAddressCtl.text.trim();

    // 🔒 किसान का बैंक नाम और UPI सुरक्षित लॉक
    final farmerName = _cartItems.first['farmerName'] ?? firstFarm;
    final farmerUpi = _cartItems.first['farmerUpi'] ?? "$farmerPhone@upi";

    setState(() {
      AppState.escrowHold += advancePayNow;
      AppState.orders.insert(0, {
        "id": orderId,
        "otp": otp,
        "deliveryCode": otp,
        "buyerPhone": widget.phone,
        "farmerPhone": farmerPhone,
        "farmerName": farmerName,
        "farmerUpi": farmerUpi,
        "farmerPayAmount": codPayToFarmer,
        "paymentMode": "Pay After Delivery via UPI",
        "product": productSummary,
        "farm": firstFarm,
        "farmAddress": firstFarmAddress,
        "dist": dist,
        "tags": allTags,
        "weights": allWeights,
        "dropAddress": dropAddress,
        "mode": _selectedDeliveryMode,
        "goodsTotal": goodsTotal,
        "onewayFare": twoWayFare / 2,
        "twowayFare": twoWayFare,
                           "paidDelivery": twoWayFare,
                    "refundAmt": _selectedDeliveryMode == "self" ? 0.0 : finalOneWayFare,
                    "myFee": _selectedDeliveryMode == "self" ? 0.0 : finalOneWayFare,
                    "pieces": totalUnits,
                      "platformFee": platformFee,
        "advancePaid": advancePayNow,
        "codToFarmer": codPayToFarmer,
        "isMiniBulk": isMiniBulk,
        "autoArranger": "farmer",
        "status": "pending_seller",
       "preferredDate": "${availDates[selectedDateIdx!].day}/${availDates[selectedDateIdx!].month}/${availDates[selectedDateIdx!].year}",
         "returnBus": null,
      });
      _cartItems.clear();
      _buyerAddressCtl.clear();
    });

                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("ऑर्डर $orderId बुक! किसान को ₹${codPayToFarmer.toStringAsFixed(0)} देय। Delivery Code: $otp"),
                        duration: const Duration(seconds: 4),
                      ));
                    },
                  child: Text(_selectedDeliveryMode == "self" ? "₹${advancePayNow.toStringAsFixed(0)} ${tr("शुल्क जमा कर फार्म पिकअप बुक करें")}" : "₹${advancePayNow.toStringAsFixed(0)} ${tr("अग्रिम जमा कर ऑर्डर बुक करें")}", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
      void _addBatchDialog() {
    String selectedType = "अंडे";
    String? selectedGender;
    String selectedItem = "देसी पोल्ट्री अंडे";
    List<String> uploadedPhotos = [];
    String liveGpsCoord = "20.7002° N, 77.0082° E";
    bool isProcessingGps = false;
    bool allowCodByFarmer = false;
    bool allowHomeByFarmer = false;
    final customNameCtl = TextEditingController();
    final tagPrefixCtl = TextEditingController();
    final qtyCtl = TextEditingController();
    final rateCtl = TextEditingController();
    final piecesCtl = TextEditingController(text: "30");
    final addressCtl = TextEditingController(text: "पारस रेलवे क्रॉसिंग के पास, फार्म शेड #1");
    
    final todayDate = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    final prodDateCtl = TextEditingController(text: todayDate);
    final eggWeightCtl = TextEditingController();
    final birdWeightCtl = TextEditingController();
    final picker = ImagePicker();

    final Map<String, List<String>> itemOptions = {
      "अंडे": ["देसी पोल्ट्री अंडे", "कड़कनाथ ओरिजिनल अंडे", "व्हाइट टेबल एग्स", "ऑर्गेनिक बतख अंडे", "बटेर औषधीय अंडे", "ईमू जंबो औषधीय अंडे", "अन्य अंडे (Other Eggs)"],
      "पक्षी/बर्ड्स": ["देसी रंगीन चिकन", "कमर्शियल बॉयलर", "कड़कनाथ ब्लैक लाइव", "लोकल / फार्म बतख", "जापानी बटेर (Quail)", "ईमू वयस्क पक्षी", "अन्य नस्ल (Other Breed)"],
    };

    Future<String> fetchCurrentGps() async {
      try {
        LocationPermission perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium, timeLimit: const Duration(seconds: 5));
          return "${pos.latitude.toStringAsFixed(4)}° N, ${pos.longitude.toStringAsFixed(4)}° E";
        }
      } catch (_) {}
      return "20.7002° N, 77.0082° E";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setBState) {
          final isEgg = selectedType == "अंडे";
          final isOther = selectedItem.contains("अदर") || selectedItem.contains("अन्य");
          final unitLabel = isEgg ? "Crate (ट्रे)" : "Birds (नग)";
          final rateLabel = isEgg ? "रेट प्रति Crate (₹) *" : "रेट प्रति Bird (₹) *";

          Future<void> pickSinglePhoto(ImageSource src) async {
            try {
              final picked = await picker.pickImage(source: src, imageQuality: 80);
              if (picked != null) {
                setBState(() => isProcessingGps = true);
                final coord = await fetchCurrentGps();
                setBState(() {
                  uploadedPhotos.add(picked.path);
                  liveGpsCoord = coord;
                  isProcessingGps = false;
                });
              }
            } catch (e) {
              setBState(() => isProcessingGps = false);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("कैमरा या गैलरी खोलने में असमर्थ।")));
            }
          }

          Future<void> pickMultipleGalleryPhotos() async {
            try {
              final pickedList = await picker.pickMultiImage(imageQuality: 80);
              if (pickedList.isNotEmpty) {
                setBState(() => isProcessingGps = true);
                final coord = await fetchCurrentGps();
                setBState(() {
                  for (var item in pickedList) {
                    if (uploadedPhotos.length < 7) {
                      uploadedPhotos.add(item.path);
                    }
                  }
                  liveGpsCoord = coord;
                  isProcessingGps = false;
                });
              }
            } catch (e) {
              setBState(() => isProcessingGps = false);
            }
          }

                    return Padding(
            padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text("नई खेप/New listing (सभी अनिवार्य/All compulsory*)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                  const Divider(),
                  const Text("1. प्रकार चुनें (Type) *:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text("अंडे/Eggs"),
                          value: "अंडे/Eggs",
                          groupValue: selectedType,
                          onChanged: (v) {
                            setBState(() {
                              selectedType = v!;
                              selectedGender = null;
                              selectedItem = itemOptions[selectedType]!.first;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text("पक्षी/birds"),
                          value: "पक्षी/birds",
                          groupValue: selectedType,
                          onChanged: (v) {
                            setBState(() {
                              selectedType = v!;
                              selectedGender = null;
                              selectedItem = itemOptions[selectedType]!.first;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  if (!isEgg) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: const [
                        Text("2. लिंग चुनें (Gender) *:", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(width: 6),
                        Text("(चयन अनिवार्य)", style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            dense: true,
                            title: const Text("नर ♂️ (Rooster/Drake)"),
                            value: "नर ♂️",
                            groupValue: selectedGender,
                            onChanged: (v) => setBState(() => selectedGender = v!),
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            dense: true,
                            title: const Text("मादा ♀️ (Hen/Duck)"),
                            value: "मादा ♀️",
                            groupValue: selectedGender,
                            onChanged: (v) => setBState(() => selectedGender = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: tagPrefixCtl,
                      decoration: const InputDecoration(labelText: "टैग कोड * (उदा. D, K, B, Q)", border: OutlineInputBorder(), isDense: true, prefixIcon: Icon(Icons.tag, color: Colors.blue)),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: birdWeightCtl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: "पक्षी का औसत वजन / Weight (kg) *", hintText: "उदा. 0.25 या 1.8", border: OutlineInputBorder(), isDense: true, prefixIcon: Icon(Icons.scale, color: Color(0xFF15803D))),
                    ),
                  ] else ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: prodDateCtl, decoration: const InputDecoration(labelText: "उत्पादन तिथि/mgf dt*", border: OutlineInputBorder(), isDense: true))),
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: eggWeightCtl, decoration: const InputDecoration(labelText: "अंडे का वजन/Weight (g) *", hintText: "उदा. 12 या 50-55", border: OutlineInputBorder(), isDense: true))),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(isEgg ? "2. अंडे की नस्ल / Egg Breed *:" : "5. पक्षी की नस्ल / Bird Breed *:", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(6)),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      underline: const SizedBox(),
                      value: selectedItem,
                      items: itemOptions[selectedType]!.map((it) => DropdownMenuItem(value: it, child: Text(it))).toList(),
                      onChanged: (v) => setBState(() => selectedItem = v!),
                    ),
                  ),
                  if (isOther) ...[
                    const SizedBox(height: 10),
                            TextField(controller: customNameCtl, decoration: InputDecoration(labelText: isEgg ? "अंडे का नाम लिखें *" : "पक्षी की नस्ल का नाम लिखें (जैसे: हैदराबादी चिकन, राजहंस) *", border: const OutlineInputBorder())),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: uploadedPhotos.isNotEmpty ? const Color(0xFFECFDF5) : Colors.grey.shade50,
                      border: Border.all(color: uploadedPhotos.isNotEmpty ? const Color(0xFF15803D) : Colors.grey.shade400, width: 1.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("📸 photo (${uploadedPhotos.length}/7) *:", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF15803D))),
                            Text(uploadedPhotos.isEmpty ? "कम से कम 1 photo अनिवार्य" : "GPS: $liveGpsCoord", style: TextStyle(fontSize: 10, color: uploadedPhotos.isEmpty ? Colors.red : Colors.blueGrey, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text("पहला फोटो पूरे लॉट का संयुक्त (कंबाइन) और बाकी कांटे पर वजन व टैग के साथ लें।", style: TextStyle(fontSize: 11, color: Colors.black87)),
                        const SizedBox(height: 10),
                        if (uploadedPhotos.isNotEmpty) ...[
                          SizedBox(
                            height: 75,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: uploadedPhotos.length,
                              itemBuilder: (context, pIdx) {
                                return Stack(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      child: buildProductThumbnail(selectedItem, imagePath: uploadedPhotos[pIdx], gpsStamp: liveGpsCoord, width: 75, height: 75, tagOrWeightInfo: pIdx == 0 ? "कंबाइन" : "#${pIdx}"),
                                    ),
                                    Positioned(
                                      top: 2,
                                      right: 10,
                                      child: GestureDetector(
                                        onTap: () => setBState(() => uploadedPhotos.removeAt(pIdx)),
                                        child: Container(decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle), padding: const EdgeInsets.all(2), child: const Icon(Icons.close, size: 14, color: Colors.white)),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (uploadedPhotos.length < 7)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF15803D), side: const BorderSide(color: Color(0xFF15803D))),
                                  icon: const Icon(Icons.camera_alt, size: 16),
                                  label: Text(uploadedPhotos.isEmpty ? "1. कंबाइन / Combine 📷" : "कांटे / weight 📷"),
                                  onPressed: () => pickSinglePhoto(ImageSource.camera),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF9F2089), side: const BorderSide(color: Color(0xFF9F2089))),
                                  icon: const Icon(Icons.photo_library, size: 16),
                                  label: const Text("गैलरी/Gallery 🖼️"),
                                  onPressed: pickMultipleGalleryPhotos,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: qtyCtl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "मात्रा/Qty ($unitLabel) *", border: const OutlineInputBorder()))),
                      if (isEgg) ...[
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: piecesCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "1 क्रेट में अंडे/Eggs per Crate*", border: OutlineInputBorder()))),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: rateCtl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: rateLabel, border: const OutlineInputBorder())),
                  const SizedBox(height: 10),
                  TextField(controller: addressCtl, decoration: const InputDecoration(labelText: "फार्म का पूरा पिकअप पता/Farm Pickup Address *", border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                                // 🔒 किसान की पसंद पर आधारित COD चेकबॉक्स व कानूनी अस्वीकरण
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF9F2089)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: allowCodByFarmer,
                          activeColor: const Color(0xFF9F2089),
                          onChanged: (val) {
                            setBState(() {
                              allowCodByFarmer = val ?? false;
                            });
                          },
                        ),
                        const Expanded(
                          child: Text(
                            "विश्वसनीय कम्यूटर हेतु नकद / Allow COD for Commuter",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 12, right: 6, bottom: 4),
                      child: Text(
                        "⚠️ अस्वीकरण: यह सुविधा केवल आपके परिचित कम्यूटर के लिए है। नकद का लेन-देन पूर्णतः आपके व्यक्तिगत जोखिम पर होगा; ऐप की कोई वित्तीय/कानूनी जिम्मेदारी नहीं होगी।",
                        style: TextStyle(fontSize: 10, color: Color(0xFF6B21A8), fontWeight: FontWeight.w600),
                      ),
                    ),
                                        const Divider(height: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: allowHomeByFarmer,
                            activeColor: const Color(0xFF15803D),
                            onChanged: (val) {
                              setBState(() {
                                allowHomeByFarmer = val ?? false;
                              });
                            },
                          ),
                          const Expanded(
                            child: Text(
                              "🏠 होम डिलीवरी अनुमति / Allow Home Delivery (6-20 Units)",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () {
                      if (!isEgg && (selectedGender == null || selectedGender!.isEmpty)) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ कृपया पक्षी का लिंग (नर ♂️ या मादा ♀️) अवश्य चुनें!"), backgroundColor: Colors.red));
                        return;
                      }
                      if (!isEgg && birdWeightCtl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ पक्षी का कांटे पर वजन (kg) दर्ज करना अनिवार्य है!"), backgroundColor: Colors.red));
                        return;
                      }
                      if (isEgg && eggWeightCtl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ अंडे का वजन (ग्राम) दर्ज करना अनिवार्य है!"), backgroundColor: Colors.red));
                        return;
                      }
                      if (uploadedPhotos.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ कम से कम 1 फोटो अपलोड करना अनिवार्य है!"), backgroundColor: Colors.red));
                        return;
                      }
                      final parsedQty = int.tryParse(qtyCtl.text.trim()) ?? 0;
                      final parsedPrice = double.tryParse(rateCtl.text.trim()) ?? 0.0;
                      if (parsedQty <= 0 || parsedPrice <= 0.0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ कृपया वैध मात्रा और दर दर्ज करें!"), backgroundColor: Colors.red));
                        return;
                      }
                      if (addressCtl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("⚠️ कृपया फार्म का पूरा पिकअप पता दर्ज करें!"), backgroundColor: Colors.red));
                        return;
                      }

                      Navigator.pop(ctx);
                      final finalUnit = isEgg ? "Crates" : "Birds";
                      final eggCount = isEgg ? (int.tryParse(piecesCtl.text.trim()) ?? 30) : 1;
                      String baseName = isOther && customNameCtl.text.trim().isNotEmpty ? customNameCtl.text.trim() : selectedItem;
                      final finalTitle = isEgg ? "$baseName (तारीख: ${prodDateCtl.text.trim()})" : "$baseName ($selectedGender)";

                      // बटेर / क्वॉइल के लिए सटीक मार्जिन लॉजिक
                      final bool isQuail = baseName.toLowerCase().contains("बटेर") || baseName.toLowerCase().contains("quail");
                      String weightDesc;
                      if (isEgg) {
                        final marginStr = isQuail ? "±5g" : "±10g";
                        weightDesc = "${eggWeightCtl.text.trim()}g/अंडा ($marginStr मार्जिन)";
                      } else {
                        final marginStr = isQuail ? "±60g" : "±150g";
                        weightDesc = "${birdWeightCtl.text.trim()}kg ($marginStr मार्जिन)";
                      }

                      final prefix = tagPrefixCtl.text.trim().isEmpty ? (isQuail ? "Q" : "D") : tagPrefixCtl.text.trim();

                            final newSellerItem = {
        "item": finalTitle,
        "type": selectedType,
        "qty": "$parsedQty $finalUnit",
        "price": parsedPrice,
        "pieces": eggCount,
        "weight": weightDesc,
        "tagPrefix": prefix,
        "prodDate": isEgg ? prodDateCtl.text.trim() : null,
        "bestBefore": isEgg ? "उत्पादन से 30 दिन" : null,
        "farm": "मेरा फार्म (${widget.phone})",
        "farmAddress": addressCtl.text.trim(),
        "farmerPhone": widget.phone,
        "grade": isEgg ? "तारीख मुद्रित • 30 Days Fresh" : "प्रत्येक पक्षी टैग युक्त",
        "image": uploadedPhotos.isNotEmpty ? uploadedPhotos.first : "",
        "gallery": uploadedPhotos,
        "gps": liveGpsCoord,
        "allowCod": allowCodByFarmer,
      "allowHomeDelivery": allowHomeByFarmer,
      };

      final newProductItem = {
"cat": selectedType == "अंडे" ? "अंडे" : (isOther ? "अदर" : (selectedItem.contains("बतख") || selectedItem.contains("Duck") ? "बतख" : (selectedItem.contains("कड़कनाथ") ? "कड़कनाथ" : (selectedItem.contains("ब्रॉयलर") ? "ब्रॉयलर चिकन" : "देसी चिकन")))),
"sub": isOther ? "अदर" : (isEgg ? (selectedItem.contains("कड़कनाथ") ? "कड़कनाथ अंडे" : (selectedItem.contains("टेबल") ? "टेबल एग्स" : (selectedItem.contains("बतख") ? "बतख के अंडे" : (selectedItem.contains("बटेर") ? "बटेर अंडे" : (selectedItem.contains("ईमू") ? "ईमू अंडे" : "देसी अंडे"))))) : (selectedItem.contains("बतख") ? "बतख" : selectedItem.split(" ").first)),
        "item": finalTitle,
        "unitType": isEgg ? "Crate" : "Bird",
        "piecesPerCrate": eggCount,
        "availableQty": parsedQty,
        "qty": parsedQty,
        "mfgDate": DateTime.now().toIso8601String(),        
        "weight": weightDesc,
        "tagPrefix": prefix,
        "prodDate": isEgg ? prodDateCtl.text.trim() : null,
        "bestBefore": isEgg ? "उत्पादन से 30 दिन" : null,
        "price": parsedPrice,
        "farm": "मेरा फार्म (${widget.phone})",
        "farmAddress": addressCtl.text.trim(),
        "farmerPhone": widget.phone,
        "dist": "0.0 किमी",
        "grade": isEgg ? "ग्रेड A अंडा • 30 दिन अवधि" : "वजन समूह • टैग",
        "image": uploadedPhotos.isNotEmpty ? uploadedPhotos.first : "",
        "gallery": uploadedPhotos,
        "gps": liveGpsCoord,
        "allowCod": allowCodByFarmer,
     "allowHomeDelivery": allowHomeByFarmer,
        };

            setState(() {
        _sellerListings.insert(0, newSellerItem);
        _allProducts.insert(0, newProductItem);
      });
      globalSellerListings.insert(0, newSellerItem);
      globalAllProducts.insert(0, newProductItem);
                      
    
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("खेप अनिवार्य सत्यापन के साथ लाइव हो गई!")));
                    },
                    child: Text(tr("खेप तुरंत लाइव करें"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
      }
                        
  void _editBatchDialog(int index) {
    final lot = _sellerListings[index];
    final isEgg = lot["type"] == "अंडे" || lot["item"].toString().contains("अंडे");
    final qtyCtl = TextEditingController(text: lot["qty"].toString().replaceAll(RegExp(r'[^0-9]'), ''));
    final rateCtl = TextEditingController(text: lot["price"].toString().replaceAll(RegExp(r'[^0-9]'), ''));
    final pcsCtl = TextEditingController(text: (lot["pieces"] ?? 30).toString());
    final addressCtl = TextEditingController(text: (lot["farmAddress"] ?? "फार्म पता उपलब्ध").toString());

    _modal("लॉट अपडेट करें (${lot['item']})", [
      Text("उत्पाद: ${lot['item']} (${isEgg ? 'अंडे' : 'पक्षी'})", style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      TextField(controller: qtyCtl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "नई मात्रा (${isEgg ? 'Crates' : 'Birds'})", border: const OutlineInputBorder())),
      if (isEgg) ...[
        const SizedBox(height: 10),
        TextField(controller: pcsCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "1 क्रेट में अंडों की संख्या", border: OutlineInputBorder())),
      ],
      const SizedBox(height: 10),
      TextField(controller: rateCtl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "नया रेट (${isEgg ? '₹/Crate' : '₹/Bird'})", border: const OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: addressCtl, decoration: const InputDecoration(labelText: "फार्म का पता", border: const OutlineInputBorder())),
    ], "बदलाव सेव करें", () {
      final unitStr = isEgg ? "Crates" : "Birds";
      final parsedRate = double.tryParse(rateCtl.text.trim()) ?? 190.0;
      final parsedPcs = int.tryParse(pcsCtl.text.trim()) ?? 30;

      setState(() {
        _sellerListings[index]["qty"] = "${qtyCtl.text.trim()} $unitStr";
        _sellerListings[index]["price"] = parsedRate;
        _sellerListings[index]["pieces"] = parsedPcs;
        _sellerListings[index]["farmAddress"] = addressCtl.text.trim();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("लॉट की जानकारी अपडेट हो गई!")));
    });
  }

  void _modal(String title, List<Widget> body, String btnText, VoidCallback onAct) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
              const Divider(),
              ...body,
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: () {
                  Navigator.pop(ctx);
                  onAct();
                },
                child: Text(btnText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }
    @override
    int _bottomTabIdx = 0;
String _selectedRoleMode = "buyer";
String _homeSearchQuery = "";
String _homeCatFilter = "सभी";

        void _openMarketplacePage() {
    final mpCategories = [
  "All",
  "📱 Electronics",
  "🏍️ Vehicles",
  "⌚ Fashion & Accessories",
  "🏠 Home & Kitchen",
  "🍱 Food & Dishes",
  "🍎 Fruits",
  "🌾 Agri Products",
  "💄 Beauty Products",
  "👕 Clothes",
  "🎒 Bags",
  "📦 Other",
   ];

      double calcPlatformFee(double amount) {
    if (amount <= 100) return 0.0;
    if (amount <= 500) return 5.0;
    if (amount <= 600) return 6.0;
    if (amount <= 700) return 7.0;
    if (amount <= 800) return 8.0;
    if (amount <= 900) return 9.0;
    if (amount <= 2000) return 10.0;
    if (amount <= 3000) return 15.0;
    if (amount <= 4000) return 20.0;
    if (amount <= 5000) return 25.0;
    if (amount <= 6000) return 30.0;
    if (amount <= 7000) return 35.0;
    if (amount <= 10000) return 40.0;
    final int extraSlabs = ((amount - 10000) / 10000).ceil();
    return 40.0 + (extraSlabs * 10.0);
  }
          
    double calcDeliveryCharge(Map item, int distanceKm, int qty, bool isSelfPickup) {
      if (isSelfPickup) return 0.0;
      final String pType = (item["parcelType"] ?? "small_1kg").toString();

      if (pType == "seller_custom") {
        final Map rates = (item["sellerDistanceRates"] is Map)
            ? item["sellerDistanceRates"]
            : {"10": 150, "20": 250, "30": 350, "40": 450, "50": 550};
        return (rates["$distanceKm"] ?? rates["30"] ?? 250).toDouble();
      }

      double base = 10.0;
      if (pType == "food_fruit") {
        base = 10.0 * qty;
      } else if (pType == "small_1kg") {
        base = 10.0;
      } else if (pType == "box_1sqft") {
        base = 25.0;
      } else if (pType == "box_2sqft") {
        base = 40.0;
      } else if (pType == "heavy_kg") {
        final double wt = (item["weightKg"] ?? 1).toDouble();
        base = 20.0 * (wt < 1 ? 1 : wt);
      }

      if (distanceKm > 30) {
        final int extraSlabs = ((distanceKm - 30) / 10).ceil();
        base += extraSlabs * 5.0;
      }
      return base;
    }

    if (AppState.marketplaceItems.isEmpty) {
      AppState.marketplaceItems.addAll([
        {
          "title": "ताज़ा हापुस आम (1 किलो पेटी)",
          "category": "🍎 Fruits",
          "condition": "NEW",
          "price": 120,
          "mrp": 160,
          "shopName": "अकोला फ़्रूट मंडी",
          "location": "मेन मार्केट, अकोला ➔ पारस गाँव",
          "expiryDate": "2 दिन के अंदर ताज़ा उपयोग",
          "clothSize": "",
          "parcelType": "food_fruit",
          "weightKg": 1,
          "seller": "अकोला फ़्रूट मंडी",
          "desc": "सीधे बगीचे से ताज़ा तोड़े हुए हापुस आम। लाइव GPS सत्यापित पैकिंग।",
          "imagePath": "",
          "imagePaths": [],
          "isLiveGpsPhoto": true,
        },
        {
          "title": "चिकन शोरमा रोल (स्पेशल प्लेट)",
          "category": "🍱 Food & Dishes",
          "condition": "NEW",
          "price": 50,
          "mrp": 70,
          "shopName": "ज़ायका किचन व रेस्टोरेंट",
          "location": "स्टेशन रोड, अकोला",
          "expiryDate": "उसी दिन ताज़ा (6 घंटे)",
          "clothSize": "",
          "parcelType": "food_fruit",
          "weightKg": 1,
          "seller": "ज़ायका किचन",
          "desc": "ताज़ा गरमा-गरम चिकन शोरमा, मेयोनीज़ व चटनी सहित।",
          "imagePath": "",
          "imagePaths": [],
          "isLiveGpsPhoto": true,
        },
        {
          "title": "पुराना 1 HP वाटर पंप (12 किलो)",
          "category": "📱 Electronics",
          "condition": "OLD",
          "price": 2000,
          "mrp": 3800,
          "shopName": "रमेश कृषि व मोटर स्टोर",
          "location": "तहसील चौक, बालापुर",
          "expiryDate": "6 माह मोटर चेकिंग गारंटी",
          "clothSize": "",
          "parcelType": "heavy_kg",
          "weightKg": 12,
          "seller": "रमेश कृषि स्टोर",
          "desc": "अच्छी चालू कंडीशन में 1 HP मोटर पंप। मौके पर चलाकर चेक करें।",
          "imagePath": "",
          "imagePaths": [],
          "isLiveGpsPhoto": false,
        },
        {
          "title": "हीरो स्प्लेंडर प्लस (2019 मॉडल)",
          "category": "🏍️ Vehicles",
          "condition": "OLD",
          "price": 34000,
          "mrp": 55000,
          "shopName": "अनिल ऑटो डील",
          "location": "टी-पॉइंट पारस, ता. बालापुर",
          "expiryDate": "",
          "clothSize": "",
          "parcelType": "seller_custom",
          "sellerDistanceRates": {"10": 300, "20": 500, "30": 700, "40": 900, "50": 1100},
          "seller": "अनिल राज झा",
          "desc": "सिंगल ओनर, क्लियर काग़ज़ात व बढ़िया माइलेज। खुद आकर देखें।",
          "imagePath": "",
          "imagePaths": [],
          "isLiveGpsPhoto": false,
        },
        {
          "title": "मेंस कैज़ुअल शर्ट व जींस कॉम्बो",
          "category": "👕 Clothes",
          "condition": "NEW",
          "price": 799,
          "mrp": 1299,
          "shopName": "ट्रेंडज़ मेन्स वियर",
          "location": "गांधी चौक, अकोला",
          "expiryDate": "",
          "clothSize": "M, L, XL (32, 34, 36)",
          "parcelType": "box_1sqft",
          "weightKg": 1,
          "seller": "ट्रेंडज़ मेन्स वियर",
          "desc": "ब्रांडेड फ़िटिंग शर्ट और स्ट्रेचेबल डेनिम जींस।",
          "imagePath": "",
          "imagePaths": [],
          "isLiveGpsPhoto": false,
        },
      ]);
    }

    IconData catIcon(String cat) {
      if (cat.contains("इलेक्ट्रॉनिक्स")) return Icons.devices_other;
      if (cat.contains("व्हीकल")) return Icons.two_wheeler;
      if (cat.contains("फ़ैशन") || cat.contains("क्लोथ्स")) return Icons.checkroom;
      if (cat.contains("किचन")) return Icons.kitchen;
      if (cat.contains("फ़ूड")) return Icons.lunch_dining;
      if (cat.contains("फ़्रूट्स")) return Icons.eco;
      if (cat.contains("एग्री")) return Icons.agriculture;
      if (cat.contains("ब्यूटी")) return Icons.face_retouching_natural;
      return Icons.inventory_2_outlined;
    }

    Widget buildAdImage(Map item, {double height = 145, BoxFit fit = BoxFit.cover, String? overridePath}) {
      final List imgs = (item["imagePaths"] is List) ? item["imagePaths"] : [];
      final String path = overridePath ??
          (imgs.isNotEmpty ? imgs[0].toString() : (item["imagePath"] ?? "").toString());
      final String cat = (item["category"] ?? "").toString();

      if (path.isNotEmpty) {
        return Image.file(
          File(path),
          height: height,
          width: double.infinity,
          fit: fit,
        );
      }
      return Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF15803D).withOpacity(0.14),
              const Color(0xFF9F2089).withOpacity(0.10),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(catIcon(cat), size: height > 180 ? 72 : 44, color: const Color(0xFF15803D)),
            const SizedBox(height: 6),
            Text(
              cat,
              style: TextStyle(
                fontSize: height > 180 ? 14 : 11,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      );
    }

    // स्टेप 3: फ़ुल-स्क्रीन इमेज ज़ूम व्यूअर
    void openFullScreenZoomImage(BuildContext parentCtx, Map item, String activePath) {
      Navigator.push(
        parentCtx,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              title: Text(
                (item["title"] ?? "इमेज विवरण").toString(),
                style: const TextStyle(fontSize: 14),
              ),
            ),
            body: Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                child: activePath.isNotEmpty
                    ? Image.file(File(activePath), fit: BoxFit.contain)
                    : Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(catIcon((item["category"] ?? "").toString()),
                                size: 110, color: const Color(0xFF15803D)),
                            const SizedBox(height: 12),
                            Text(
                              (item["title"] ?? "").toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (mCtx) {
          String mpSearch = "";
          String mpCat = "सभी";
          String mpCondition = "ALL";

          return StatefulBuilder(
            builder: (ctx, setMpState) {
              final filteredItems = AppState.marketplaceItems.where((item) {
                final title = (item["title"] ?? "").toString().toLowerCase();
                final cat = (item["category"] ?? "").toString();
                final cond = (item["condition"] ?? "NEW").toString();

                final matchSearch = mpSearch.trim().isEmpty ||
                    title.contains(mpSearch.trim().toLowerCase()) ||
                    cat.toLowerCase().contains(mpSearch.trim().toLowerCase());
                final matchCat = mpCat == "सभी" || cat == mpCat;
                final matchCond = mpCondition == "ALL" || cond == mpCondition;

                return matchSearch && matchCat && matchCond && ((item["stock"] ?? 1) as int) > 0;
              }).toList();

              // स्टेप 2: पूरा विज्ञापन पेज (मल्टी-इमेज गैलरी + दुकान पता + साइज़/एक्सपायरी + लाइव बिल)
              void openFullAdSheet(Map item) {
                final bool isNew = item["condition"] == "NEW";
                final String cat = (item["category"] ?? "").toString();
                final String pType = (item["parcelType"] ?? "small_1kg").toString();
                final String catLow = cat.toLowerCase();
final String titleLow = (item["title"] ?? "").toString().toLowerCase();
final bool isPerishable = catLow.contains("fruit") || catLow.contains("फल") ||
    catLow.contains("food") || catLow.contains("dish") || catLow.contains("sweet") ||
    titleLow.contains("sweet") || titleLow.contains("मिठाई") || titleLow.contains("biryani");
                final bool isSellerCustom = pType == "seller_custom";

                final List rawImgs = (item["imagePaths"] is List) ? item["imagePaths"] : [];
                final List allImgs = rawImgs.isNotEmpty
                    ? rawImgs
                    : ((item["imagePath"] ?? "").toString().isNotEmpty ? [item["imagePath"]] : []);

                int selectedImgIdx = 0;
                int qty = 1;
                int selectedDist = 30;
                 bool? isSelfPickup;
                DateTime? selectedBookingDate;
                String formatShortDate(DateTime d) {
                  final now = DateTime.now();
                  final diff = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
                  final base = "${d.day}/${d.month}";
                  if (diff == 0) return "$base (आज)";
                  if (diff == 1) return "$base (कल)";
                  return base;
                }
                                String selectedDayLabel = "";
                String selectedSlotLabel = "";
                final bool sellerAllowsCod = item["allowCod"] == true;
                String buyerPayMode = "";
                String chosenSize = "";
String chosenColor = "";
                showModalBottomSheet(
                  context: ctx,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (adCtx) => StatefulBuilder(
                    builder: (adCtx2, setAdState) {
                      final double unitPrice = (item["price"] ?? 0).toDouble();
                      final double itemTotal = unitPrice * qty;
                      final double pFee = calcPlatformFee(itemTotal);
                      final double dCharge = calcDeliveryCharge(item, selectedDist, qty, isSelfPickup == true);
                      final double grandTotal = itemTotal + pFee + dCharge;
final Map displaySizes = (item["sizeStockMap"] is Map && (item["sizeStockMap"] as Map).isNotEmpty)
    ? (item["sizeStockMap"] as Map)
    : (item["category"].toString().toLowerCase().contains("cloth") || item["category"].toString().contains("क्लॉथ"))
        ? {"S": 1, "M": 1, "L": 1, "XL": 1}
        : {};
                      
                      final List cVariants = (item["colorVariants"] is List) ? (item["colorVariants"] as List) : [];
final Map? selVariant = chosenColor.isNotEmpty
    ? cVariants.cast().firstWhere(
        (v) => (v?["name"] ?? "").toString() == chosenColor,
        orElse: () => null,
      )
    : null;
final String activeImgPath = (selVariant != null && (selVariant["path"] ?? "").toString().isNotEmpty)
    ? selVariant["path"].toString()
    : (allImgs.isNotEmpty ? allImgs[selectedImgIdx].toString() : "");

                      return DraggableScrollableSheet(
                        initialChildSize: 0.90,
                        maxChildSize: 0.96,
                        minChildSize: 0.6,
                        expand: false,
                        builder: (_, scrollCtl) => SingleChildScrollView(
                          controller: scrollCtl,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // मुख्य इमेज (टैप करने पर फ़ुल साइज ज़ूम)
                              GestureDetector(
                                onTap: () => openFullScreenZoomImage(adCtx2, item, activeImgPath),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: buildAdImage(item, height: 220, overridePath: activeImgPath),
                                    ),
                                    Positioned(
                                      bottom: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.72),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.zoom_out_map, color: Colors.white, size: 15),
                                            SizedBox(width: 4),
                                            Text("फ़ुल साइज ज़ूम",
                                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            if (item["colorVariants"] is List && (item["colorVariants"] as List).isNotEmpty) ...[
  const SizedBox(height: 8),
  const Text(
    "उपलब्ध कलर (फ़ोटो देखने के लिए टैप करें):",
    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
  ),
  const SizedBox(height: 6),
  SizedBox(
    height: 76,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: (item["colorVariants"] as List).map((cv) {
        final String cName = (cv["name"] ?? "").toString();
        final String cPath = (cv["path"] ?? "").toString();
        final bool isSel = chosenColor == cName;
        return GestureDetector(
          onTap: () => setAdState(() {
            chosenColor = cName;
          }),
          child: Container(
            width: 62,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSel ? const Color(0xFF9F2089) : Colors.grey.shade300,
                width: isSel ? 2.5 : 1,
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    child: cPath.isNotEmpty
                        ? Image.file(File(cPath), width: 62, fit: BoxFit.cover)
                        : const Icon(Icons.image, size: 24),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    cName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    ),
  ),
],
                              // अगर 1 से ज़्यादा फ़ोटो हैं तो नीचे थंबनेल स्विचर (आगे, पीछे, ज़ूम व्यू)
                              if (allImgs.length > 1) ...[
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 58,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: allImgs.length,
                                    itemBuilder: (_, idx) {
                                      final bool sel = selectedImgIdx == idx;
                                      return GestureDetector(
                                        onTap: () => setAdState(() => selectedImgIdx = idx),
                                        child: Container(
                                          width: 58,
                                          margin: const EdgeInsets.only(right: 8),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: sel ? const Color(0xFF9F2089) : Colors.grey.shade300,
                                              width: sel ? 2.5 : 1,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: Image.file(File(allImgs[idx].toString()), fit: BoxFit.cover),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],

                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isNew ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isNew ? "✨ NEW • $cat" : "♻️ OLD • $cat",
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isNew ? const Color(0xFF15803D) : const Color(0xFFB45309),
                                      ),
                                    ),
                                  ),
                                  if (item["isLiveGpsPhoto"] == true) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDBEAFE),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        "📸 Live GPS Verified",
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                                      ),
                                    ),
                                  ],
                                ],
                              ),

                              const SizedBox(height: 8),
                              Text(
                                item["title"].toString(),
                                style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    "₹${item['price']}",
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                                  ),
                                  if ((item["mrp"] ?? 0) > (item["price"] ?? 0)) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      "₹${item['mrp']}",
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: Colors.grey,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  if (isNew)
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF9F2089)),
                                          onPressed: qty > 1 ? () => setAdState(() => qty--) : null,
                                        ),
                                        Text("$qty", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                        IconButton(
                                          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF15803D)),
                                          onPressed: () => setAdState(() => qty++),
                                        ),
                                      ],
                                    ),
                                ],
                              ),

                              // कपड़ों की साइज़ / नंबर बैज
                              if (displaySizes.isNotEmpty) ...[
  const SizedBox(height: 8),
  const Text("साइज़ चुनें (Select Size) *", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
  Wrap(
    spacing: 6,
    children: displaySizes.entries.where((e) => (e.value as int) > 0).map((e) {
      final String sz = e.key.toString();
      final int qtyLeft = e.value as int;
      return ChoiceChip(
        label: Text("$sz ($qtyLeft बाकी)", style: const TextStyle(fontSize: 11)),
        selected: chosenSize == sz,
        onSelected: (_) => setAdState(() => chosenSize = sz),
      );
    }).toList(),
  ),
],
if (item["sizeStockMap"] is Map && (item["sizeStockMap"] as Map).isNotEmpty) ...[
  const SizedBox(height: 6),
  const Text(
    "सेलर स्टॉक कंट्रोल (दुकान पर बिकने पर आउट ऑफ स्टॉक करें):",
    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
  ),
  Wrap(
    spacing: 6,
    children: (item["sizeStockMap"] as Map).keys.map((sz) {
      final int q = (item["sizeStockMap"][sz] ?? 0) as int;
      return ActionChip(
        label: Text(
          q > 0 ? "$sz: $q (Out of Stock करें)" : "$sz: Out of Stock (In Stock करें)",
          style: TextStyle(
            fontSize: 10.5,
            color: q > 0 ? Colors.red.shade800 : Colors.green.shade800,
          ),
        ),
        onPressed: () {
          setAdState(() {
            item["sizeStockMap"][sz] = q > 0 ? 0 : 1;
          });
          setState(() {});
        },
      );
    }).toList(),
  ),
],
                              
                              if ((item["bagSize"] ?? "").toString().isNotEmpty) ...[
  const SizedBox(height: 6),
  Text("🎒 ${item["bagType"]} • साइज़: ${item["bagSize"]}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
],
if ((item["colors"] ?? "").toString().trim().isNotEmpty) ...[
  const SizedBox(height: 8),
  const Text("कलर चुनें (Select Color) *", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
  Wrap(
    spacing: 6,
    children: item["colors"].toString().split(",").map((c) => c.trim()).where((c) => c.isNotEmpty).map((col) {
      return ChoiceChip(
        label: Text(col, style: const TextStyle(fontSize: 11)),
        selected: chosenColor == col,
        onSelected: (_) => setAdState(() => chosenColor = col),
      );
    }).toList(),
  ),
],


                              // एक्सपायरी / वारंटी डेट बैज
                              if ((item["expiryDate"] ?? "").toString().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "📅 एक्सपायरी / वैधता: ${item['expiryDate']}",
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 8),
                              Text(
                                (item["desc"] ?? "").toString(),
                                style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.35),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "🏪 दुकान / विक्रेता: ${(item['shopName'] ?? item['seller'] ?? '').toString()}",
                                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      "📍 दुकान का पता: ${(item['location'] ?? '').toString()}",
                                      style: const TextStyle(fontSize: 12, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),

                              const Divider(height: 20),

                                                              if (isPerishable) ...[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("📅 डिलीवरी तारीख (30 दिन तक):",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF9F2089))),
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        backgroundColor: const Color(0xFFF3E8FF),
                                      ),
                                      icon: const Icon(Icons.calendar_month, size: 16, color: Color(0xFF9F2089)),
                                      label: Text(tr("कैलेंडर खोलें"),
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF9F2089))),
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: adCtx2,
                                         initialDate: selectedBookingDate ?? DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime.now().add(const Duration(days: 30)),
                                        );
                                        if (picked != null) {
                                          setAdState(() {
                                            selectedBookingDate = picked;
                                            selectedDayLabel = formatShortDate(picked);
                                            final now = DateTime.now();
                                            final isSameToday = picked.year == now.year && picked.month == now.month && picked.day == now.day;
                                            if (isSameToday && now.hour >= 8) {
                                              selectedSlotLabel = "🌇 शाम का ऑर्डर";
                                            }
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  height: 38,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: 30,
                                    itemBuilder: (_, idx) {
                                      final d = DateTime.now().add(Duration(days: idx));
                                      final lbl = formatShortDate(d);
                                      final bool selDay = selectedDayLabel == lbl;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: ChoiceChip(
                                          label: Text(
                                            lbl,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.bold,
                                              color: selDay ? Colors.white : Colors.black87,
                                            ),
                                          ),
                                          selected: selDay,
                                          selectedColor: const Color(0xFF9F2089),
                                          onSelected: (_) {
                                            setAdState(() {
                                              selectedBookingDate = d;
                                              selectedDayLabel = lbl;
                                              if (idx == 0 && DateTime.now().hour >= 8) {
                                                selectedSlotLabel = "🌇 शाम का ऑर्डर";
                                              }
                                            });
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Builder(
                                  builder: (_) {
                                    final now = DateTime.now();
                                    final bool isToday = selectedBookingDate != null &&
                        selectedBookingDate!.year == now.year &&
                        selectedBookingDate!.month == now.month &&
                        selectedBookingDate!.day == now.day;
                                    final bool afternoonClosed = isToday && now.hour >= 8;
                                    final bool eveningClosed = isToday && now.hour >= 15;

                                    if (isToday && eveningClosed) {
                                      return Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          "आज के लिए बुकिंग का समय समाप्त हो चुका है। कृपया ऊपर अगली तारीख चुनें।",
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                                        ),
                                      );
                                    }

                                    return Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        if (!afternoonClosed)
                                          ChoiceChip(
                                            label: Text("☀️ ${tr("दोपहर का ऑर्डर")}",
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: selectedSlotLabel == "☀️ दोपहर का ऑर्डर" ? Colors.white : Colors.black87),
                                            ),
                                            selected: selectedSlotLabel == "☀️ दोपहर का ऑर्डर",
                                            selectedColor: const Color(0xFF15803D),
                                            onSelected: (_) => setAdState(() => selectedSlotLabel = "☀️ दोपहर का ऑर्डर"),
                                          ),
                                        if (!eveningClosed)
                                          ChoiceChip(
                                            label: Text("🌆 ${tr("शाम का ऑर्डर")}",
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: selectedSlotLabel == "🌇 शाम का ऑर्डर" ? Colors.white : Colors.black87),
                                            ),
                                            selected: selectedSlotLabel == "🌇 शाम का ऑर्डर",
                                            selectedColor: const Color(0xFF15803D),
                                            onSelected: (_) => setAdState(() => selectedSlotLabel = "🌇 शाम का ऑर्डर"),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),
                              ],
                            
                              const Text("🚚 डिलीवरी मोड व दूरी चुनें",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF15803D))),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: ChoiceChip(
                                      label: Center(
                                        child: Text(
                                          isSellerCustom ? "🚚 ${tr("सेलर होम डिलीवरी")}" : "🛵 ${tr("होम डिलीवरी")}",
                         style: TextStyle(fontSize: 11.5, color: isSelfPickup == false ? Colors.white : Colors.black87),
                        ),
                      ),
                      selected: isSelfPickup == false,
                                      selectedColor: const Color(0xFF9F2089),
                                      onSelected: (_) => setAdState(() => isSelfPickup = false),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ChoiceChip(
                                      label: Center(
                                        child: Text("🤝 ${tr("सेल्फ़-पिकअप (₹0)")}",
                                        style: TextStyle(fontSize: 11.5, color: isSelfPickup == true ? Colors.white : Colors.black87),
                                        ),
                                      ),
                                       selected: isSelfPickup == true,
                                      selectedColor: const Color(0xFF15803D),
                                      onSelected: (_) => setAdState(() => isSelfPickup = true),
                                    ),
                                  ),
                                ],
                              ),

                                if (isSelfPickup == false) ...[
                                const SizedBox(height: 8),
                                DropdownButtonFormField(
                                  value: selectedDist,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: "सेलर से आपकी दूरी (किमी)",
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  items: (isSellerCustom ? [10, 20, 30, 40, 50] : [30, 40, 50, 60])
                                      .map((d) => DropdownMenuItem(
                                            value: d,
                                            child: Text(
                                              isSellerCustom
                                                  ? "$d किमी तक (सेलर भाड़ा: ₹${calcDeliveryCharge(item, d, qty, false).toStringAsFixed(0)})"
                                                  : (d == 30 ? "30 किमी तक (बेस रेट)" : "$d किमी तक (+₹${((d - 30) ~/ 10) * 5} दूरी शुल्क)"),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ))
                                      .toList(),
                                  onChanged: (v) => setAdState(() => selectedDist = int.parse(v.toString())),
                                ),
                              ],
                              const SizedBox(height: 10),
                              const Text("💳 पेमेंट मोड चुनें (एडमिन एस्क्रो सुरक्षित):",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF9F2089))),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: ChoiceChip(
                                      label: Center(
                                        child: Text(
                                          "💳 ऑनलाइन पेमेंट",
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                            color: buyerPayMode.startsWith("Online") ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      selected: buyerPayMode.startsWith("Online"),
                                      selectedColor: const Color(0xFF15803D),
                                      onSelected: (_) => setAdState(() => buyerPayMode = "Online Payment (Admin Escrow)"),
                                    ),
                                  ),
                                  if (sellerAllowsCod) ...[
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ChoiceChip(
                                        label: Center(
                                          child: Text(
                                            "💵 कैश ऑन डिलीवरी",
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.bold,
                                              color: buyerPayMode.startsWith("COD") ? Colors.white : Colors.black87,
                                            ),
                                          ),
                                        ),
                                        selected: buyerPayMode.startsWith("COD"),
                                        selectedColor: const Color(0xFFB45309),
                                        onSelected: (_) => setAdState(() => buyerPayMode = "COD (Cash on Delivery)"),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (!sellerAllowsCod)
                                const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text(
                                    "ℹ️ इस आइटम पर सेलर ने केवल ऑनलाइन पेमेंट की अनुमति दी है (डिलीवरी के बाद एडमिन वॉलेट से डिस्ट्रीब्यूट होगा)।",
                                    style: TextStyle(fontSize: 11, color: Colors.black54),
                                  ),
                                ),
                              
                              const SizedBox(height: 12),

                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF16A34A)),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("सामान की कीमत / Item Price ($qty Qty):", style: const TextStyle(fontSize: 12.5)),
                                        Text("₹${itemTotal.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          isSelfPickup == true
    ? "डिलीवरी भाड़ा (Self-Pickup):"
: (isSellerCustom ? "सेलर होम डिलीवरी (Seller Delivery):" : "होम डिलीवरी भाड़ा (Delivery Fee):"),
                                          style: const TextStyle(fontSize: 12.5),
                                        ),
                                        Text("₹${dCharge.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          itemTotal < 100
                                              ? "ऐप प्लेटफ़ॉर्म फ़ीस / Platform Fee (<₹100 Free):"
: "ऐप प्लेटफ़ॉर्म फ़ीस / Platform Fee (Slab):",
                                          style: const TextStyle(fontSize: 12.5),
                                        ),
                                        Text("₹${pFee.toStringAsFixed(2)}",
                                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF9F2089))),
                                      ],
                                    ),
                                    const Divider(height: 14),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text("कुल देय राशि (Total):",
                                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
                                        Text("₹${grandTotal.toStringAsFixed(2)}",
                                            style: const TextStyle(
                                                fontSize: 16.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),

                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF9F2089),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.shopping_bag),
                                  label: Text(
                                    "Buy Now (अभी खरीदें) • ₹${grandTotal.toStringAsFixed(2)}",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                                                    onPressed: () {
                                    if ((isPerishable && (selectedBookingDate == null || selectedSlotLabel.isEmpty)) ||
                                        isSelfPickup == null ||
                                        buyerPayMode.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          backgroundColor: Colors.red,
                                          content: Text("⚠️ कृपया पहले तारीख/स्लॉट, डिलीवरी मोड और पेमेंट का तरीका चुनें!"),
                                        ),
                                      );
                                      return;
                                    }
                                    Navigator.pop(adCtx2);
                                    setState(() {
  _cartItems.add({
    "items": "${item['title']} (${(isSelfPickup == true) ? 'Self-Pickup' : '$selectedDist km'})",
    "price": grandTotal.round(),
    "qty": 1,
    "cat": item["category"],
    "deliverySlot": isPerishable ? "$selectedDayLabel • $selectedSlotLabel" : "Standard",
    "payMode": buyerPayMode,
    "settlement": "Admin Escrow -> Seller: ₹${itemTotal.toStringAsFixed(0)}, Delivery: ₹${dCharge.toStringAsFixed(0)}",
  });
  item["stock"] = ((item["stock"] ?? 1) as int) - qty;
});
if (chosenSize.isNotEmpty && item["sizeStockMap"] is Map && (item["sizeStockMap"] as Map).containsKey(chosenSize)) {
  final int oldQ = (item["sizeStockMap"][chosenSize] ?? 1) as int;
  item["sizeStockMap"][chosenSize] = (oldQ - qty) < 0 ? 0 : (oldQ - qty);
}
                                                                      _showCheckout();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }

              // नई लिस्टिंग जोड़ने का फ़ॉर्म (3 अनिवार्य इमेजेस + दुकान नाम/पता + साइज़ + एक्सपायरी डेट)
              void openAddListingSheet() {
                int sheetTab = 0; // 0 = नई लिस्टिंग, 1 = मेरी लिस्टिंग
                String selCat = "👕 क्लोथ्स";
                String selCond = "";
                String selParcel = "small_1kg";
                bool? isReturnable;
                bool allowHomeDelivery = false;
                bool allowDirectPickup = false;
                bool allowCod = false;
                final allClothSizes = ["S", "M", "L", "XL", "XXL", "XXXL", "18", "20", "22", "24", "26", "28", "30", "32", "34", "36", "38", "40"];
                final Map sizeQtyControllers = {};
                final List> colorVariants = []; // [{"name": "काला", "path": "..."}]
                
                // 3 अनिवार्य इमेज स्लॉट (आगे, पीछे, क्लोज़-अप)
                final List slotPaths = ["", "", ""];
                final List slotLive = [false, false, false];
                final slotLabels = [
                  "फ़ोटो 1 (सामने से) *",
                  "फ़ोटो 2 (पीछे / साइड से) *",
                  "फ़ोटो 3 (नज़दीक / ज़ूम डिटेल) *",
                ];

                final titleCtl = TextEditingController();
                final shopNameCtl = TextEditingController(
                  text: (AppState.userProfile["fullName"] ?? "").toString(),
                );
                final locCtl = TextEditingController(
                  text: (AppState.userProfile["deliveryAddress"] ?? "").toString(),
                );
                final sizeCtl = TextEditingController();
                final expiryCtl = TextEditingController();
                final priceCtl = TextEditingController();
                final mrpCtl = TextEditingController();
                final weightCtl = TextEditingController(text: "1");
                final descCtl = TextEditingController();
final stockCtl = TextEditingController(text: "1");
String selBagType = "स्कूल बैग (School Bag)";
final bagSizeCtl = TextEditingController();
final bagQtyCtl = TextEditingController(text: "1");
final colorCtl = TextEditingController();
                
                final r10Ctl = TextEditingController(text: "150");
                final r20Ctl = TextEditingController(text: "250");
                final r30Ctl = TextEditingController(text: "350");
                final r40Ctl = TextEditingController(text: "450");
                final r50Ctl = TextEditingController(text: "550");

                showModalBottomSheet(
                  context: ctx,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (sCtx) => StatefulBuilder(
                    builder: (sCtx2, setSheetState) {
                      final bool strictLiveCamera =
                          selCat.contains("फ़्रूट्स") || selCat.contains("फ़ूड");
                       final bool isClothing = selCat.contains("क्लॉथ") || selCat.toLowerCase().contains("cloth");
final bool isBag = selCat.toLowerCase().contains("bag") || selCat.contains("बैग");
final bool needsExpiry =
    selCat.contains("फ्रूट्स") ||
    selCat.contains("फूड") ||
    selCat.contains("ब्यूटी") ||
    selCat.contains("इलेक्ट्रॉनिक्स");

                      return Padding(
                        padding: EdgeInsets.only(
                          left: 16,
                          right: 16,
                          top: 16,
                          bottom: MediaQuery.of(sCtx2).viewInsets.bottom + 16,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            Row(
  children: [
    Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: sheetTab == 0 ? const Color(0xFF9F2089) : Colors.grey.shade200,
          foregroundColor: sheetTab == 0 ? Colors.white : Colors.black87,
        ),
        onPressed: () => setSheetState(() => sheetTab = 0),
        child: const Text("➕ नई लिस्टिंग", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: sheetTab == 1 ? const Color(0xFF15803D) : Colors.grey.shade200,
          foregroundColor: sheetTab == 1 ? Colors.white : Colors.black87,
        ),
        onPressed: () => setSheetState(() => sheetTab = 1),
        child: const Text("📋 मेरी लिस्टिंग", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    ),
  ],
),
const SizedBox(height: 10),
if (sheetTab == 0) ...[
  const Text(
                                "➕ नया विज्ञापन / प्रोडक्ट लिस्ट करें",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF9F2089)),
                              ),
                              const SizedBox(height: 10),
                              DropdownButtonFormField(
                                value: selCat,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: "कैटेगरी चुनें *",
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: mpCategories
                                    .where((e) => e != "सभी")
                                    .map((c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c, overflow: TextOverflow.ellipsis),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  setSheetState(() {
                                    selCat = v.toString();
                                    if (selCat.contains("फ़्रूट्स") || selCat.contains("फ़ूड")) {
                                      selCond = "NEW";
                                      selParcel = "food_fruit";
                                      for (int k = 0; k < 3; k++) {
                                        if (!slotLive[k]) slotPaths[k] = "";
                                      }
                                    } else if (selCat.contains("व्हीकल")) {
                                      selParcel = "seller_custom";
                                    }
                                  });
                                },
                              ),
                              const SizedBox(height: 8),
                              if (!strictLiveCamera)
                                Row(
                                  children: [
                                    Expanded(
                                      child: ChoiceChip(
                                        label: const Center(child: Text("✨ नया (NEW)")),
                                        selected: selCond == "NEW",
                                        selectedColor: const Color(0xFFDCFCE7),
                                        onSelected: (_) => setSheetState(() => selCond = "NEW"),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ChoiceChip(
                                        label: const Center(child: Text("♻️ पुराना (OLD)")),
                                        selected: selCond == "OLD",
                                        selectedColor: const Color(0xFFFEF3C7),
                                        onSelected: (_) => setSheetState(() => selCond = "OLD"),
                                      ),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField(
                                value: selParcel,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: "सामान का आकार / डिलीवरी श्रेणी *",
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: "food_fruit",
                                    child: Text("🍱 डिशेज़ / फ़्रूट्स (₹10/प्लेट या किलो)", overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "small_1kg",
                                    child: Text("📦 छोटा पार्सल ≤ 1 किलो (₹10 बेस)", overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "box_1sqft",
                                    child: Text("📐 ठोस बॉक्स 1 वर्ग फुट (₹25 बेस)", overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "box_2sqft",
                                    child: Text("📐 बड़ा बॉक्स 2 वर्ग फुट (₹40 बेस)", overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "heavy_kg",
                                    child: Text("⚙️ वजनदार / हार्डवेयर (₹20/किलो)", overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "seller_custom",
                                    child: Text("🛋️ फ़र्नीचर / बड़ा अप्लायंस / व्हीकल (सेलर भाड़ा)", overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                                onChanged: (v) => setSheetState(() => selParcel = v.toString()),
                              ),
                              if (selParcel == "heavy_kg") ...[
                                const SizedBox(height: 8),
                                TextField(
                                  controller: weightCtl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: "अनुमानित वजन (किलो में) *",
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                ),
                              ],
                              if (selParcel == "seller_custom") ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFFB923C)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("🚚 सेलर होम-डिलीवरी भाड़ा स्लैब (₹ में भरें):",
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFC2410C))),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Expanded(child: TextField(controller: r10Ctl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "10 किमी", isDense: true, border: OutlineInputBorder()))),
                                          const SizedBox(width: 6),
                                          Expanded(child: TextField(controller: r20Ctl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "20 किमी", isDense: true, border: OutlineInputBorder()))),
                                          const SizedBox(width: 6),
                                          Expanded(child: TextField(controller: r30Ctl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "30 किमी", isDense: true, border: OutlineInputBorder()))),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Expanded(child: TextField(controller: r40Ctl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "40 किमी", isDense: true, border: OutlineInputBorder()))),
                                          const SizedBox(width: 6),
                                          Expanded(child: TextField(controller: r50Ctl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "50 किमी", isDense: true, border: OutlineInputBorder()))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 10),
                              // 3 अनिवार्य इमेज स्लॉट
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFF9F2089).withOpacity(0.4)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      strictLiveCamera
                                          ? "📸 3 लाइव GPS फ़ोटो अनिवार्य (आगे, पीछे व क्लोज़-अप)"
                                          : "📷 3 असली फ़ोटो अनिवार्य हैं (आगे, पीछे व ज़ूम व्यू) *",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF9F2089),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: List.generate(3, (idx) {
                                        final String p = slotPaths[idx].toString();
                                        return Expanded(
                                          child: Container(
                                            margin: EdgeInsets.only(right: idx < 2 ? 6 : 0),
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(
                                                color: p.isNotEmpty ? const Color(0xFF15803D) : Colors.grey.shade300,
                                              ),
                                            ),
                                            child: Column(
                                              children: [
                                                if (p.isNotEmpty)
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: Image.file(File(p), height: 68, width: double.infinity, fit: BoxFit.cover),
                                                  )
                                                else
                                                  Container(
                                                    height: 68,
                                                    width: double.infinity,
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey.shade100,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: const Icon(Icons.add_a_photo, color: Colors.grey, size: 24),
                                                  ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  slotLabels[idx],
                                                  textAlign: TextAlign.center,
                                                  maxLines: 2,
                                                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600),
                                                ),
                                                const SizedBox(height: 4),
                                                SizedBox(
                                                  width: double.infinity,
                                                  height: 26,
                                                  child: ElevatedButton(
                                                    style: ElevatedButton.styleFrom(
                                                      padding: EdgeInsets.zero,
                                                      backgroundColor: const Color(0xFF15803D),
                                                      foregroundColor: Colors.white,
                                                    ),
                                                    onPressed: () async {
                                                      final img = await ImagePicker().pickImage(
                                                        source: ImageSource.camera,
                                                        imageQuality: 75,
                                                      );
                                                      if (img != null) {
                                                        setSheetState(() {
                                                          slotPaths[idx] = img.path;
                                                          slotLive[idx] = true;
                                                        });
                                                      }
                                                    },
                                                    child: const Text("कैमरा", style: TextStyle(fontSize: 10)),
                                                  ),
                                                ),
                                                if (!strictLiveCamera) ...[
                                                  const SizedBox(height: 3),
                                                  SizedBox(
                                                    width: double.infinity,
                                                    height: 24,
                                                    child: OutlinedButton(
                                                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                                                      onPressed: () async {
                                                        final img = await ImagePicker().pickImage(
                                                          source: ImageSource.gallery,
                                                          imageQuality: 75,
                                                        );
                                                        if (img != null) {
                                                          setSheetState(() {
                                                            slotPaths[idx] = img.path;
                                                            slotLive[idx] = false;
                                                          });
                                                        }
                                                      },
                                                      child: const Text("गैलरी", style: TextStyle(fontSize: 10)),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: titleCtl,
                                decoration: const InputDecoration(
                                  labelText: "प्रोडक्ट / सामान का नाम *",
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),

                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilterChip(
                                      label: const Center(child: Text("🔄 रिटर्नेबल")),
                                      selected: isReturnable == true,
                                      selectedColor: const Color(0xFFDCFCE7),
                                      onSelected: (v) => setSheetState(() => isReturnable = true),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilterChip(
                                      label: const Center(child: Text("🚫 नॉन-रिटर्नेबल")),
                                      selected: isReturnable == false,
                                      selectedColor: const Color(0xFFFEE2E2),
                                      onSelected: (v) => setSheetState(() => isReturnable = false),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilterChip(
                                      label: const Center(child: Text("🛵 होम डिलीवरी")),
                                      selected: allowHomeDelivery,
                                      selectedColor: const Color(0xFFF3E8FF),
                                      onSelected: (v) => setSheetState(() => allowHomeDelivery = v),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilterChip(
                                      label: const Center(child: Text("🤝 डायरेक्ट पिकअप")),
                                      selected: allowDirectPickup,
                                      selectedColor: const Color(0xFFFEF3C7),
                                      onSelected: (v) => setSheetState(() => allowDirectPickup = v),
                                    ),
                                  ),
                                ],
                              ),
                                                          const SizedBox(height: 6),
                              FilterChip(
                                label: Center(
                                  child: Text(
                                    allowCod
                                        ? "💵 कैश ऑन डिलीवरी (COD): अनुमति है ✅"
                                        : "💵 कैश ऑन डिलीवरी (COD) अनुमति दें",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: allowCod ? const Color(0xFF15803D) : Colors.black87,
                                    ),
                                  ),
                                ),
                                selected: allowCod,
                                selectedColor: const Color(0xFFDCFCE7),
                                onSelected: (v) => setSheetState(() => allowCod = v),
                              ),
                              if (isClothing) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("📏 उपलब्ध साइज़ / नंबर पर टिक लगाएं:",
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF9F2089))),
                                      const SizedBox(height: 6),
                                      const Text("Adults (वयस्क साइज़):", style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
Wrap(
  spacing: 6,
  runSpacing: 6,
  children: ["XS", "S", "M", "L", "XL", "XXL", "XXXL", "Free Size"].map((sz) {
    final String key = "Adult $sz";
    final bool isTicked = sizeQtyControllers.containsKey(key);
    return FilterChip(
      label: Text(sz, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
      selected: isTicked,
      selectedColor: const Color(0xFF15803D),
      onSelected: (checked) {
        setSheetState(() {
          if (checked) {
            sizeQtyControllers[key] = TextEditingController(text: "1");
          } else {
            sizeQtyControllers.remove(key);
          }
        });
      },
    );
  }).toList(),
),
const SizedBox(height: 8),
const Text("Kids (बच्चों की साइज़ - 0 से 15 साल):", style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
Wrap(
  spacing: 6,
  runSpacing: 6,
  children: [
    "0-6M", "6-12M", "1-2Y", "2-3Y", "3-4Y", "4-5Y",
    "5-6Y", "6-7Y", "7-8Y", "8-9Y", "9-10Y", "10-11Y",
    "11-12Y", "12-13Y", "13-14Y", "14-15Y"
  ].map((sz) {
    final String key = "Kids $sz";
    final bool isTicked = sizeQtyControllers.containsKey(key);
    return FilterChip(
      label: Text(sz, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
      selected: isTicked,
      selectedColor: const Color(0xFF15803D),
      onSelected: (checked) {
        setSheetState(() {
          if (checked) {
            sizeQtyControllers[key] = TextEditingController(text: "1");
          } else {
            sizeQtyControllers.remove(key);
          }
        });
      },
    );
  }).toList(),
),
   const SizedBox(height: 8),
const Text(
  "पैंट / जीन्स (कमर साइज़):",
  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
),
Wrap(
  spacing: 6,
  runSpacing: 6,
  children: ["28", "30", "32", "34", "36", "38", "40", "42", "44"].map((sz) {
    final String key = "Waist $sz";
    final bool isTicked = sizeQtyControllers.containsKey(key);
    return FilterChip(
      label: Text(sz, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
      selected: isTicked,
      selectedColor: const Color(0xFF15803D),
      onSelected: (checked) {
        setSheetState(() {
          if (checked) {
            sizeQtyControllers[key] = TextEditingController(text: "1");
          } else {
            sizeQtyControllers.remove(key);
          }
        });
      },
    );
  }).toList(),
),
                                      if (sizeQtyControllers.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        const Text("📦 टिक की गई साइज़ के उपलब्ध पीस लिखें:",
                                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.black87)),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: sizeQtyControllers.keys.map((sz) {
                                            return SizedBox(
                                              width: 95,
                                              child: TextField(
                                                controller: sizeQtyControllers[sz],
                                                keyboardType: TextInputType.number,
                                                decoration: InputDecoration(
                                                  labelText: "$sz पीस",
                                                  border: const OutlineInputBorder(),
                                                  isDense: true,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
if (isBag) ...[
  const SizedBox(height: 8),
  Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("🎒 बैग की जानकारी (Bag Details):", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: selBagType,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: "बैग का प्रकार चुनें *",
            border: OutlineInputBorder(),
            isDense: true,
          ),
          items: const [
            "स्कूल बैग (School Bag)",
            "ट्रैवलिंग बैग (Travelling Bag)",
            "लगेज बैग (Luggage Bag)",
            "लेडीज़ पर्स / शोल्डर बैग (Ladies Purse)",
            "हैंड बैग (Hand Bag)",
            "अन्य बैग (Other)",
          ].map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
          onChanged: (v) => setSheetState(() => selBagType = v!),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: bagSizeCtl,
          decoration: const InputDecoration(
            labelText: "बैग की साइज़ (जैसे: 18 x 12 इंच) *",
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: bagQtyCtl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "उपलब्ध क्वांटिटी / स्टॉक *",
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    ),
  ),
],
if (isClothing || isBag) ...[
  const SizedBox(height: 8),
  TextField(
    controller: colorCtl,
    decoration: const InputDecoration(
      labelText: "उपलब्ध कलर / रंग (जैसे: काला, लाल, नीला) *",
      border: OutlineInputBorder(),
      isDense: true,
    ),
  ),
],
                              
if (isClothing || isBag) ...[
  const SizedBox(height: 8),
  const Text(
    "🎨 हर कलर की अलग फ़ोटो जोड़ें (बायर को नीचे कलर चार्ट में दिखेंगी):",
    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF9F2089)),
  ),
  const SizedBox(height: 6),
  Wrap(
    spacing: 8,
    runSpacing: 8,
    children: colorVariants.map((cv) {
      return Chip(
        avatar: (cv["path"] ?? "").isNotEmpty
            ? CircleAvatar(backgroundImage: FileImage(File(cv["path"]!)))
            : null,
        label: Text(cv["name"] ?? "", style: const TextStyle(fontSize: 11)),
        onDeleted: () => setSheetState(() => colorVariants.remove(cv)),
      );
    }).toList(),
  ),
  OutlinedButton.icon(
    icon: const Icon(Icons.add_a_photo, size: 16),
    label: const Text("➕ नया कलर और उसकी फ़ोटो जोड़ें", style: TextStyle(fontSize: 12)),
    onPressed: () {
      final cNameCtl = TextEditingController();
      showDialog(
        context: sCtx2,
        builder: (dCtx) => AlertDialog(
          title: const Text("कलर व उसकी फ़ोटो चुनें", style: TextStyle(fontSize: 14)),
          content: TextField(
            controller: cNameCtl,
            decoration: const InputDecoration(labelText: "कलर का नाम (जैसे: काला, लाल, नेवी ब्लू)"),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text("रद्द करें")),
            ElevatedButton(
              onPressed: () async {
                final cName = cNameCtl.text.trim();
                if (cName.isEmpty) return;
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
                if (picked != null) {
                  setSheetState(() {
                    colorVariants.add({"name": cName, "path": picked.path});
                  });
                }
                Navigator.pop(dCtx);
              },
              child: const Text("फ़ोटो चुनें व जोड़ें"),
            ),
          ],
        ),
      );
    },
  ),
],
 
  // फ़ूड, फ़्रूट्स, ब्यूटी व इलेक्ट्रॉनिक्स में एक्सपायरी / वारंटी डेट
                              if (needsExpiry) ...[
                                const SizedBox(height: 8),
                                TextField(
                                  controller: expiryCtl,
                                  decoration: InputDecoration(
                                                        labelText: selCat.contains("इलेक्ट्रॉनिक्स")
                        ? "Warranty / Manufacturing Date *"
                        : "Expiry Date / Shelf Life *",
                                    isDense: true,
                                  ),
                                ),
                              ],

                              const SizedBox(height: 8),
                              TextField(
                                controller: shopNameCtl,
                                                  decoration: const InputDecoration(
                    labelText: "Shop / Farm / Seller Name *",
                    border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: locCtl,
                                                  decoration: const InputDecoration(
                    labelText: "Full Shop Address / Landmark / Bus-Stop *",
                    border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: priceCtl,
                                      keyboardType: TextInputType.number,
                                     decoration: const InputDecoration(
                        labelText: "Selling Price (₹) *",
                        border: OutlineInputBorder(),
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: mrpCtl,
                                      keyboardType: TextInputType.number,
                                                            decoration: const InputDecoration(
                        labelText: "MRP (Optional)",
                        border: OutlineInputBorder(),
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                             if (!isClothing && !isBag) ...[
  const SizedBox(height: 8),
  TextField(
    controller: stockCtl,
    keyboardType: TextInputType.number,
    decoration: const InputDecoration(
      labelText: "उपलब्ध स्टॉक / कुल पीस (Available Stock) *",
      border: OutlineInputBorder(),
      isDense: true,
    ),
  ),
],
                              
                              const SizedBox(height: 8),
                              TextField(
                                controller: descCtl,
                                maxLines: 2,
                    decoration: const InputDecoration(
                    labelText: "Short Description (Quality / Color / Specs)",
                    border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF9F2089),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () {
                                    final bool hasAll3Images =
                                        slotPaths[0].toString().isNotEmpty &&
                                        slotPaths[1].toString().isNotEmpty &&
                                        slotPaths[2].toString().isNotEmpty;

                                    if (!hasAll3Images) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          backgroundColor: Colors.red,
                                          content: Text("⚠️ कृपया तीनों इमेज (आगे, पीछे व क्लोज़-अप) अनिवार्य रूप से जोड़ें!"),
                                        ),
                                      );
                                      return;
                                    }
                                    if (strictLiveCamera && (!slotLive[0] || !slotLive[1] || !slotLive[2])) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          backgroundColor: Colors.red,
                                          content: Text("⚠️ फ़्रूट्स व फ़ूड के लिए तीनों लाइव GPS कैमरा फ़ोटो अनिवार्य हैं!"),
                                        ),
                                      );
                                      return;
                                    }
                                    if (titleCtl.text.trim().isEmpty ||
                                        priceCtl.text.trim().isEmpty ||
                                        shopNameCtl.text.trim().isEmpty ||
                                        locCtl.text.trim().isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text("⚠️ कृपया नाम, दुकान का नाम, पूरा पता और कीमत भरें"),
                                        ),
                                      );
                                      return;
                                    }
                                    if (!strictLiveCamera && selCond.isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("⚠️ कृपया पहले 'नया (NEW)' या 'पुराना (OLD)' में से एक चुनें")),
  );
  return;
                                    }
                                    if (isClothing && sizeQtyControllers.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("⚠️ कृपया कम से कम एक कपड़े की साइज़ पर टिक लगाएं")),
                                      );
                                      return;
                                    }
                                                                        if (isReturnable == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("⚠️ कृपया 'रिटर्नेबल' या 'नॉन-रिटर्नेबल' में से एक चुनें")),
                                      );
                                      return;
                                                                        }
                                    if (!allowHomeDelivery && !allowDirectPickup) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("⚠️ होम डिलीवरी या डायरेक्ट पिकअप में से कम से कम एक चुनें")),
                                      );
                                      return;
                                    }
                                    final String formattedSizes = sizeQtyControllers.keys
                                        .map((k) => "$k (${sizeQtyControllers[k].text.trim()} पीस)")
                                        .join(", ");
                                    if (needsExpiry && expiryCtl.text.trim().isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("⚠️ कृपया एक्सपायरी / वैधता डेट भरें")),
                                      );
                                      return;
                                    }

                                    final int pr = int.tryParse(priceCtl.text.trim()) ?? 0;
                                    final int mrpVal = int.tryParse(mrpCtl.text.trim()) ?? pr;
                                    final int wtVal = int.tryParse(weightCtl.text.trim()) ?? 1;

                                    setMpState(() {
                                      AppState.marketplaceItems.insert(0, {
                                        "title": titleCtl.text.trim(),
                                        "category": selCat,
                                        "condition": selCond,
                                        "price": pr,
                                        "mrp": mrpVal,
                                        "shopName": shopNameCtl.text.trim(),
                                        "location": locCtl.text.trim(),
                                        "clothSize": formattedSizes,
                                       "bagType": isBag ? selBagType : "",
"bagSize": isBag ? bagSizeCtl.text.trim() : "",
"colors": colorCtl.text.trim(),
"sizeStockMap": isClothing ? sizeQtyControllers.map((k, v) => MapEntry(k, int.tryParse(v.text.trim()) ?? 1)) : {},
"stock": isBag
    ? (int.tryParse(bagQtyCtl.text.trim()) ?? 1)
    : (isClothing
        ? sizeQtyControllers.values.fold<int>(0, (sum, c) => sum + (int.tryParse(c.text.trim()) ?? 0))
        : (int.tryParse(stockCtl.text.trim()) ?? 1)),
                                         "isReturnable": isReturnable,
                                        "allowHomeDelivery": allowHomeDelivery,
                                        "allowDirectPickup": allowDirectPickup,
                                        "allowCod": allowCod,
                                        "expiryDate": expiryCtl.text.trim(),
                                        "parcelType": selParcel,
                                        "weightKg": wtVal,
                                        "sellerDistanceRates": {
                                          "10": int.tryParse(r10Ctl.text.trim()) ?? 150,
                                          "20": int.tryParse(r20Ctl.text.trim()) ?? 250,
                                          "30": int.tryParse(r30Ctl.text.trim()) ?? 350,
                                          "40": int.tryParse(r40Ctl.text.trim()) ?? 450,
                                          "50": int.tryParse(r50Ctl.text.trim()) ?? 550,
                                        },
                                        "seller": shopNameCtl.text.trim(),
                                        "desc": descCtl.text.trim().isEmpty ? "सत्यापित मार्केटप्लेस लिस्टिंग" : descCtl.text.trim(),
                                        "imagePath": slotPaths[0].toString(),
                                        "imagePaths": [
                                          slotPaths[0].toString(),
                                          slotPaths[1].toString(),
                                          slotPaths[2].toString(),
                                        ],
                                        "colorVariants": List>.from(colorVariants),
                                          "isLiveGpsPhoto": slotLive[0] && slotLive[1] && slotLive[2],
                                      });
                                    });
                                    Navigator.pop(sCtx2);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        backgroundColor: Color(0xFF15803D),
                                        content: Text("✅ 3 फ़ोटो और पूरी जानकारी के साथ विज्ञापन लाइव हो गया!"),
                                      ),
                                    );
                                  },
                                                  child: Text(tr("विज्ञापन लाइव करें"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                ),
                              ),
                        ],
if (sheetTab == 1) ...[
  Builder(
    builder: (_) {
      final String mySellerName = (AppState.userProfile["fullName"] ?? "").toString().trim();
      final List myListings = AppState.marketplaceItems.where((it) {
        final String sName = (it["shopName"] ?? it["seller"] ?? "").toString().trim();
        return mySellerName.isEmpty || sName == mySellerName;
      }).toList();

      if (myListings.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              "अभी आपकी कोई लिस्टिंग मौजूद नहीं है।",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }

      return Column(
        children: myListings.map((it) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (it["title"] ?? "").toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "₹${it['price']} • ${it['category']} • स्टॉक: ${it['stock'] ?? 1}",
                    style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                        label: const Text("कीमत/स्टॉक बदलें", style: TextStyle(fontSize: 11.5)),
                        onPressed: () {
                          final pCtl = TextEditingController(text: (it["price"] ?? "").toString());
                          final sCtl = TextEditingController(text: (it["stock"] ?? 1).toString());
                          showDialog(
                            context: sCtx2,
                            builder: (dCtx) => AlertDialog(
                              title: const Text("लिस्टिंग एडिट करें", style: TextStyle(fontSize: 15)),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    controller: pCtl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: "नई कीमत (₹)"),
                                  ),
                                  TextField(
                                    controller: sCtl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: "उपलब्ध स्टॉक"),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text("रद्द करें")),
                                ElevatedButton(
                                  onPressed: () {
                                    setSheetState(() {
                                      it["price"] = int.tryParse(pCtl.text.trim()) ?? it["price"];
                                      it["stock"] = int.tryParse(sCtl.text.trim()) ?? it["stock"];
                                    });
                                    setState(() {});
                                    Navigator.pop(dCtx);
                                  },
                                  child: const Text("सेव करें"),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                        label: const Text("डिलीट", style: TextStyle(fontSize: 11.5, color: Colors.red)),
                        onPressed: () {
                          setSheetState(() {
                            AppState.marketplaceItems.remove(it);
                          });
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    },
  ),
],
                              
],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }

              return Scaffold(
                backgroundColor: const Color(0xFFF4F6F5),
                appBar: AppBar(
                  backgroundColor: const Color(0xFF15803D),
                  foregroundColor: Colors.white,
                  titleSpacing: 0,
                  title: Container(
                    height: 38,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      onChanged: (v) => setMpState(() => mpSearch = v),
                                    decoration: InputDecoration(
                hintText: tr("मार्केटप्लेस में नया या पुराना सामान खोजें..."),
                hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                        prefixIcon: Icon(Icons.search, size: 19, color: Color(0xFF15803D)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 9),
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: Badge(
                        label: Text("${_cartItems.length}"),
                        isLabelVisible: _cartItems.isNotEmpty,
                        child: const Icon(Icons.shopping_cart),
                      ),
                      onPressed: _showCheckout,
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                body: Column(
                  children: [
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      child: SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                                          children: mpCategories.map((c) {
                  final bool sel = mpCat == c;
                  return Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: ChoiceChip(
                      label: Text(
  c,
  style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: sel ? Colors.white : Colors.black87,
                        ),
                      ),
                      selected: sel,
                      selectedColor: const Color(0xFF1B5E20),
                      backgroundColor: const Color(0xFFF1F8E9),
                      onSelected: (_) => setMpState(() => mpCat = c),
                    ),
                  );
                }).toList(),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF9F2089),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.add_circle_outline, size: 17),
                              label: Text(tr("लिस्टिंग"), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                              onPressed: openAddListingSheet,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: mpCondition == "NEW" ? const Color(0xFF15803D) : Colors.white,
                                foregroundColor: mpCondition == "NEW" ? Colors.white : const Color(0xFF15803D),
                                side: const BorderSide(color: Color(0xFF15803D), width: 1.4),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                setMpState(() {
                                  mpCondition = (mpCondition == "NEW") ? "ALL" : "NEW";
                                });
                              },
                              child: Text("✨ ${tr("न्यू")}", style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: mpCondition == "OLD" ? const Color(0xFFB45309) : Colors.white,
                                foregroundColor: mpCondition == "OLD" ? Colors.white : const Color(0xFFB45309),
                                side: const BorderSide(color: Color(0xFFB45309), width: 1.4),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                setMpState(() {
                                  mpCondition = (mpCondition == "OLD") ? "ALL" : "OLD";
                                });
                              },
                              child: Text("♻️ ${tr("ओल्ड")}", style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                            ),
                          ),
            ],
          ),
          ),
                    if (AppState.marketplaceItems.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        child: Text(
              tr("🔥 लेटेस्ट लाइव विज्ञापन (सीधे मार्केटप्लेस से)"),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
            ),
          ),
          SizedBox(
            height: 122,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: AppState.marketplaceItems.length > 8 ? 8 : AppState.marketplaceItems.length,
              itemBuilder: (_, idx) {
                final liveItem = AppState.marketplaceItems[idx];
                return GestureDetector(
                  onTap: () => openFullAdSheet(liveItem),
                  child: Container(
                    width: 245,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA5D6A7), width: 1.2),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 82,
                            height: 96,
                            child: buildAdImage(liveItem, height: 96),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  "LIVE विज्ञापन",
                                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (liveItem["title"] ?? "").toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "₹${liveItem['price'] ?? 0}",
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFFEF6C00)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "📍 ${(liveItem['location'] ?? liveItem['category'] ?? '').toString()}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        Expanded(
          child: filteredItems.isEmpty
              ? const Center(
                              child: Text(
                                "इस फ़िल्टर में अभी कोई विज्ञापन उपलब्ध नहीं है",
                                style: TextStyle(color: Colors.grey, fontSize: 14),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(10),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.68,
                              ),
                              itemCount: filteredItems.length,
                              itemBuilder: (_, i) {
                                final item = filteredItems[i];
                                final bool isNew = item["condition"] == "NEW";
                                final bool isSellerCustom = item["parcelType"] == "seller_custom";

                                return GestureDetector(
                                  onTap: () => openFullAdSheet(item),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                              child: buildAdImage(item, height: 145),
                                            ),
                                            Positioned(
                                              top: 8,
                                              left: 8,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withOpacity(0.92),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  isNew ? "New" : "Old",
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: isNew ? const Color(0xFF15803D) : const Color(0xFFB45309),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (item["isLiveGpsPhoto"] == true)
                                              Positioned(
                                                bottom: 6,
                                                right: 6,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black.withOpacity(0.65),
                                                    borderRadius: BorderRadius.circular(5),
                                                  ),
                                                  child: const Text(
                                                    "GPS",
                                                    style: TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item["title"].toString(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                                              ),
                                              const SizedBox(height: 3),
                                              Row(
                                                children: [
                                                  if ((item["mrp"] ?? 0) > (item["price"] ?? 0)) ...[
                                                    Text(
                                                      "₹${item['mrp']}",
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.grey,
                                                        decoration: TextDecoration.lineThrough,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 5),
                                                  ],
                                                  Text(
                                                    "₹${item['price']}",
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                isSellerCustom ? "🤝 सेलर विज़िट / होम डिलीवरी" : "🛵 होम डिलीवरी उपलब्ध",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: isSellerCustom ? const Color(0xFFB45309) : const Color(0xFF9F2089),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
        }
                                            
  String _homeEggSub = "सभी";
  int _calcGeoTierScore(Map item) {
    final p = AppState.userProfile;
    final userCity = (p["city"] ?? "").toString().trim().toLowerCase();
    final userAddr = (p["deliveryAddress"] ?? "").toString().trim().toLowerCase();
    final itemLoc = "${item['farmAddress'] ?? ''} ${item['location'] ?? ''} ${item['farm'] ?? ''} ${item['shopName'] ?? ''}".toLowerCase();

    double km = 999.0;
    final rawDist = (item["dist"] ?? "").toString().replaceAll(RegExp(r'[^0-9.]'), '');
    final parsedDist = double.tryParse(rawDist);
    if (parsedDist != null && parsedDist > 0) km = parsedDist;

    final gpsStr = (item["gps"] ?? "").toString();
    final nums = RegExp(r'[0-9]+\.[0-9]+').allMatches(gpsStr).map((m) => double.tryParse(m.group(0)!) ?? 0.0).toList();
    final uLat = double.tryParse((p["userLat"] ?? "").toString());
    final uLng = double.tryParse((p["userLng"] ?? "").toString());
    if (nums.length >= 2 && uLat != null && uLng != null) {
      km = Geolocator.distanceBetween(uLat, uLng, nums[0], nums[1]) / 1000.0;
    }

    if ((userCity.isNotEmpty && itemLoc.contains(userCity)) ||
        (userAddr.isNotEmpty && userAddr.length >= 4 && itemLoc.contains(userAddr)) ||
        km <= 50.0) {
      return 100 + (km < 500 ? km.round() : 25);
    }

    const neighborGroups = [
      ["akola", "अकोला", "washim", "वाशिम", "buldhana", "बुलढाणा", "amravati", "अमरावती", "hingoli", "हिंगोली", "yavatmal", "यवतमाल"],
      ["nagpur", "नागपुर", "wardha", "वर्धा", "bhandara", "भंडारा", "gondia", "गोंदिया", "chandrapur", "चंद्रपुर"],
      ["pune", "पुणे", "satara", "सातारा", "ahmednagar", "अहमदनगर", "solapur", "सोलापुर", "raigad", "रायगड"],
      ["nashik", "नाशिक", "dhule", "धुळे", "jalgaon", "जळगाव", "aurangabad", "औरंगाबाद", "chhatrapati sambhajinagar"],
    ];
    if (userCity.isNotEmpty) {
      for (final grp in neighborGroups) {
        final userInGrp = grp.any((c) => userCity.contains(c) || c.contains(userCity));
        final itemInGrp = grp.any((c) => itemLoc.contains(c));
        if (userInGrp && itemInGrp) return 200 + (km < 500 ? km.round() : 80);
      }
    }
    if (km <= 150.0) {
      return 200 + km.round();
    }

    return 300 + (km < 900 ? km.round() : 250);
  }
  
Widget _buildEcommerceHomeBody({List? customList, bool hideTopRoleBar = false}) {
  final liveAds = globalAllProducts.where((p) => ((p['availableQty'] as int?) ?? 1) > 0).toList();
  liveAds.sort((a, b) => _calcGeoTierScore(a).compareTo(_calcGeoTierScore(b)));

  final baseItems = customList ?? liveAds;
  final gridItems = baseItems.where((p) {
    final title = (p['item'] ?? '').toString().toLowerCase();
    final cat = (p['cat'] ?? '').toString();
    final sub = (p['sub'] ?? '').toString();
    final matchSearch = _homeSearchQuery.trim().isEmpty || title.contains(_homeSearchQuery.trim().toLowerCase()) || cat.toLowerCase().contains(_homeSearchQuery.trim().toLowerCase());
    bool matchCat = _homeCatFilter == "सभी" || cat == _homeCatFilter || title.contains(_homeCatFilter);
    if (matchCat && _homeCatFilter == "अंडे" && _homeEggSub != "सभी") {
      matchCat = sub.contains(_homeEggSub) || title.contains(_homeEggSub);
    }
    return matchSearch && matchCat;
  }).toList();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!hideTopRoleBar) ...[
        // Flipkart स्टाइल 3 टॉप प्रोफ़ाइल/रोल बटन
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _selectedRoleMode = "buyer";
                  _bottomTabIdx = 0;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                  decoration: BoxDecoration(
                    color: _selectedRoleMode == "buyer" ? const Color(0xFFFACC15) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag, size: 15, color: Color(0xFF1E3A8A)),
                      SizedBox(width: 4),
                      Flexible(child: Text(tr("ग्राहक"), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _selectedRoleMode = "seller";
                  _bottomTabIdx = 7;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                  decoration: BoxDecoration(
                    color: _selectedRoleMode == "seller" ? const Color(0xFFFEF3C7) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.agriculture, size: 15, color: Color(0xFFB45309)),
                      SizedBox(width: 4),
                      Flexible(child: Text(tr("किसान"), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _selectedRoleMode = "commuter";
                  _bottomTabIdx = 8;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                  decoration: BoxDecoration(
                    color: _selectedRoleMode == "commuter" ? const Color(0xFFEDE9FE) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.delivery_dining, size: 15, color: Color(0xFF6B21A8)),
                      SizedBox(width: 4),
                      Flexible(child: Text(tr("कम्यूटर"), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        // Flipkart स्टाइल सर्च बार
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF15803D), width: 1.2),
          ),
          child: TextField(
            onChanged: (v) => setState(() => _homeSearchQuery = v),
            decoration: InputDecoration(
  hintText: tr("अंडे, देसी चिकन, कड़कनाथ, बर्ड्स खोजें..."),
  hintStyle: const TextStyle(fontSize: 11.5, color: Colors.grey),
              prefixIcon: Icon(Icons.search, size: 18, color: Color(0xFF15803D)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 9),
            ),
          ),
        ),
        const SizedBox(height: 6),
        // ओरिजिनल रंगीन गोल कैटेगरी आइकन (छोटे कॉम्पैक्ट साइज़ + '...' टेक्स्ट में)
        SizedBox(
          height: 62,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _homeCatFilter = "सभी";
                  _homeEggSub = "सभी";
                }),
                child: Container(
                  width: 56,
                  margin: const EdgeInsets.only(right: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _homeCatFilter == "सभी" ? const Color(0xFF15803D) : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: _homeCatFilter == "सभी" ? const Color(0xFF15803D) : Colors.grey.shade300),
                        ),
                        child: Icon(Icons.apps, size: 18, color: _homeCatFilter == "सभी" ? Colors.white : const Color(0xFF15803D)),
                      ),
                      const SizedBox(height: 3),
                      Text(tr("सभी"), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: _homeCatFilter == "सभी" ? FontWeight.bold : FontWeight.normal)),
                    ],
                  ),
                ),
              ),
              ..._mainCategories.map((cat) {
                final name = cat["name"].toString();
                final isSel = _homeCatFilter == name;
                return GestureDetector(
                  onTap: () => setState(() {
                    _homeCatFilter = name;
                    _homeEggSub = "सभी";
                  }),
                  child: Container(
                    width: 58,
                    margin: const EdgeInsets.only(right: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isSel ? const Color(0xFF15803D) : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: isSel ? const Color(0xFF15803D) : Colors.grey.shade300),
                          ),
                          child: Center(
                            child: Transform.scale(
                              scale: 0.72,
                              child: getItemIcon(name == "कड़कनाथ" ? "कड़कनाथ ब्लैक लाइव" : name),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(tr(name), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        if (_homeCatFilter == "अंडे") ...[
          const SizedBox(height: 4),
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _eggSubCategories.map((sub) {
                final isSubSel = _homeEggSub == sub;
                return GestureDetector(
                  onTap: () => setState(() => _homeEggSub = sub),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSubSel ? const Color(0xFFFEF3C7) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isSubSel ? const Color(0xFFF59E0B) : Colors.grey.shade300),
                    ),
                    child: Text(tr(sub), style: TextStyle(fontSize: 10.5, fontWeight: isSubSel ? FontWeight.bold : FontWeight.normal, color: isSubSel ? const Color(0xFF15803D) : Colors.black87)),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 8),
      ],
        if (liveAds.isNotEmpty) ...[
          Text(tr("🔥 लेटेस्ट लाइव विज्ञापन (सीधे फार्म से)"), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
          const SizedBox(height: 8),
          SizedBox(
  height: 148,
  child: ListView.builder(
    scrollDirection: Axis.horizontal,
    itemCount: liveAds.length > 6 ? 6 : liveAds.length,
    itemBuilder: (ctx, i) {
      final ad = liveAds[liveAds.length - 1 - i];
      final isEgg = ad["unitType"] == "Crate" || (ad["item"] as String).contains("अंडे");
      final price = (ad["price"] as double?) ?? 0.0;
      final stock = ad["availableQty"] ?? ad["qty"] ?? (isEgg ? 50 : 100);
      final List gallery = (ad["gallery"] is List) ? ad["gallery"] : [ad["image"] ?? ""];
      return GestureDetector(
        onTap: () => _showProductDetails(ad),
        child: Container(
          width: 278,
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBBF7D0), width: 1.3),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
          ),
          child: Row(
            children: [
              buildProductThumbnail(
                ad["item"].toString(),
                imagePath: gallery.isNotEmpty ? gallery.first : "",
                gpsStamp: ad["gps"]?.toString(),
                width: 122,
                height: 128,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(6)),
                      child: const Text("LIVE विज्ञापन", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                    ),
                    const SizedBox(height: 4),
                    Text(tr(ad["item"].toString()), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text("₹${price.toStringAsFixed(0)} / ${isEgg ? 'Crate' : 'Bird'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFB45309))),
                    Text("स्टॉक: $stock ${isEgg ? 'Crate' : 'Bird'}", style: const TextStyle(fontSize: 10.5, color: Color(0xFF15803D), fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  ),
),
                      
          const SizedBox(height: 14),
        ],
        Text("🛒 ${tr("सभी उपलब्ध उत्पाद (टैप कर सीधे खरीदें)")}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gridItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (ctx, i) {
            final item = gridItems[i];
            final isEgg = item["unitType"] == "Crate" || (item["item"] as String).contains("अंडे");
            final price = (item["price"] as double?) ?? 0.0;
            final stock = item["availableQty"] ?? item["qty"] ?? (isEgg ? 50 : 100);
            final List gallery = (item["gallery"] is List) ? item["gallery"] : [item["image"] ?? ""];
            return GestureDetector(
              onTap: () => _showProductDetails(item),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: buildProductThumbnail(item["item"].toString(), imagePath: gallery.isNotEmpty ? gallery.first : "", gpsStamp: item["gps"]?.toString(), width: 135, height: 95),
                    ),
                    const SizedBox(height: 6),
                    Text(tr(item["item"].toString()), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text("₹${price.toStringAsFixed(0)} / ${isEgg ? 'Crate' : 'Bird'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFB45309))),
                    Text("स्टॉक: $stock ${isEgg ? 'Crate' : 'Bird'}", style: const TextStyle(fontSize: 10.5, color: Color(0xFF15803D), fontWeight: FontWeight.bold)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 30,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white, padding: EdgeInsets.zero),
                        onPressed: () => _addToCartWithQty(item),
                        child: Text(tr("खरीदें"), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWalletTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF15803D), Color(0xFF166534)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("💰 ${tr("ऐप वॉलेट")}", style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 6),
              Text("₹${AppState.buyerWallet.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text("शेयरिंग ऑटो व समय पर पिकअप से हुई आपकी सीधा बचत", style: TextStyle(color: Colors.white70, fontSize: 11.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text("🛡️ ${tr("आवर पॉलिसी")}", style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
        SizedBox(height: 12),
        Card(child: ListTile(leading: Icon(Icons.verified_user, color: Color(0xFF15803D)), title: Text("100% Cash-Free UPI सुरक्षा"), subtitle: Text("डिलीवरी के समय माल देखने के बाद सीधे किसान के बैंक QR पर UPI भुगतान करें।"))),
        Card(child: ListTile(leading: Icon(Icons.groups, color: Color(0xFF15803D)), title: Text("शेयरिंग ऑटो भाड़ा बचत नीति"), subtitle: Text("एक ही वाहन में 2 या अधिक ऑर्डर जुड़ने पर 1-तरफ़ा व शेयरिंग बचत स्वतः ग्राहक वॉलेट में रिफंड होती है।"))),
        Card(child: ListTile(leading: Icon(Icons.location_on, color: Color(0xFF15803D)), title: Text("मुख्य पॉइंट पिकअप व OTP नियम"), subtitle: Text("तय तारीख व पॉइंट पर माल प्राप्त करें। किसान द्वारा पेमेंट पुष्टि के बाद 4-अंकों का OTP अनलॉक होगा।"))),
      ],
    );
  }

    Widget _buildProfileTab() {
    final p = AppState.userProfile;
    final String uid = "AE-${widget.phone.length >= 4 ? widget.phone.substring(widget.phone.length - 4) : '1001'}";
    p["userId"] = uid;

    String profileRole = p["activeProfileTab"] ?? _selectedRoleMode;

    final nameCtl = TextEditingController(text: p["fullName"] ?? "");
    final shopCtl = TextEditingController(text: p["shopOrFarmName"] ?? "");
    final emailCtl = TextEditingController(text: p["email"] ?? "");
    final cityCtl = TextEditingController(text: p["cityOrTaluka"] ?? "");
    final pinCtl = TextEditingController(text: p["pincode"] ?? "");
    final stopCtl = TextEditingController(text: p["nearestBusStop"] ?? "");
    final idLast4Ctl = TextEditingController(text: p["optionalIdLast4"] ?? "");
    final routeCtl = TextEditingController(text: p["dailyRoute"] ?? "");
    final vehNoCtl = TextEditingController(text: p["commuterVehicleNo"] ?? "");
    final bankHolderCtl = TextEditingController(text: p["bankHolder"] ?? "");
    final bankAccCtl = TextEditingController(text: p["bankAccount"] ?? "");
    final bankIfscCtl = TextEditingController(text: p["bankIfsc"] ?? "");
    final upiCtl = TextEditingController(text: p["upiId"] ?? "");

    final adminUpiCtl = TextEditingController(text: AppState.adminUpi);
    final adminBankCtl = TextEditingController(text: AppState.adminBank);

    String selArea = p["areaType"] ?? "गाँव (Village)";
    String selTravel = p["travelMode"] ?? "two_wheeler";
    String selHandover = p["marketplaceHandover"] ?? "bus_stop";
    bool canReturnLoad = p["canCarryReturnLoad"] ?? true;
    bool showAdminBox = false;
    bool isEditing = (p["isSaved"] != true);

    return StatefulBuilder(
      builder: (ctx, setPState) {
        final String activeUpi = upiCtl.text.trim();
        final bool hasValidUpi = activeUpi.contains("@") &&
            !activeUpi.toLowerCase().contains("andaexpress") &&
            !activeUpi.toLowerCase().contains("admin");
        final String? photoPath = p["photoPath"];

        Widget roleSwitchBtn(String key, String label, IconData icon) {
          final bool active = profileRole == key;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setPState(() {
                  profileRole = key;
                  p["activeProfileTab"] = key;
                });
                setState(() {
                  _selectedRoleMode = key;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFF15803D) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: active ? const Color(0xFF15803D) : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(icon, size: 18, color: active ? Colors.white : Colors.black87),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: active ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // 1. Top 3 Role Switch Buttons
            Row(
              children: [
                roleSwitchBtn("buyer", tr("ग्राहक"), Icons.shopping_bag_outlined),
const SizedBox(width: 6),
roleSwitchBtn("seller", tr("किसान / सेलर"), Icons.storefront),
const SizedBox(width: 6),
roleSwitchBtn("commuter", tr("कम्यूटर"), Icons.delivery_dining),
              ],
            ),

            const SizedBox(height: 10),

            // 2. Identity Header Card with Lock Status & Edit Button
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: !isEditing
                              ? null
                              : () async {
                                  final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
                                  if (picked != null) {
                                    setPState(() {
                                      p["photoPath"] = picked.path;
                                    });
                                  }
                                },
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFF15803D),
                                backgroundImage: (photoPath != null && photoPath.isNotEmpty)
                                    ? FileImage(File(photoPath))
                                    : null,
                                child: (photoPath == null || photoPath.isEmpty)
                                    ? const Icon(Icons.person, color: Colors.white, size: 30)
                                    : null,
                              ),
                              if (isEditing)
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF9F2089),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_alt, size: 12, color: Colors.white),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nameCtl.text.trim().isEmpty ? "अंडा एक्सप्रेस सदस्य/Anda Exp Member" : nameCtl.text.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "मोबाइल: ${widget.phone} | ID: $uid",
                                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: !isEditing ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  !isEditing
                                      ? "🔒 प्रोफ़ाइल सेव व लॉक है (एडिट करने के लिए नीचे बटन दबाएं)"
                                      : "✏️ एडिट मोड चालू है — विवरण भरकर सेव करें",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: !isEditing ? const Color(0xFF15803D) : const Color(0xFFB45309),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: "Admin Settings",
                          icon: Icon(Icons.admin_panel_settings,
                              color: showAdminBox ? const Color(0xFF9F2089) : Colors.grey),
                          onPressed: () => setPState(() => showAdminBox = !showAdminBox),
                        ),
                      ],
                    ),
                    if (!isEditing) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF9F2089),
                            side: const BorderSide(color: Color(0xFF9F2089), width: 1.4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text("प्रोफ़ाइल एडिट करें (Edit Profile)",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          onPressed: () {
                            setPState(() {
                              isEditing = true;
                              p["isSaved"] = false;
                            });
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Optional Admin Control Box
            if (showAdminBox) ...[
              const SizedBox(height: 8),
              Card(
                color: const Color(0xFFF3E8FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFF9F2089)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("🛡️ Admin Platform Scanner & Bank (Anda Express)",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF9F2089))),
                      const SizedBox(height: 8),
                      TextField(
                        controller: adminUpiCtl,
                        decoration: const InputDecoration(labelText: "आधिकारिक प्लेटफ़ॉर्म UPI ID", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: adminBankCtl,
                        decoration: const InputDecoration(labelText: "आधिकारिक बैंक विवरण", border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white),
                          onPressed: () {
                            setState(() {
                              AppState.adminUpi = adminUpiCtl.text.trim();
                              AppState.adminBank = adminBankCtl.text.trim();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("✅ एडमिन स्कैनर व बैंक अपडेट हो गया!")),
                            );
                          },
                          child: const Text("एडमिन सेटिंग सेव करें"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Locked / Editable Form Wrapper
            AbsorbPointer(
              absorbing: !isEditing,
              child: Opacity(
                opacity: isEditing ? 1.0 : 0.72,
                child: Column(
                  children: [
                    // 3. Common Identity & Location Section
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr("1. व्यक्तिगत व लोकेशन विवरण"),
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF15803D))),
                            const SizedBox(height: 10),
                            TextField(
                              controller: nameCtl,
                              enabled: isEditing,
                              decoration: const InputDecoration(labelText: "Full Name (As per Bank Account) *", border: OutlineInputBorder(), isDense: true),
                            ),
                            if (profileRole == "seller") ...[
                              const SizedBox(height: 8),
                              TextField(
                                controller: shopCtl,
                                enabled: isEditing,
                                decoration: const InputDecoration(labelText: "Farm / Shop / Seller Name *", border: OutlineInputBorder(), isDense: true),
                              ),
                            ],
                            const SizedBox(height: 8),
                            TextField(
                              controller: emailCtl,
                              enabled: isEditing,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(labelText: "Email ID (For Receipts & Alerts)", border: OutlineInputBorder(), isDense: true),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: selArea,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: "Area Type", border: OutlineInputBorder(), isDense: true),
                              items: const [
                                DropdownMenuItem(value: "गाँव (Village)", child: Text("गाँव (Village)", overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: "शहर (City)", child: Text("शहर (City)", overflow: TextOverflow.ellipsis)),
                              ],
                              onChanged: isEditing ? (v) => setPState(() => selArea = v!) : null,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: cityCtl,
                                    enabled: isEditing,
                                    decoration: const InputDecoration(labelText: "Nearest City / Taluka *", border: OutlineInputBorder(), isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: pinCtl,
                                    enabled: isEditing,
                                    keyboardType: TextInputType.number,
                                    maxLength: 6,
                                    decoration: const InputDecoration(labelText: "Pincode (6-digit) *", counterText: "", border: OutlineInputBorder(), isDense: true),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: stopCtl,
                              enabled: isEditing,
                              decoration: InputDecoration(
                                labelText: profileRole == "buyer"
    ? "Delivery Address / Nearest Bus Stop *"
    : "Nearest Bus Stand / Main Pickup Point *",
                                border: const OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            if (profileRole != "buyer") ...[
                              const SizedBox(height: 8),
                              TextField(
                                controller: idLast4Ctl,
                                enabled: isEditing,
                                keyboardType: TextInputType.number,
                                maxLength: 4,
                                decoration: const InputDecoration(
                                  labelText: "Govt ID Verification - Last 4 Digits (Optional)",
                                  counterText: "",
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // 4A. Seller Specific Section
                    if (profileRole == "seller") ...[
                      const SizedBox(height: 10),
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("2. विक्रेता व मार्केटप्लेस हैंडओवर सेटिंग",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF9F2089))),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: selHandover,
                                isExpanded: true,
                                decoration: const InputDecoration(labelText: "सामान हैंडओवर प्राथमिकता", border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(
                                    value: "bus_stop",
                      child: Text("🚏 नज़दीकी बस स्टॉप पर दे सकता हूँ (किफ़ायती)", style: TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "doorstep",
                                    child: Text("🏠 मेरी दुकान/घर से आकर पिकअप करना होगा", style: TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                                onChanged: isEditing ? (v) => setPState(() => selHandover = v!) : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // 4B. Commuter Specific Section
                    if (profileRole == "commuter") ...[
                      const SizedBox(height: 10),
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("2. कम्यूटर यात्रा साधन व रूट विवरण",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF9F2089))),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: selTravel,
                                isExpanded: true,
                                decoration: const InputDecoration(labelText: "यात्रा का साधन (Travel Mode) *", border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(
                                    value: "two_wheeler",
                                    child: Text("🏍️ खुद की टू-व्हीलर (डोर-टू-डोर पिकअप)", style: TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "four_wheeler",
                                    child: Text("🚗 फ़ोर-व्हीलर / पिकअप (भारी सामान)", style: TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "bus",
                                    child: Text("🚌 बस यात्रा (बस स्टॉप टू बस स्टॉप)", style: TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                  ),
                                  DropdownMenuItem(
                                    value: "train",
                                    child: Text("🚆 ट्रेन / शेयरिंग ऑटो (स्टेशन / स्टैंड)", style: TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                                onChanged: isEditing ? (v) => setPState(() => selTravel = v!) : null,
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: vehNoCtl,
                                enabled: isEditing,
                                textCapitalization: TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: "Vehicle Number / License Number (If applicable)",
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: routeCtl,
                                enabled: isEditing,
                                decoration: const InputDecoration(
                                  labelText: "Daily Travel Route (e.g., Village A -> City B)",
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                activeColor: const Color(0xFF15803D),
                                title: const Text("वापसी में शहर से गाँव का सामान ला सकते हैं",
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                value: canReturnLoad,
                                onChanged: isEditing ? (v) => setPState(() => canReturnLoad = v) : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),

                    // 5. Payment, Bank & Auto-Generated Secure QR Scanner
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
  profileRole == "buyer"
      ? tr("2. रिफंड व वॉलेट निकासी (UPI / बैंक)")
      : tr("2. पेमेंट प्राप्ति, बैंक व सुरक्षित QR स्कैनर"),
  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF15803D)),
),
                            const SizedBox(height: 4),
                            const Text("🛡️ सुरक्षा: UPI ID डालने पर ऐप स्वयं सत्यापित QR स्कैनर बनाएगा।",
                                style: TextStyle(fontSize: 11, color: Colors.black54)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: upiCtl,
                              enabled: isEditing,
                              onChanged: (_) => setPState(() {}),
                              decoration: const InputDecoration(
                                labelText: "Your UPI ID (e.g., 9876543210@upi) *",
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: bankHolderCtl,
                              enabled: isEditing,
                              decoration: const InputDecoration(labelText: "Bank Account Holder Name", border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: bankAccCtl,
                                    enabled: isEditing,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: "Bank Account Number", border: OutlineInputBorder()),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: bankIfscCtl,
                                    enabled: isEditing,
                                    textCapitalization: TextCapitalization.characters,
                                    decoration: const InputDecoration(labelText: "IFSC कोड", border: OutlineInputBorder(), isDense: true),
                                  ),
                                ),
                              ],
                            ),
                            if (hasValidUpi) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFF16A34A)),
                                ),
                                child: Column(
                                  children: [
                                    const Text("✅ आपका ऑटो-जनरेटेड सत्यापित UPI स्कैनर",
                                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                    const SizedBox(height: 4),
                                    const Icon(Icons.qr_code_2, size: 95, color: Colors.black87),
                                    Text("ID: $uid  |  UPI: $activeUpi",
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Save OR Edit Action Button at Bottom
            SizedBox(
              width: double.infinity,
              height: 46,
              child: isEditing
                  ? ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9F2089),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.verified_user),
                      label: Text(tr("प्रोफ़ाइल सेव करें"), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        final u = upiCtl.text.trim().toLowerCase();
                        if (u.contains("andaexpress") || u.contains("admin")) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.red,
                              content: Text("⚠️ सुरक्षा चेतावनी: कंपनी नाम वाली UPI ID मान्य नहीं है!"),
                            ),
                          );
                          return;
                        }
                        setState(() {
                          p["activeProfileTab"] = profileRole;
                          p["fullName"] = nameCtl.text.trim();
                          p["shopOrFarmName"] = shopCtl.text.trim();
                          p["email"] = emailCtl.text.trim();
                          p["areaType"] = selArea;
                          p["cityOrTaluka"] = cityCtl.text.trim();
                          p["pincode"] = pinCtl.text.trim();
                          p["nearestBusStop"] = stopCtl.text.trim();
                          p["optionalIdLast4"] = idLast4Ctl.text.trim();
                          p["travelMode"] = selTravel;
                          p["commuterVehicleNo"] = vehNoCtl.text.trim();
                          p["dailyRoute"] = routeCtl.text.trim();
                          p["canCarryReturnLoad"] = canReturnLoad;
                          p["marketplaceHandover"] = selHandover;
                          p["bankHolder"] = bankHolderCtl.text.trim();
                          p["bankAccount"] = bankAccCtl.text.trim();
                          p["bankIfsc"] = bankIfscCtl.text.trim().toUpperCase();
                          p["upiId"] = upiCtl.text.trim();
                          p["isVerified"] = nameCtl.text.trim().isNotEmpty &&
                              pinCtl.text.trim().length == 6 &&
                              upiCtl.text.trim().contains("@");
                          p["isSaved"] = true;
                        });
                        setPState(() {
                          isEditing = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFF15803D),
                            content: Text("🔒 प्रोफ़ाइल सेव व लॉक हो गई! बदलाव के लिए 'प्रोफ़ाइल एडिट करें' दबाएं।"),
                          ),
                        );
                      },
                    )
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.edit),
                      label: Text(tr("प्रोफ़ाइल एडिट करें (Edit Profile)"),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        setPState(() {
                          isEditing = true;
                          p["isSaved"] = false;
                        });
                      },
                    ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
    }
                      
@override
Widget build(BuildContext context) {
  if (widget.role == "seller" && _bottomTabIdx == 0 && _selectedRoleMode == "buyer") {
    _selectedRoleMode = "seller";
    _bottomTabIdx = 7;
  }
  if (widget.role == "commuter" && _bottomTabIdx == 0 && _selectedRoleMode == "buyer") {
    _selectedRoleMode = "commuter";
    _bottomTabIdx = 8;
  }

          String heading = tr("अंडा एक्सप्रेस (Anda Express)");
    if (_bottomTabIdx == 2) heading = tr("👤 माय प्रोफाइल");
    if (_bottomTabIdx == 3) heading = _selectedRoleMode == "seller" ? tr("📦 किसान के ऑर्डर") : (_selectedRoleMode == "commuter" ? tr("🛵 कम्यूटर डिलीवरी") : tr("🧾 मेरे ऑर्डर"));
    if (_bottomTabIdx == 4) heading = tr("💰 ऐप वॉलेट");
    if (_bottomTabIdx == 5) heading = tr("📜 आवर पॉलिसी");
    if (_bottomTabIdx == 7) heading = tr("किसान डैशबोर्ड");
    if (_bottomTabIdx == 8) heading = tr("कम्यूटर डिलीवरी");

    Widget activeBody;
    if (_bottomTabIdx == 2) {
      activeBody = _buildProfileTab();
    } else if (_bottomTabIdx == 4) {
      activeBody = _buildWalletTab();
    } else if (_bottomTabIdx == 5) {
      activeBody = _buildPolicyTab();
    } else if (_bottomTabIdx == 3) {
      if (_selectedRoleMode == "seller") {
        activeBody = _buildSeller();
      } else if (_selectedRoleMode == "commuter") {
        activeBody = _buildCommuter();
      } else {
        final myOrders = AppState.orders.toList();
        activeBody = myOrders.isEmpty
            ? Center(child: Text(tr("आपके अभी कोई ऑर्डर नहीं हैं"), style: const TextStyle(color: Colors.grey, fontSize: 15)))
            : ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: myOrders.length,
                itemBuilder: (ctx, index) {
                  final ord = myOrders[myOrders.length - 1 - index];
                  final String st = (ord["status"] ?? "booked").toString();
                  final String mode = (ord["mode"] ?? "").toString();
                  final String dMode = (ord["dispatchMode"] ?? "").toString();
                  final String cPickupLoc = (ord["commuterPickupLoc"] ?? "").toString().trim();
final String rawDropAddr = (ord["dropAddress"] ?? "").toString();
final String dropAddr = cPickupLoc.isNotEmpty ? cPickupLoc : rawDropAddr;
                  final bool isSelf = (mode == "pickup" ||
                      mode == "self" ||
                      dMode == "farm_pickup" ||
                      dMode == "farmer_self" ||
                      dropAddr.contains("फार्म पिकअप"));
                  final bool otpUnlocked = st == "delivered" || ord["farmerPaymentVerified"] == true;
                  final String otpCode = (ord["deliveryCode"] ?? ord["otp"] ?? "----").toString();
                  final String prodName = (ord["product"] ?? ord["item"] ?? "अंडा एक्सप्रेस ऑर्डर").toString();
                  final String ordId = (ord["id"] ?? "").toString();
                  final num amt = (ord["codToFarmer"] is num)
                      ? ord["codToFarmer"]
                      : ((ord["goodsTotal"] is num) ? ord["goodsTotal"] : 0);
                  final String vehNo = (ord["vehicleNo"] ?? "").toString().trim();
                  final String fPhone = (ord["farmerPhone"] ?? "9876543210").toString();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
  prodName,
  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
),
const SizedBox(height: 6),
Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  decoration: BoxDecoration(
    color: otpUnlocked ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(
    otpUnlocked
        ? "Code: $otpCode"
        : "🔒 पेमेंट पुष्टि बाकी/payment confirmation is pending",
    style: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 11.5,
      color: otpUnlocked ? const Color(0xFF15803D) : const Color(0xFFB45309),
    ),
  ),
),
                          const SizedBox(height: 6),
                          Text(
                            "ऑर्डर/order #$ordId • स्थिति/status: ${st == 'delivered' ? '✅ डिलीवर पूर्ण/del complete' : (ord['sent15MinAlert'] == true || st == 'near_15min') ? '⚠️ 15 मि. में पहुँच रहा है/15 Min Away' : (st == 'in_transit' ? '🚚 रास्ते में/on way' : '📦 पैक/packed')}",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            "पता/Add: $dropAddr • किसान को देय/Saller Bill: ₹${amt.toStringAsFixed(0)}",
                            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                          ),
                                             if (!isSelf && cPickupLoc.isNotEmpty) ...[
  const SizedBox(height: 5),
  Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFBEB),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: const Color(0xFFF59E0B)),
    ),
    child: Text(
      "📍 कम्यूटर अंतिम डिलीवरी/पिकअप पॉइंट/pickup point: $cPickupLoc (मूल पता/Add: $rawDropAddr)",
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
    ),
  ),
],
                          if (!isSelf) ...[
                        const SizedBox(height: 5),
                        Builder(
                          builder: (_) {
                            final num refAmt = (ord['refundAmt'] is num)
                                ? ord['refundAmt']
                                : ((ord['onewayFare'] is num) ? ord['onewayFare'] : 0);
                            if (refAmt <= 0) return const SizedBox.shrink();
                            final bool isDone = (st == 'delivered');
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: isDone ? const Color(0xFFDCFCE7) : const Color(0xFFFEF9C3),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isDone ? const Color(0xFF16A34A) : const Color(0xFFFACC15),
                                ),
                              ),
                              child: Text(
                                isDone
                                    ? "✅ वापसी किराया बचत ₹${refAmt.toStringAsFixed(0)} आपके ऐप वॉलेट में रिफंड हो गया है/refund is successful!"
                                    : "💰 वापसी किराया बचत: ₹${refAmt.toStringAsFixed(0)} (डिलीवरी पूर्ण होने पर ऐप वॉलेट में रिफंड होगा/refund after delivery)",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isDone ? const Color(0xFF15803D) : const Color(0xFF854D0E),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                          const SizedBox(height: 8),
Builder(
  builder: (_) {
    final int step = (st == "delivered")
    ? 5
    : (ord['sent15MinAlert'] == true || st == "near_15min")
        ? 4
        : (st == "in_transit")
            ? 3
            : (st == "packed_ready")
                ? 2
                : 1;
    final String prefDate = (ord['preferredDate'] ?? 'तय तारीख').toString();
    final bool isMiniOrder = (ord['isMiniBulk'] == true) || ((ord['pieces'] is num) && (ord['pieces'] as num) >= 21);
    final bool isHomeOrder = ord['node'] == 'home';

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "📅 डिलीवरी / delivery: $prefDate",
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isMiniOrder ? const Color(0xFFDCFCE7) : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isMiniOrder
                      ? "मिनी-बल्क: तय तारीख"
                      : (isHomeOrder ? "सिंगल होम डिलीवरी HOD" : "बस स्टैंड/Bus Stop"),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: isMiniOrder ? const Color(0xFF15803D) : const Color(0xFF1D4ED8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
  children: List.generate(5, (i) {
    final bool done = (i + 1) <= step;
    return Expanded(
      child: Container(
        height: 6,
        margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
        decoration: BoxDecoration(
          color: done ? const Color(0xFF16A34A) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }),
),
const SizedBox(height: 5),
const Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text("1. बुक", style: TextStyle(fontSize: 9.5)),
    Text("2. पैक", style: TextStyle(fontSize: 9.5)),
    Text("3. रास्ते में", style: TextStyle(fontSize: 9.5)),
    Text("4. 15 मि.", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
    Text("5. डिलीवर", style: TextStyle(fontSize: 9.5)),
  ],
),
const SizedBox(height: 6),
Container(
  width: double.infinity,
  padding: const EdgeInsets.all(8),
  decoration: BoxDecoration(
    color: step == 5
        ? const Color(0xFFDCFCE7)
        : step == 4
            ? const Color(0xFFFEF9C3)
            : step == 3
                ? const Color(0xFFEFF6FF)
                : const Color(0xFFFFF7ED),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(
      color: step == 5
          ? const Color(0xFF16A34A)
          : step == 4
              ? const Color(0xFFCA8A04)
              : step == 3
                  ? const Color(0xFF2563EB)
                  : const Color(0xFFEA580C),
    ),
  ),
  child: Text(
    step == 5
        ? "✅ आपका ऑर्डर सफलतापूर्वक डिलीवर हो चुका है।"
        : step == 4
            ? "⚠️ कम्यूटर लगभग 15 मिनट में आपके डिलीवरी पॉइंट पर पहुँच रहे हैं। कृपया अपना मोबाइल व कोड तैयार रखें।"
            : step == 3
                ? "🚚 कम्यूटर ने आपका ऑर्डर पिकअप कर लिया है और अब रास्ते में हैं।"
                : step == 2
                    ? "📦 किसान ने आपका ऑर्डर स्वीकार (Accept) कर लिया है और पैकिंग हो गई है।"
                    : "📝 आपका ऑर्डर बुक हो गया है। किसान द्वारा स्वीकार किए जाने की प्रतीक्षा है।",
    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
  ),
),
        ],
      ),
    );
  },
),
                          if (!isSelf && vehNo.isNotEmpty && st != 'delivered') ...[
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: ord['buyerConfirmedVehicle'] == true ? const Color(0xFFDCFCE7) : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: ord['buyerConfirmedVehicle'] == true ? const Color(0xFF16A34A) : const Color(0xFF93C5FD),
                                ),
                              ),
                              child: CheckboxListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                activeColor: const Color(0xFF15803D),
                                value: ord['buyerConfirmedVehicle'] == true,
                                onChanged: (val) {
                                  setState(() {
                                    ord['buyerConfirmedVehicle'] = val ?? false;
                                  });
                                },
                                title: Text(
                                  ord['buyerConfirmedVehicle'] == true
                                      ? "✅ वाहन नं $vehNo की पुष्टि कर दी है/Vehicle No. Confirmed"
                                      : "🚚 वाहन नं $vehNo की पुष्टि करें/Veh No. Confirmation is compalsary (तभी कम्यूटर delivery code डाल सकेगा)",
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                          if (isSelf && st != 'delivered') ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    "ℹ️ किसान को UPI/कैश पेमेंट करने पर OTP अनलॉक होगा।",
                                    style: TextStyle(fontSize: 11, color: Color(0xFF15803D), fontWeight: FontWeight.w600),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => makePhoneCall(fPhone),
                                  icon: const Icon(Icons.phone, size: 15, color: Color(0xFF15803D)),
                                  label: const Text("किसान कॉल", style: TextStyle(fontSize: 11.5, color: Color(0xFF15803D))),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
      }
} else if (_bottomTabIdx == 7) {
  activeBody = _buildSeller();
} else if (_bottomTabIdx == 8) {
  activeBody = _buildCommuter();
                        
  } else {
    activeBody = ListView(padding: const EdgeInsets.all(12), children: [_buildEcommerceHomeBody()]);
  }

  return PopScope(
    canPop: true,
    child: Scaffold(
      backgroundColor: const Color(0xFFF4F6F5),
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text(heading, style: const TextStyle(fontSize: 15)),
        backgroundColor: const Color(0xFF15803D),
        foregroundColor: Colors.white,
                  actions: [
            IconButton(
    icon: Badge(label: Text("${_cartItems.length}"), isLabelVisible: _cartItems.isNotEmpty, child: const Icon(Icons.shopping_cart)),
    onPressed: _showCheckout,
  ),
  const SizedBox(width: 4),
],
        ),
        body: activeBody,
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _bottomTabIdx > 5 ? 0 : _bottomTabIdx,
          selectedItemColor: const Color(0xFF15803D),
          unselectedItemColor: Colors.grey.shade700,
          selectedFontSize: 9.5,
          unselectedFontSize: 9.5,
          iconSize: 20,
                  onTap: (idx) {
          if (idx == 1) {
            _openMarketplacePage();
          } else {
            setState(() => _bottomTabIdx = idx);
          }
        },
                items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: tr("होम")),
          BottomNavigationBarItem(icon: const Icon(Icons.store), label: tr("मार्केटप्लेस")),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: tr("मेरा प्रोफ़ाइल")),
          BottomNavigationBarItem(icon: const Icon(Icons.receipt_long), label: tr("मेरे ऑर्डर")),
          BottomNavigationBarItem(icon: const Icon(Icons.account_balance_wallet), label: tr("ऐप वॉलेट")),
          BottomNavigationBarItem(icon: const Icon(Icons.policy), label: tr("सख्त पॉलिसी")),
        ],
        ),
      ),
    );
  }

  Widget _buildBuyer() {
            final filtered = globalAllProducts.where((p) {
      // 1. स्टॉक चेक: अगर स्टॉक 0 या उससे कम है तो विज्ञापन अपने आप छुप जाएगा
            if (p.containsKey('availableQty') && (p['availableQty'] as int? ?? 0) <= 0) {
        return false;
            }
      // 2. एक्सपायरी चेक: उत्पादन तिथि से 30 दिन (अंडे) या उत्पाद की तय अवधि
      final String dateStr = (p['mfgDate'] ?? p['date'] ?? '').toString();
      if (dateStr.isNotEmpty) {
        final parsedDate = DateTime.tryParse(dateStr);
        if (parsedDate != null) {
          final expiryDate = parsedDate.add(const Duration(days: 30));
          if (DateTime.now().isAfter(expiryDate)) {
            return false; // तारीख पार होते ही विज्ञापन स्क्रीन से डिलीट/गायब
          }
        }
      }

      // 3. श्रेणी और सब-कैटेगरी फ़िल्टर
      final pCat = (p['cat'] ?? '').toString().trim();
      final pSub = (p['sub'] ?? '').toString().trim();
      final selCat = _selectedCategory.trim();
      final selSub = _selectedEggSub.trim();

                    final String itemTitle = (p['item'] ?? '').toString();
        final String itemType = (p['type'] ?? '').toString();
        final bool isEggItem = (pCat == "अंडे" ||
            itemType == "अंडे" ||
            itemTitle.contains("अंडे") ||
            itemTitle.contains("अंडा"));

        if (selCat.isNotEmpty) {
          if (selCat == "अंडे") {
            if (!isEggItem) return false;
            if (selSub != "सभी" && selSub.isNotEmpty) {
  if (selSub == "अदर") {
    final known = ["देसी", "कड़कनाथ", "टेबल", "बतख", "बटेर", "ईमू"];
    return !known.any((k) => pSub.contains(k) || itemTitle.contains(k));
  }
  return pSub.contains(selSub) || selSub.contains(pSub) || itemTitle.contains(selSub);
}
            return true;
          } else {
            if (isEggItem) return false;
            if (selCat == "बतख") {
              if (!pCat.contains("बतख") && !pCat.contains("बत्तख") && !itemTitle.contains("बतख") && !itemTitle.contains("बत्तख")) {
                return false;
              }
                        } else if (selCat == "देसी चिकन") {
              if (pCat != "देसी चिकन" && !itemTitle.contains("देसी")) {
                return false;
              }
               if (itemTitle.contains("बतख") ||
               itemTitle.contains("बत्तख") ||
               itemTitle.contains("कड़कनाथ") ||
               itemTitle.contains("बॉयलर") ||
               itemTitle.contains("बटेर") ||
               itemTitle.contains("ईमू") ||
               itemTitle.contains("टर्की") ||
               itemTitle.contains("वनराजा") ||
               itemTitle.contains("ग्रामप्रिया")) {
             return false;
                         }
            } else if (pCat != selCat && !selCat.contains(pCat) && !pCat.contains(selCat)) {
              return false;
            }
          }
        }  
      return true;
    }).toList();

    final myOrders = AppState.orders.where((o) => o["buyerPhone"] == widget.phone).toList();

    return Column(
      children: [
        if (myOrders.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 260),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: const Color(0xFFECFDF5),
            child: ListView(
              shrinkWrap: true,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_shipping, size: 16, color: Color(0xFF15803D)),
                        const SizedBox(width: 6),
                        Text("सक्रिय ऑर्डर (${myOrders.length})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF15803D))),
                      ],
                    ),
                    Text("वॉलेट रिफंड बैलेंस: ₹${AppState.buyerWallet.toStringAsFixed(0)}", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                  ],
                ),
                const SizedBox(height: 4),
                ...myOrders.map((ord) {
                  final st = ord["status"] as String;
                  final isSelf = (ord["mode"] == "self" || ord["mode"] == "pickup" || (ord["dropAddress"] ?? "").toString().contains("फार्म पिकअप"));
                  final fPhone = ord["farmerPhone"] ?? "9876543210";
                  final codAmt = ord["codToFarmer"] ?? ord["goodsTotal"];
                  final refundAmt = ord["refundAmt"] ?? ord["onewayFare"] ?? 0.0;

                  String stText = "किसान द्वारा तैयारी जारी";
                  if (st == "packed_ready") {
                    stText = isSelf ? "माल पैक है • फार्म पर जाकर स्वयं पिकअप करें" : "किसान द्वारा पैक • कम्यूटर निकल रहा है 🚚";
                  }
                  if (st == "in_transit") stText = "कम्यूटर रास्ते में है 🚚";
                  if (st == "delivered") stText = (ord['farmerPaymentVerified'] == true)
    ? "डिलीवर पूर्ण व किसान पेमेंट सत्यापित ✅ (₹$refundAmt वॉलेट में रिफंड)"
    : "Delivery code सत्यापित • किसान पेमेंट पुष्टि की प्रतीक्षा ⏳ (₹$refundAmt रिफंड)";
                  if (st == "returned_bus") stText = "अनुपस्थिति: माल वापस गाँव रवाना • 0% फ़ीस कटी (₹20 वापस) 🚌";
                  if (st == "rejected_by_buyer") stText = "गलत माल रिजेक्ट: आपको 100% रिफंड मिलेगा ⚠️";

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
  alignment: WrapAlignment.spaceBetween,
  crossAxisAlignment: WrapCrossAlignment.center,
  spacing: 8,
  runSpacing: 6,
  children: [
                            Text("${ord['product']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                                    Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isSelf || ord['farmerPaymentVerified'] == true) ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (isSelf || ord['farmerPaymentVerified'] == true) ? "Code: ${ord['deliveryCode'] ?? ord['otp']}" : "Code: 🔒 पेमेंट पुष्टि बाकी",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11.5,
                            color: (isSelf || ord['farmerPaymentVerified'] == true) ? const Color(0xFF15803D) : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // क्रिस्टल-क्लियर COD स्लिप
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey.shade300)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("💵 डिलीवरी पर किसान को देय: ₹${codAmt.toStringAsFixed(0)}", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
                                if (!isSelf)
                                  Text("वापसी बचत रिफंड: ₹${refundAmt.toStringAsFixed(0)}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                              ],
                            ),
                          ),
                          if (ord['tags'] != null && ord['tags'].toString().isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text("🏷️ पक्षी टैग: ${ord['tags']}", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
                          ],
                          const SizedBox(height: 3),
                                                                   if (!isSelf && (ord['commuterPickupLoc'] ?? '').toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFC084FC)),
                          ),
                          child: Text(
                            "📍 पिकअप लोकेशन: ${ord['commuterPickupLoc']} — आपकी डिलीवरी इसी लोकेशन पर आएगी। कृपया समय पर यहाँ उपस्थित रहें।",
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B21A8)),
                          ),
                        ),
                      ],
                       if (st == "packed_ready" && ord['sent15MinAlert'] != true) ...[
  const SizedBox(height: 6),
  Container(
    width: double.infinity,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7ED),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFEA580C)),
    ),
    child: const Text(
      "✅ किसान ने आपका ऑर्डर स्वीकार कर लिया है! जल्द ही कम्यूटर पिकअप करेंगे।",
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFC2410C)),
    ),
  ),
],


                          // लाइव 4-स्टेप ट्रैकिंग व डिलीवरी तारीख बॉक्स
                      Builder(
                        builder: (_) {
                          final int step = (st == "delivered")
    ? 5
    : (ord['sent15MinAlert'] == true || st == "near_15min")
        ? 4
        : (st == "in_transit")
            ? 3
            : (st == "packed_ready")
                ? 2
                : 1;
                          final String prefDate = (ord['preferredDate'] ?? 'चुनी गई तारीख पर').toString();
                          final bool isMiniOrder = (ord['isMiniBulk'] == true) || ((ord['pieces'] ?? 0) >= 21);
                          final bool isHomeOrder = ord['mode'] == 'home';

                          return Container(
                            margin: const EdgeInsets.only(top: 6, bottom: 4),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "📅 पसंदीदा डिलीवरी: $prefDate",
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isMiniOrder ? const Color(0xFFDCFCE7) : const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isMiniOrder
                                            ? "मिनी-बल्क: तय तारीख"
                                            : (isHomeOrder ? "किसान होम डिलीवरी" : "बस स्टैंड/मुख्य पॉइंट"),
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: isMiniOrder ? const Color(0xFF15803D) : const Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
  children: List.generate(5, (i) {
    final bool done = (i + 1) <= step;
    return Expanded(
      child: Container(
        height: 6,
        margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
        decoration: BoxDecoration(
          color: done ? const Color(0xFF16A34A) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }),
),
const SizedBox(height: 4),
const Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text("1. बुक", style: TextStyle(fontSize: 9.5)),
    Text("2. पैक", style: TextStyle(fontSize: 9.5)),
    Text("3. रास्ते में", style: TextStyle(fontSize: 9.5)),
    Text("4. 15 मि.", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
    Text("5. डिलीवर", style: TextStyle(fontSize: 9.5)),
  ],
),
  const SizedBox(height: 8),
Container(
  width: double.infinity,
  padding: const EdgeInsets.all(8),
  decoration: BoxDecoration(
    color: step == 5
        ? const Color(0xFFDCFCE7)
        : step == 4
            ? const Color(0xFFFEF9C3)
            : step == 3
                ? const Color(0xFFEFF6FF)
                : const Color(0xFFFFF7ED),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(
      color: step == 5
          ? const Color(0xFF16A34A)
          : step == 4
              ? const Color(0xFFCA8A04)
              : step == 3
                  ? const Color(0xFF2563EB)
                  : const Color(0xFFEA580C),
    ),
  ),
  child: Text(
    step == 5
        ? "✅ आपका ऑर्डर सफलतापूर्वक डिलीवर हो चुका है!"
        : step == 4
            ? "🔔 कम्यूटर लगभग 15 मिनट में आपके डिलीवरी पॉइंट पर पहुँच रहे हैं! कृपया अपना मोबाइल व कोड तैयार रखें।"
            : step == 3
                ? "🚚 कम्यूटर ने आपका ऑर्डर पिकअप कर लिया है और अब रास्ते में हैं!"
                : step == 2
                    ? "📦 किसान ने आपका ऑर्डर स्वीकार (Accept) कर लिया है और पैकिंग हो गई है।"
                    : "📝 आपका ऑर्डर बुक हो गया है! किसान द्वारा स्वीकार किए जाने की प्रतीक्षा है।",
    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
  ),
),
                                if (!isMiniOrder && !isHomeOrder && !isSelf && st != "delivered" && st != "cancelled") ...[
                                  const SizedBox(height: 5),
                                  const Text(
                                    "🚌 मुख्य पॉइंट पिकअप नियम: तय तारीख पर किसान द्वारा भेजे गए बस स्टैंड / वाहन लोकेशन से माल पिकअप करना अनिवार्य है, अन्यथा ऑर्डर कैंसिल हो सकता है।",
                                    style: TextStyle(fontSize: 10, color: Color(0xFFB45309), fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                          Text("स्थिति: $stText", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: (st == "returned_bus" || st == "rejected_by_buyer") ? Colors.red : const Color(0xFF15803D))),
                                                if (!isSelf && (ord['vehicleNo'] ?? '').toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (ord['buyerConfirmedVehicle'] == true)
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: (ord['buyerConfirmedVehicle'] == true)
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF93C5FD),
                            ),
                          ),
                          child: CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: const Color(0xFF15803D),
                            value: ord['buyerConfirmedVehicle'] == true,
                            onChanged: (st == "delivered")
                                ? null
                                : (val) {
                                    setState(() {
                                      ord['buyerConfirmedVehicle'] = val ?? false;
                                    });
                                  },
                            title: Text(
                              (ord['buyerConfirmedVehicle'] == true)
                                  ? "✅ वाहन नं: ${ord['vehicleNo']} — आपने वाहन की पुष्टि कर दी है (अब कम्यूटर delivery code डाल सकता है)"
                                  : "🚚 वाहन नं: ${ord['vehicleNo']} — इस वाहन से आपका ऑर्डर आ रहा है। वाहन नंबर की पुष्टि करना अनिवार्य है बॉक्स टिक करे, इसमें आपका ही फ़ायदा है!",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: (ord['buyerConfirmedVehicle'] == true)
                                    ? const Color(0xFF15803D)
                                    : const Color(0xFF1D4ED8),
                              ),
                            ),
                          ),
                        ),
                      ],
                          Text("📍 फार्म: ${ord['farm']} • ${ord['farmAddress']}", style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
                          if (isSelf) ...[
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(Icons.phone, size: 14, color: Color(0xFF15803D)),
                                const SizedBox(width: 4),
                                Text("किसान संपर्क: +91 $fPhone", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => makePhoneCall(fPhone),
                                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(4)), child: const Text("कॉल 📞", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () => launchWhatsApp(fPhone, "Hello! मैं आपके फार्म पर ऑर्डर #${ord['id']} लेने आ रहा हूँ।"),
                                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF25D366), borderRadius: BorderRadius.circular(4)), child: const Text("चैट 💬", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 3),
                          Text("🎯 ड्रॉप पता: ${ord['dropAddress']}", style: const TextStyle(fontSize: 10, color: Colors.black87, fontWeight: FontWeight.w500)),
                                                              if (isSelf) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF3E0),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: const Color(0xFFFFB74D)),
                                          ),
                                          child: const Text(
                                            "⚠️ Note: कृपया बिना कारण ऑर्डर कैंसल न करें और समय पर खुद फार्म से जाकर पिकअप करें।",
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                                          ),
                                        ),
                                      ],
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        Container(
          color: Colors.grey.shade100,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 75,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _mainCategories.length,
              itemBuilder: (context, i) {
                final cat = _mainCategories[i];
                final isSel = _selectedCategory == cat["name"];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = cat["name"] as String;
                      _selectedEggSub = "सभी";
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSel ? const Color(0xFF15803D) : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: isSel ? const Color(0xFF15803D) : Colors.grey.shade300, width: 2),
                          ),
                          child: Center(child: getItemIcon(cat["name"] == "कड़कनाथ" ? "कड़कनाथ ब्लैक लाइव" : (cat["name"] as String), size: 22)),
                        ),
                        const SizedBox(height: 4),
                        Text(tr(cat["name"] as String), style: TextStyle(fontSize: 12, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? const Color(0xFF15803D) : Colors.black87)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (_selectedCategory == "अंडे")
          Container(
            height: 45,
            decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: _eggSubCategories.length,
              itemBuilder: (context, i) {
                final sub = _eggSubCategories[i];
                final isSubSel = _selectedEggSub == sub;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEggSub = sub),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: isSubSel ? const Color(0xFFFEF3C7) : Colors.grey.shade100, borderRadius: BorderRadius.circular(20), border: Border.all(color: isSubSel ? const Color(0xFFF59E0B) : Colors.transparent)),
                    child: Center(child: Text(tr(sub), style: TextStyle(fontSize: 12, fontWeight: isSubSel ? FontWeight.bold : FontWeight.normal, color: isSubSel ? const Color(0xFF15803D) : Colors.black87))),
                  ),
                );
              },
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text("इस कैटेगरी में अभी कोई माल उपलब्ध नहीं है।"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final item = filtered[i];
                    final isEgg = item["unitType"] == "Crate" || (item["item"] as String).contains("अंडे");
                    final pcs = (item["piecesPerCrate"] as int?) ?? 30;
                    final price = (item["price"] as double?) ?? 0.0;
                    final perEgg = isEgg && pcs > 0 ? (price / pcs).toStringAsFixed(2) : null;
                    final thumbImg = (item["gallery"] as List<String>?)?.isNotEmpty == true ? (item["gallery"] as List<String>).first : (item["image"] as String?);

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        onTap: () => _showProductDetails(item),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildProductThumbnail(item["item"] as String, imagePath: thumbImg, gpsStamp: item["gps"] as String?, width: 85, height: 85),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item["item"] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text("दर: ₹${price.toStringAsFixed(0)} / ${item['unitType']}", style: const TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.bold, fontSize: 13)),
                                    if (isEgg)
                                      Text("1 क्रेट = $pcs अंडे (₹$perEgg/अंडा)", style: const TextStyle(color: Color(0xFFB45309), fontSize: 11, fontWeight: FontWeight.bold))
                                    else
                                                            Text("${item['farm']} (${item['dist']})", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      Text("पता: ${item['farmAddress']}", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 4),
                      // --- उपलब्ध स्टॉक और Hurry-Up बैज ---
                      Builder(
                        builder: (context) {
                          final int available = (item['availableQty'] ?? item['qty'] ?? (isEgg ? 50 : 100));
                          final String unitName = isEgg ? 'Crate' : 'Bird';

                          return Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: available <= 5 ? Colors.red.shade50 : const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: available <= 5 ? Colors.red.shade300 : const Color(0xFF166534),
                                  ),
                                ),
                                child: Text(
                                  "स्टॉक: $available $unitName",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: available <= 5 ? Colors.red.shade700 : const Color(0xFF166534),
                                  ),
                                ),
                              ),
                              if (available <= 10 && available > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade600,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    "🔥 केवल $available शेष!",
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (item['availableQty'] ?? item['qty'] ?? (isEgg ? 50 : 100)) <= 0
                                  ? Colors.grey
                                  : const Color(0xFF9F2089),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              final int currentStock = (item['availableQty'] ?? item['qty'] ?? (isEgg ? 50 : 100));
                              
                              if (currentStock <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("⚠️ यह लॉट आउट ऑफ स्टॉक हो चुका है!")),
                                );
                                return;
                              }

                              // 1. ग्राहक के कार्ट/ऑर्डर फ्लो को कॉल करें
                              _addToCartWithQty(item);

                              
                            },
                            child: Text(
  ((item['availableQty'] ?? item['qty'] ?? (isEgg ? 50 : 100)) <= 0)
      ? tr("खत्म हुआ")
      : tr("खरीदें"),
  style: const TextStyle(fontSize: 11),
                            ),
                          ),
                           
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
    Widget _buildSeller() {
    final pendingOrders = AppState.orders.where((o) => o["status"] == "pending_seller" || o["status"] == "packed_ready" || o["status"] == "in_transit" || (o["status"] == "delivered" && o["farmerPaymentVerified"] != true)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF15803D),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("किसान सुरक्षा वॉलेट", style: TextStyle(color: Colors.white70)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                    child: Text("सुरक्षित रिज़र्व: ₹${AppState.sellerWallet.toStringAsFixed(0)}", style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text("₹${AppState.sellerWallet.toStringAsFixed(2)}", style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 24, fontWeight: FontWeight.bold)),
              const Text("100% माल भुगतान ग्राहक से सीधे डिलीवरी पर प्राप्त होगा (COD)", style: TextStyle(color: Colors.white70, fontSize: 11)),
            ]),
          ),
        ),
        if (pendingOrders.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.notifications_active, color: Color(0xFFB45309), size: 20),
              const SizedBox(width: 6),
              Text("सक्रिय ऑर्डर (${pendingOrders.length})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFB45309))),
            ],
          ),
          const SizedBox(height: 8),
          ...pendingOrders.map((ord) {
            final isPacked = ord["status"] != "pending_seller";
            final codAmt = ord["codToFarmer"] ?? ord["goodsTotal"];

            return Card(
              color: const Color(0xFFFFFBEB),
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFFDE68A))),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("ऑर्डर #${ord['id']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text("COD वसूली: ₹${codAmt.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF15803D), fontSize: 16)),
                      ],
                    ),
                    Text("माल: ${ord['product']}"),
                    if (ord['tags'] != null && ord['tags'].toString().isNotEmpty)
                      Text("अलग-अलग टैग्स: ${ord['tags']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    Text("पिकअप फार्म पता: ${ord['farmAddress']}", style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                    Text("ड्रॉप लोकेशन: ${ord['dropAddress']}", style: const TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    if (!isPacked) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D), foregroundColor: Colors.white),
                          icon: const Icon(Icons.inventory_2, size: 18),
                          label: Text(tr("माल पैक हो गया (ऐप व ऑटो का समय बचाएं)"), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                                                   onPressed: () {
                            final bool isFarmPickup = (ord["mode"] == "pickup" ||
                                (ord["dropAddress"] ?? "").toString().contains("फार्म पिकअप"));

                            if (isFarmPickup) {
                              setState(() {
                                ord['status'] = 'packed_ready';
                                ord['dispatchMode'] = 'farm_pickup';
                              });
                              final buyerMsg =
                                  "Hello! आपका अंडा एक्सप्रेस ऑर्डर #${ord['id']} पैक होकर तैयार है। कृपया ऑर्डर कैंसिल न करें और समय पर सीधे फार्म पर आकर अपना माल पिकअप करें।";
                              launchWhatsApp(ord['buyerPhone'] as String, buyerMsg);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("✅ माल पैक हो गया! ग्राहक को फार्म पिकअप का संदेश भेज दिया गया है।"),
                                ),
                              );
                              return;
                            }

                            String selectedMode = "commuter";
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (dCtx) {
                                return StatefulBuilder(
                                  builder: (context, setDState) {
                                    return AlertDialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      title: Row(
                                        children: [
                                          Icon(Icons.local_shipping, color: Color(0xFF15803D)),
                                          SizedBox(width: 8),
                                          Text(tr("डिलीवरी का माध्यम चुनें"), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("ऑर्डर: ${ord['product']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                          const SizedBox(height: 10),
                                          RadioListTile<String>(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            activeColor: const Color(0xFF15803D),
                                            title: const Text("🛵 कम्यूटर द्वारा डिलीवरी", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                            subtitle: const Text("कम्यूटर फार्म से पिकअप करके ग्राहक तक पहुंचाएगा।", style: TextStyle(fontSize: 11)),
                                            value: "commuter",
                                            groupValue: selectedMode,
                                            onChanged: (val) => setDState(() => selectedMode = val!),
                                          ),
                                          RadioListTile<String>(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            activeColor: const Color(0xFF15803D),
                                            title: const Text("🚜 स्वयं डिलीवरी (Self Delivery)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                            subtitle: const Text("मैं खुद पहुंचाऊंगा। (यह कम्यूटर को नहीं दिखेगा)", style: TextStyle(fontSize: 11)),
                                            value: "farmer_self",
                                            groupValue: selectedMode,
                                            onChanged: (val) => setDState(() => selectedMode = val!),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dCtx),
                                          child: Text(tr("रद्द करें"), style: const TextStyle(color: Colors.grey)),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D)),
                                          onPressed: () {
                                            Navigator.pop(dCtx);
                                            setState(() {
                                              ord['status'] = 'packed_ready';
                                              ord['dispatchMode'] = selectedMode;
                                            });
                                            final buyerMsg = "✅ अंडा एक्सप्रेस अलर्ट (1/3): किसान ने आपका ऑर्डर #${ord['id']} स्वीकार (Accept) कर लिया है और पैकिंग पूरी हो गई है। जल्द ही कम्यूटर इसे पिकअप करेंगे।";
                                            launchWhatsApp(ord['buyerPhone'] as String, buyerMsg);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(selectedMode == 'farmer_self'
                                                    ? "✅ स्वयं डिलीवरी चुनी गई। माल खुद ग्राहक तक पहुंचाएं।"
                                                    : "✅ पैकिंग पूर्ण! कम्यूटर को सूचित कर दिया गया है।"),
                                              ),
                                            );
                                          },
                                          child: Text(tr("कन्फर्म करें"), style: const TextStyle(color: Colors.white)),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Color(0xFF1B5E20), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                (ord["mode"] == "pickup" ||
                                        ord["dispatchMode"] == "farm_pickup" ||
                                        (ord["dropAddress"] ?? "").toString().contains("फार्म पिकअप"))
                                    ? "✅ माल रेडी रखें! ग्राहक किसी भी समय खुद फार्म पर लेने के लिए आ सकता है।"
                                    : (ord["mode"] == "self" || ord["dispatchMode"] == "farmer_self")
                                        ? "⚠️ Note: आपको यह माल समय पर ग्राहक के पते / तय स्टॉप पर खुद डिलीवर करना होगा!"
                                        : "पैकिंग पूर्ण! कम्यूटर द्वारा पिकअप किया जा रहा है...",
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],  
                      
          Builder(
  builder: (_) {
    final bool isDirectOrder = (ord["node"] == "pickup" ||
        ord["dispatchMode"] == "farm_pickup" ||
        (ord["dropAddress"] ?? "").toString().contains("फार्म पिकअप") ||
        ord["node"] == "self" ||
        ord["dispatchMode"] == "farmer_self");

    // केस A: बिना कम्यूटर वाले ऑर्डर (फार्म पिकअप या किसान स्वयं डिलीवरी)
    if (isDirectOrder && ord['status'] != 'delivered') {
      if (ord['farmerPaymentVerified'] != true) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D), foregroundColor: Colors.white),
              icon: const Icon(Icons.verified, size: 18),
              label: const Text("✅ पेमेंट मिल गया (ग्राहक का delivery code अनलॉक करें)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              onPressed: () {
                setState(() {
                  ord['farmerPaymentVerified'] = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✅ पेमेंट सत्यापित! ग्राहक को कोड मिल गया है, अब code डालकर ऑर्डर पूरा करें।")),
                );
              },
            ),
          ),
        );
      } else {
        final otpCtrl = TextEditingController();
        final vcode = (ord['deliveryCode'] ?? ord['otp'] ?? '').toString();
        return Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF16A34A)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: otpCtrl,
                  keyboardType: TextInputType.text,
textCapitalization: TextCapitalization.characters,                
                  maxLength: 4,
                  decoration: const InputDecoration(
                    hintText: "ग्राहक का 4-अक्षर कोड डालें",
                    counterText: "",
                    isDense: true,
                    border: OutlineInputBorder(),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D), foregroundColor: Colors.white),
                onPressed: () {
                  if (otpCtrl.text.trim().toUpperCase() == vcode.toUpperCase()) {              
                    setState(() {
                      ord['status'] = 'delivered';
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("🎉 code सत्यापित! ऑर्डर सफलतापूर्वक डिलीवर व पूर्ण हो गया।")),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("❌ गलत code! कृपया ग्राहक की स्क्रीन पर दिख रहा code डालें।")),
                    );
                  }
                },
                child: const Text("पूर्ण करें", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    }

    // केस B: कम्यूटर डिलीवरी वाले ऑर्डर (कम्यूटर अलर्ट -> किसान कन्फर्म)
    if ((ord['status'] == 'in_transit' || ord['status'] == 'delivered') && ord['farmerPaymentVerified'] != true) {
      final bool commuterAlerted = ord['farmerPaymentNotified'] == true;
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: commuterAlerted ? const Color(0xFF15803D) : Colors.grey.shade400,
              foregroundColor: Colors.white,
            ),
            icon: Icon(commuterAlerted ? Icons.verified : Icons.lock_clock, size: 18),
            label: Text(
              commuterAlerted
                  ? "✅ पेमेंट मिल गया - ऑर्डर कन्फर्म करें"
                  : "⏳ कम्यूटर के पेमेंट अलर्ट का इंतज़ार है",
            ),
            onPressed: !commuterAlerted
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("⚠️ पहले कम्यूटर द्वारा WhatsApp पेमेंट अलर्ट भेजा जाना अनिवार्य है।")),
                    );
                  }
                : () {
                    setState(() {
                      ord['farmerPaymentVerified'] = true;
                    });
                    final String cDoneMsg = "✅ *किसान पेमेंट कन्फर्मेशन (Anda Express):*\nऑर्डर नं: #${ord['id']} का पूरा पेमेंट किसान के खाते में प्राप्त हो गया है। ग्राहक को OTP बताकर डिलीवरी पूरी करें।";
                    launchWhatsApp((ord['commuterPhone'] ?? ord['buyerPhone'] ?? '').toString(), cDoneMsg);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("✅ पेमेंट सत्यापित! कम्यूटर को कन्फर्मेशन भेज दिया गया है।")),
                    );
                  },
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  },
),
                  ],
                  ),
                ),
              );
            }),
],
                    
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(tr("एक्टिव फार्म लिस्टिंग:"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: Text(tr("नया बैच जोड़ें"), style: const TextStyle(fontWeight: FontWeight.bold)),
              onPressed: _addBatchDialog,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._sellerListings.asMap().entries.map((entry) {
          final idx = entry.key;
          final lot = entry.value;
          final isEgg = lot["type"] == "अंडे" || lot["item"].toString().contains("अंडे");
          final pcs = lot["pieces"] ?? 30;
          final price = (lot["price"] is double) ? (lot["price"] as double) : double.tryParse(lot["price"].toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: buildProductThumbnail(lot["item"].toString(), imagePath: lot["image"]?.toString(), gpsStamp: lot["gps"]?.toString(), width: 56, height: 56),
              title: Text(lot["item"].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                isEgg ? "उपलब्ध: ${lot['qty']} (1 क्रेट=$pcs अंडे) • ₹${price.toStringAsFixed(0)}/Crate\nवजन: ${lot['weight'] ?? '50-55g'}" : "उपलब्ध: ${lot['qty']} • ₹${price.toStringAsFixed(0)}/Bird\nवजन: ${lot['weight'] ?? '1.8kg'}",
              ),
              trailing: IconButton(icon: const Icon(Icons.edit, color: Color(0xFF15803D)), onPressed: () => _editBatchDialog(idx)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCommuter() {
            final liveTrips = AppState.orders.where((o) {
      final isRightStatus = (o['status'] == 'packed_ready' || o['status'] == 'in_transit');
      final isFarmPickup = (o['mode'] == 'pickup' ||
          o['dispatchMode'] == 'farm_pickup' ||
          (o['dropAddress'] ?? '').toString().contains('फार्म पिकअप'));
      final isFarmerSelf = (o['mode'] == 'self' || o['dispatchMode'] == 'farmer_self');
      return isRightStatus && !isFarmPickup && !isFarmerSelf;
    }).toList();
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF0F172A),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr("कम्यूटर एक्सप्रेस वॉलेट"), style: const TextStyle(color: Colors.white70)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("सक्रिय डिलीवरी कार्य", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("कमाई वॉलेट: ₹${AppState.commuterWallet.toStringAsFixed(0)}", style: const TextStyle(color: Color(0xFFFEF08A), fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              const Text("फार्म पर टैग व वजन देखकर माल लें। ग्राहक से किसान को COD कराएं।", style: TextStyle(color: Colors.white60, fontSize: 12)),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Text(tr("उपलब्ध डिलीवरी कार्य:"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        if (liveTrips.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text("फिलहाल कोई सक्रिय पिकअप नहीं है।\n(किसान द्वारा पैक करने पर यहाँ खुलेगा)", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
          )
        else
          ...liveTrips.map((ord) {
            final isInTransit = ord["status"] == "in_transit";
            final codAmt = ord["codToFarmer"] ?? ord["goodsTotal"];
            final myFee = ord["myFee"] ?? ord["onewayFare"] ?? 50.0;
final refundAmt = ord["refundAmt"] ?? ord["onewayFare"] ?? 0.0;

            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("आपकी डिलीवरी फ़ीस: ₹${myFee.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF15803D), fontSize: 16)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: isInTransit ? Colors.blue.shade100 : Colors.green.shade100, borderRadius: BorderRadius.circular(6)),
                          child: Text(isInTransit ? "रास्ते में" : "पिकअप रेडी", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isInTransit ? Colors.blue.shade900 : Colors.green.shade900)),
                        )
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text("📦 उत्पाद: ${ord['product']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    // कम्यूटर के लिए COD रसीद विवरण
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFFDE68A))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("💵 ग्राहक से किसान को COD कराएं: ₹${codAmt.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFB45309))),
                          Text("ℹ️ ग्राहक को बताएं: ₹${refundAmt.toStringAsFixed(0)} वापसी भाड़ा उनके वॉलेट में सुरक्षित रिफंड हो गया है।", style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
                        ],
                      ),
                    ),
                    if (ord['tags'] != null && ord['tags'].toString().isNotEmpty) ...[
                      Text("🔍 भौतिक टैग मिलान: ${ord['tags']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.blue)),
                    ],
                    Text("📍 फार्म नाम: ${ord['farm']} • ${ord['farmAddress']}"),
                    Text("🎯 ड्रॉप लोकेशन: ${ord['dropAddress']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                    Text("📞 ग्राहक फोन: +91 ${ord['buyerPhone']}"),
                    const SizedBox(height: 10),

                                  if (isInTransit) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Color(0xFF15803D), width: 1.5),
                  ),
                  icon: const Icon(Icons.notification_important, size: 18, color: Colors.black),
                  label: Text(
  tr("15 Min WhatsApp Alert भेजें"),
  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
),
                      onPressed: () {
  setState(() {
    ord['sent15MinAlert'] = true;
  });
                        final String savedLoc = (ord['commuterPickupLoc'] ?? ord['dropAddress'] ?? '').toString();
                                  final warnMsg = "⚠️ *हाई-वॉल्यूम अलर्ट:* कम्यूटर 15 मिनट में डिलीवरी पॉइंट पर पहुँच रहा है।\n📍 *डिलीवरी / पिकअप लोकेशन:* $savedLoc\nकृपया ठीक इसी जगह पर डिलीवरी के लिए हाजिर रहें और किसान को देय राशि ₹${codAmt.toStringAsFixed(0)} UPI तैयार रखें।";
                    launchWhatsApp(ord['buyerPhone'] as String, warnMsg);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ग्राहक को 15-मिनट WhatsApp चेतावनी भेज दी गई!")));
                  },
                ),
                const SizedBox(height: 8),
              ],
                            Row(
                children: [
                  Expanded(
                    
                                              child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isInTransit
                              ? const Color(0xFF15803D)
                              : const Color(0xFF9F2089),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                              elevation: 2,
                            ),
                            child: Text(
  isInTransit ? tr("डिलीवरी पूर्ण करें") : tr("पिकअप कन्फर्म करें"),
  style: const TextStyle(fontWeight: FontWeight.bold),
),
                            onPressed: () {
                                                            if (!isInTransit) {
                                final bool isMiniBulk = (ord['isMiniBulk'] == true) || 
                                                        (ord['type'] == 'bulk') || 
                                                        ((ord['pieces'] ?? 0) >= 300);

                                                                  if (!isMiniBulk) {
                                    final locCtl = TextEditingController();
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (lCtx) => StatefulBuilder(
                                        builder: (context, setLState) {
                                          final bool canBook = locCtl.text.trim().isNotEmpty;
                                          return AlertDialog(
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                            title: const Row(
                                              children: [
                                                Icon(Icons.location_on, color: Color(0xFF9F2089)),
                                                SizedBox(width: 8),
                                                Expanded(child: Text("पिकअप लोकेशन दर्ज करें", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
                                              ],
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text("जिस बस स्टैंड / पॉइंट पर ग्राहक को माल लेने आना है, वह सटीक पता लिखें:", style: TextStyle(fontSize: 12, color: Colors.black87)),
                                                const SizedBox(height: 10),
                                                TextField(
                                                  controller: locCtl,
                                                  onChanged: (_) => setLState(() {}),
                                                  decoration: const InputDecoration(
                                                    labelText: "पिकअप लोकेशन / बस स्टैंड *",
                                                    hintText: "उदा. अकोला मेन बस स्टैंड, गेट नं. 2",
                                                    border: OutlineInputBorder(),
                                                    prefixIcon: Icon(Icons.place),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.pop(lCtx), child: const Text("रद्द करें", style: TextStyle(color: Colors.grey))),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9F2089), foregroundColor: Colors.white),
                                                onPressed: canBook
                                                    ? () {
                                                        final String pLoc = locCtl.text.trim();
                                                        Navigator.pop(lCtx);
                                                        setState(() {
                                                          ord['status'] = 'in_transit';
                                                          ord['commuterPickupLoc'] = pLoc;
                                                        });
                                                        final String bMsg = "🚚 अंडा एक्सप्रेस अलर्ट (2/3): कम्यूटर ने आपका ऑर्डर #${ord['id']} पिकअप कर लिया है और अब पिकअप लोकेशन: $pLoc के रास्ते में हैं। कृपया समय पर तैयार रहें!";
                                                        launchWhatsApp((ord['buyerPhone'] ?? '').toString(), bMsg);
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(content: Text("✅ पिकअप लोकेशन ग्राहक को भेज दी गई है!")),
                                                        );
                                                      }
                                                    : null,
                                                child: const Text("पिकअप कन्फ़र्म करें"),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    );
                                    return;
                                                                  }

                                final vehCtl = TextEditingController();
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (vCtx) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    title: const Row(
                                      children: [
                                        Icon(Icons.directions_car, color: Color(0xFF15803D)),
                                        SizedBox(width: 8),
                                        Text("मिनी-बल्क: ऑटो नंबर दर्ज करें", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("ऑर्डर: ${ord['product']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        const SizedBox(height: 8),
                                        const Text("यह मिनी-बल्क ऑर्डर है। शेयरिंग फेयर छूट और सुरक्षा हेतु ऑटो नंबर अनिवार्य है:", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                        const SizedBox(height: 12),
                                        TextField(
                                          controller: vehCtl,
                                          textCapitalization: TextCapitalization.characters,
                                          decoration: const InputDecoration(
                                            labelText: "ऑटो नंबर (उदा. MH-30-AB-1234)",
                                            hintText: "MH30AB1234",
                                            border: OutlineInputBorder(),
                                            prefixIcon: Icon(Icons.pin),
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(vCtx),
                                        child: const Text("रद्द करें", style: TextStyle(color: Colors.grey)),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D)),
                                        onPressed: () {
                                          final vNum = vehCtl.text.trim().toUpperCase().replaceAll(" ", "").replaceAll("-", "");
                                          if (vNum.isEmpty || vNum.length < 5) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text("⚠️ कृपया सही ऑटो नंबर दर्ज करें!")),
                                            );
                                            return;
                                          }
                                          Navigator.pop(vCtx);
                                                                    setState(() {
                            ord['status'] = 'in_transit';
                            ord['vehicleNo'] = vNum;
                            ord['isVehicleVerified'] = false;
final String bPhoneBulk = (ord['buyerPhone'] ?? ord['phone'] ?? '').toString();
if (bPhoneBulk.isNotEmpty) {
  launchWhatsApp(
    bPhoneBulk,
    "🚚 अंडा एक्सप्रेस अलर्ट (2/3): आपका मिनी-बल्क ऑर्डर #${ord['id']} पिकअप कर लिया गया है (वाहन नं: $vNum) और अब रास्ते में है। कृपया तैयार रहें!",
  );
}
                                                                      
                            final matchingOrders = AppState.orders.where((o) {
                              final st = o['status'];
                              final oVeh = (o['vehicleNo'] ?? '')
                                  .toString()
                                  .toUpperCase()
                                  .replaceAll(' ', '')
                                  .replaceAll('-', '');
                              return (st == 'in_transit' || st == 'delivered') && oVeh == vNum && oVeh.isNotEmpty;
                            }).toList();

                            double maxKm = 15.0;
                            for (var m in matchingOrders) {
                              final double kmVal = ((m['distanceKm'] ?? m['km'] ?? 15.0) as num).toDouble();
                              if (kmVal > maxKm) maxKm = kmVal;
                            }
                            final int extra10KmSlabs = maxKm > 30.0 ? ((maxKm - 30.0) / 10.0).ceil() : 0;

                            final int n = matchingOrders.length;
                            if (n >= 2) {
                                                            // पर्ची के अनुसार नया मिनी-बल्क शेयरिंग रेट-कार्ड:
                              // Auto: n==2 -> 500 + 250 = 750 | n>=3 -> 500 + 200 + 150 + (n - 3)*100
                              final double autoExtraOrders = (n == 2)
                                  ? 250.0
                                  : (200.0 + 150.0 + ((n - 3) * 100.0));
                              final double autoTotal = 500.0 + autoExtraOrders + (extra10KmSlabs * 200.0);

                              // Commuter: 200 (1st) + 150 (2nd) + 100*(n - 2) (3rd से) + 30 Extra
                              final double commuterExtraOrders = 150.0 + ((n - 2) * 100.0);
                              final double commuterTotal = 200.0 + commuterExtraOrders + (extra10KmSlabs * 50.0) + 30.0;

                              final double totalSharedCost = autoTotal + commuterTotal;

                              // हर ग्राहक को 100% बराबर रिफंड देने के लिए प्रति ग्राहक हिस्सा पूर्ण ₹ में राउंड-अप (.ceilToDouble())
                              final double equalBuyerShare = (totalSharedCost / n).ceilToDouble();
                              final double roundingFeeToApp = (equalBuyerShare * n) - totalSharedCost;

                              // कम्यूटर का कुल मेहनताना (जैसे 380, 480, 580, 680) वॉलेट में सटीक जुड़ने के लिए
                              final double baseCommuterPart = (commuterTotal / n).floorToDouble();
                              final double remainderCommuter = commuterTotal - (baseCommuterPart * n);

                              for (int i = 0; i < matchingOrders.length; i++) {
                                var match = matchingOrders[i];
                                final double singleAuto = 500.0 + (extra10KmSlabs * 200.0);
                                final double singleCommuter = 200.0 + (extra10KmSlabs * 50.0) + 30.0;
                                final double defaultSinglePaid = (singleAuto + singleCommuter) * 2;
                                final double originalPaid = ((match['paidDelivery'] ?? match['twowayFare'] ?? defaultSinglePaid) as num).toDouble();

                                // सभी ग्राहकों को 100% एक बराबर रिफंड राशि
                                final double buyerRefund = (originalPaid - equalBuyerShare) > 0
                                    ? (originalPaid - equalBuyerShare)
                                    : 0.0;
                                final double prevRefund = ((match['refundAmt'] ?? 0.0) as num).toDouble();

                                final double exactOrderFee = (i == matchingOrders.length - 1)
                                    ? (baseCommuterPart + remainderCommuter)
                                    : baseCommuterPart;

                                match['paidDelivery'] = originalPaid;
                                match['isSharedAuto'] = true;
                                match['sharedCount'] = n;
                                match['autoFare'] = autoTotal;
                                match['myFee'] = exactOrderFee;
                                match['commuterGroupTotal'] = commuterTotal;
                                match['appRoundingFee'] = roundingFeeToApp;
                                match['onewayFare'] = buyerRefund;
                                match['refundAmt'] = buyerRefund;

                                if (buyerRefund > prevRefund) {
                                  AppState.buyerWallet += (buyerRefund - prevRefund);
                                }
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: const Color(0xFF15803D),
                                  content: Text(
                                    "🎉 शेयरिंग ऑटो ($vNum) में $n ऑर्डर! ऑटो: ₹${autoTotal.toStringAsFixed(0)} | कम्यूटर: ₹${commuterTotal.toStringAsFixed(0)} | ग्राहकों को रिफंड जमा।",
                                  ),
                                ),
                              );
                            } else {
                                                            final double singleAuto = 500.0 + (extra10KmSlabs * 200.0);
                              final double singleCommuter = 200.0 + (extra10KmSlabs * 50.0) + 30.0;
                              final double singleOneWay = singleAuto + singleCommuter;
                              final double defaultSinglePaid = singleOneWay * 2;
                              final double originalPaid = ((ord['paidDelivery'] ?? ord['twowayFare'] ?? defaultSinglePaid) as num).toDouble();
                              final double buyerRefund = (originalPaid - singleOneWay) > 0 ? (originalPaid - singleOneWay) : singleOneWay;
                              final double prevRefund = ((ord['refundAmt'] ?? 0.0) as num).toDouble();

                              ord['paidDelivery'] = originalPaid;
                              ord['isSharedAuto'] = false;
                              ord['sharedCount'] = 1;
                              ord['autoFare'] = singleAuto;
                              ord['myFee'] = singleCommuter;
                              ord['commuterGroupTotal'] = singleCommuter;
                              ord['onewayFare'] = buyerRefund;
                              ord['refundAmt'] = buyerRefund;

                              if (buyerRefund > prevRefund) {
                                AppState.buyerWallet += (buyerRefund - prevRefund);
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("✅ वाहन $vNum दर्ज! ऑटो: ₹${singleAuto.toStringAsFixed(0)} | कम्यूटर: ₹${singleCommuter.toStringAsFixed(0)}")),
                              );
                            }
                                                    });
                        },
                                                child: const Text("पिकअप कन्फर्म करें", style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                );
              } else {                                 
                                                              
                        final String fUpi = ord['farmerUpi'] ?? "${ord['farmerPhone']}@upi";
                        final String fName = ord['farmerName'] ?? "सम्मानित किसान";
                        final double amt = (ord['farmerPayAmount'] ?? ord['codToFarmer'] ?? 0.0).toDouble();
                        final String vcode = (ord['deliveryCode'] ?? ord['otp'] ?? "").toString();
                        final String recordedVeh = (ord['vehicleNo'] ?? "").toString().trim();
                        final bool hasVehBox = recordedVeh.isNotEmpty;
                        final bool isShared = ord['isSharedAuto'] == true;
                        final double buyerRefund = ((ord['refundAmt'] ?? 0.0) as num).toDouble();
                        final cCtrl = TextEditingController();
                        final bool hasBuyerTickedVehicle = ord['buyerConfirmedVehicle'] == true;
                        bool isVehicleVerifiedByBuyer = !hasVehBox || (ord['isVehicleVerified'] == true);
                          bool isFarmerPaymentNotified = (ord['farmerPaymentNotified'] == true) || (ord['farmerPaymentVerified'] == true);
                            final bool has15MinAlert = ord['sent15MinAlert'] == true;
                                                              
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (dCtx) => StatefulBuilder(
                            builder: (context, setDState) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                title: const Row(
                                  children: [
                                    Icon(Icons.verified_user, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text("वाहन व code सत्यापन", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                content: SingleChildScrollView(
                                  child: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    if (hasVehBox) ...[
    Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF8E1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFFFB300)),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              "🛺 दर्ज वाहन नंबर: $recordedVeh",
                                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                                            ),
                                            if (isShared) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                "🎉 शेयरिंग ऑटो सक्रिय! ग्राहक को ₹${buyerRefund.toStringAsFixed(0)} भाड़ा रिफंड मिल चुका है।",
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                                                                  Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
  decoration: BoxDecoration(
    color: hasBuyerTickedVehicle ? const Color(0xFFDCFCE7) : const Color(0xFFFEF2F2),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(
      color: hasBuyerTickedVehicle ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
    ),
  ),
  child: Row(
    children: [
      Icon(
        hasBuyerTickedVehicle ? Icons.check_box : Icons.lock_clock,
        color: hasBuyerTickedVehicle ? const Color(0xFF15803D) : Colors.red.shade700,
        size: 20,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          hasBuyerTickedVehicle
              ? "✅ ग्राहक ने अपने ऐप से वाहन ($recordedVeh) की पुष्टि कर दी है (ऑटो-सत्यापित)"
              : "🔒 लॉक: पहले ग्राहक को उनके ऐप में वाहन नंबर ($recordedVeh) पर टिक करने दें",
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: hasBuyerTickedVehicle ? const Color(0xFF15803D) : Colors.red.shade700,
          ),
                ),
     ),
    ],
    ),
  ),
            ],
          ),
        ),
      ],
                                          
                                
                                    const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)),
                                        child: const Text(
                                          "🛡️ 100% Cash-Free Policy: केवल किसान के खाते में ही UPI करें। नकद लेना सख्त मना है।",
                                          style: TextStyle(fontSize: 11, color: Color(0xFF166534), fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text("किसान का नाम: $fName", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text("UPI ID: $fUpi", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      const SizedBox(height: 4),
                                      Text("देय शुद्ध व्यय: ₹${amt.toInt()}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                                        child: const Column(
                                          children: [
                                            Icon(Icons.qr_code_2, size: 110, color: Colors.black87),
                                            SizedBox(height: 4),
                                            Text("GPay / PhonePe / Paytm से स्कैन करें", style: TextStyle(fontSize: 11, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                     const SizedBox(height: 10),
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: !has15MinAlert
          ? Colors.grey.shade400
          : (isFarmerPaymentNotified ? const Color(0xFF15803D) : const Color(0xFF9F2089)),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    icon: Icon(
      !has15MinAlert
          ? Icons.lock_outline
          : (isFarmerPaymentNotified ? Icons.check_circle : Icons.notifications_active),
      size: 18,
    ),
    label: Text(
      !has15MinAlert
          ? "🔒 पहले ग्राहक को 15 Min WhatsApp Alert भेजें"
          : (isFarmerPaymentNotified
              ? "✅ किसान को पेमेंट पुष्टि मैसेज भेजा जा चुका है"
              : "🔔 किसान को WhatsApp पर पेमेंट अलर्ट भेजें (अनिवार्य *)"),
      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
    ),
    onPressed: !has15MinAlert
        ? null
        : () {
            setDState(() {
  isFarmerPaymentNotified = true;
  ord['farmerPaymentNotified'] = true;
});
setState(() {});
            final String fPayMsg = "🔔 *ANDA EXPRESS - हाई-वॉल्यूम पेमेंट पुष्टि अलर्ट:*\n"
                "ग्राहक ने ऑर्डर नं: ${ord['id']} (${ord['product']}) के लिए ₹${amt.toStringAsFixed(0)} का भुगतान कर दिया है।\n"
                "कृपया तुरंत अपना UPI ऐप चेक कर पेमेंट कन्फ़र्म करें ताकि कम्यूटर OTP डालकर डिलीवरी पूरी कर सकें।";
            launchWhatsApp((ord['farmerPhone'] ?? '').toString(), fPayMsg);
          },
  ),
),
  
    const SizedBox(height: 12),
                                      const Divider(),
                                      Text(
  !isFarmerPaymentNotified
      ? "🔒 पहले ऊपर हरा WhatsApp बटन दबाकर किसान को पेमेंट अलर्ट भेजें, तभी delivery code वाला बॉक्स खुलेगा"
      : "✅ पेमेंट अलर्ट भेजा गया! अब ग्राहक से 4-अंकों का डिलीवरी कोड लें:",
  style: TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: isFarmerPaymentNotified ? const Color(0xFF15803D) : Colors.red,
  ),
),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: cCtrl,
                                        enabled: isFarmerPaymentNotified,
                                        keyboardType: TextInputType.text,
textCapitalization: TextCapitalization.characters,
                                        maxLength: 4,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 6),
                                        decoration: const InputDecoration(
                                          hintText: "****",
                                          border: OutlineInputBorder(),
                                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dCtx),
                                    child: const Text("रद्द करें"),
                                  ),
                                     ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF15803D),
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: !isFarmerPaymentNotified
                                        ? null
                                        : () {
                                            if (cCtrl.text.trim().toUpperCase() == vcode.toUpperCase()) {
                                              Navigator.pop(dCtx);
                                              setState(() {
                                                ord['status'] = 'delivered';
                                                ord['isVehicleVerified'] = true;
                                                final double earned = ((ord['myFee'] ?? 230.0) as num).toDouble();
                                                AppState.commuterWallet += earned;
                                              });
                                                                                   final String farmerAlertMsg = "🔔 *ANDA EXPRESS — डिलीवरी पूर्ण अलर्ट!*\n"
                                          "ऑर्डर नं: ${ord['id']} (${ord['product']}) की डिलीवरी सफलतापूर्वक पूर्ण हो चुकी है।\n"
                                          "देय शुद्ध राशि: ₹${amt.toStringAsFixed(0)}\n"
                                          "कृपया अपना UPI ऐप (GPay/PhonePe/Paytm) तुरंत चेक कर पेमेंट सत्यापित करें।";
                                      launchWhatsApp((ord['farmerPhone'] ?? '').toString(), farmerAlertMsg);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  backgroundColor: const Color(0xFF15803D),
                                                  content: Text(
                                                    "✅ वाहन ($recordedVeh) व code सत्यापित! डिलीवरी पूर्ण हुई।",
                                                  ),
                                                ),
                                              );
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text("❌ गलत कोड! ग्राहक द्वारा किसान को UPI भुगतान के बाद सही OTP लें।"),
                                                ),
                                              );
                                            }
                                          },
                                    child: const Text(
                                      "डिलीवरी पूर्ण करें",
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        );
                            }
                                                    },
                    ),
                  ),
                ],
              ),
                    
                    if (isInTransit) ...[
                      const SizedBox(height: 8),
                      // विकल्प A: ग्राहक अनुपस्थित (0% प्लेटफ़ॉर्म फ़ीस • दोनों तरफ का भाड़ा कम्यूटर को)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                          icon: const Icon(Icons.directions_bus, size: 18),
                          label: const Text("ग्राहक अनुपस्थित 👉 वापसी बस (0% ऐप फ़ीस • ₹150 भाड़ा)"),
                          onPressed: () {
                            final busCtl = TextEditingController(text: "MH-30-AB-");
                            final condCtl = TextEditingController();

                            showDialog(
                              context: context,
                              builder: (bCtx) => AlertDialog(
                                title: const Text("गाँव वापसी बस हैंडओवर (0% ऐप फ़ीस)", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.red)),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text("ग्राहक नहीं आया। ऐप की प्लेटफ़ॉर्म फ़ीस ₹0 रहेगी (₹20 ग्राहक को वापस मिलेगा)। दोनों तरफ का पूरा ₹150 भाड़ा परिवहन में जाएगा:", style: TextStyle(fontSize: 11)),
                                    const SizedBox(height: 10),
                                    TextField(controller: busCtl, decoration: const InputDecoration(labelText: "बस / जीप नंबर", border: OutlineInputBorder(), isDense: true)),
                                    const SizedBox(height: 8),
                                    TextField(controller: condCtl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "कंडक्टर फोन नंबर", border: OutlineInputBorder(), isDense: true)),
                                  ],
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(bCtx), child: const Text("रद्द करें")),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                    onPressed: () {
                                      Navigator.pop(bCtx);
                                      setState(() {
                                        ord["status"] = "returned_bus";
                                        ord["returnBus"] = "बस नं: ${busCtl.text} • कंडक्टर: ${condCtl.text}";
                                        // दोनों तरफ का भाड़ा कम्यूटर को
                                        AppState.commuterWallet += (myFee * 2);
                                        // प्लेटफ़ॉर्म फ़ीस ₹0 (पूरा ₹20 ग्राहक के वॉलेट में वापस)
                                        AppState.buyerWallet += 20.0;
                                        AppState.escrowHold -= (ord["advancePaid"] as double);
                                      });
                                      final farmerMsg = "सूचना: ग्राहक अनुपस्थित रहा। माल बस नं ${busCtl.text} (कंडक्टर: ${condCtl.text}) से गाँव लौट रहा है। कोई नुकसान नहीं हुआ।";
                                      launchWhatsApp(ord["farmerPhone"] as String, farmerMsg);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("माल बस में हैंडओवर दर्ज हुआ! 0% प्लेटफ़ॉर्म फ़ीस कटी।")));
                                    },
                                    child: const Text("हैंडओवर कन्फर्म करें"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      // विकल्प B: किसान की गलती (किसान के ₹500 वॉलेट से हर्जाना • ग्राहक को 100% रिफंड)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFB91C1C), side: const BorderSide(color: Color(0xFFB91C1C))),
                          icon: const Icon(Icons.report_problem, size: 18),
                          label: const Text("गलत माल/टैग मिसमैच 👉 किसान वॉलेट से भाड़ा वसूली"),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (rCtx) => AlertDialog(
                                title: const Text("गलत माल रिजेक्शन (किसान ₹500 हर्जाना)", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFB91C1C))),
                                content: const Text(
                                  "किसान ने गलत माल या बिना टैग दिया है:\n\n"
                                  "• ग्राहक को 100% पूरा अग्रिम वापस मिलेगा (0% ऐप फ़ीस)।\n"
                                  "• कम्यूटर का पूरा भाड़ा किसान के जमा ₹500 वॉलेट से काटा जाएगा।",
                                  style: TextStyle(fontSize: 12),
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(rCtx), child: const Text("रद्द करें")),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB91C1C), foregroundColor: Colors.white),
                                    onPressed: () {
                                      Navigator.pop(rCtx);
                                      setState(() {
                                        ord["status"] = "rejected_by_buyer";
                                        final penalty = (myFee * 2);
                                        // किसान के ₹500 वॉलेट से कटौती
                                        AppState.sellerWallet -= penalty;
                                        // कम्यूटर को सुरक्षित भाड़ा
                                        AppState.commuterWallet += penalty;
                                        // ग्राहक को 100% पूरा अग्रिम रिफंड
                                        AppState.buyerWallet += (ord["advancePaid"] as double);
                                        AppState.escrowHold -= (ord["advancePaid"] as double);
                                      });
                                      final farmerPenaltyMsg = "चेतावनी: गलत माल के कारण ऑर्डर #${ord['id']} रिजेक्ट हुआ। नियम अनुसार दोनों तरफ का भाड़ा आपके ₹500 किसान वॉलेट से काट लिया गया है।";
                                      launchWhatsApp(ord["farmerPhone"] as String, farmerPenaltyMsg);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("गलत माल रिजेक्ट! किसान वॉलेट से भाड़ा काटा गया व ग्राहक को 100% रिफंड मिला।")));
                                    },
                                    child: const Text("हर्जाना लागू करें"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
