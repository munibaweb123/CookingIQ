class AppStrings {
  static const Map<String, Map<String, String>> strings = {
    "roman_urdu": {
      "home_greeting_morning":  "Nashta kya banega aaj? 🌅",
      "home_greeting_noon":     "Lunch ka plan banayein? ☀️",
      "home_greeting_evening":  "Raat ka khana? 🌙",
      "home_cta":               "🍛 Kya pakayein aaj?",
      "pantry_hint":            "Tamatar, dahi, chicken... jo bhi ho",
      "pantry_cta":             "🤖 AI se poocho",
      "results_header":         "Yeh dishes ban sakti hain!",
      "plan_cta":               "Plan banao →",
      "cooking_start":          "Cooking mode shuru karo 🍳",
      "shopping_share":         "WhatsApp pe share karo 📱",
      "save_recipe":            "Cookbook mein save karo 💾",
      "loading_recommend":      "AI soch rahi hai... 🤔",
      "loading_plan":           "Chef AI tips tayyar kar raha hai...",
      "error_network":          "Internet connection check karein",
      "empty_cookbook":         "Koi recipe saved nahi hai abhi",
      "nav_home":               "Home",
      "nav_search":             "Search",
      "nav_cookbook":           "Cookbook",
      "nav_history":            "History",
      "nav_settings":           "Settings"
    },
    "urdu_script": {
      "home_cta":               "🍛 آج کیا پکائیں؟",
      "pantry_hint":            "ٹماٹر، دہی، مرغی... جو بھی ہو",
      "pantry_cta":             "🤖 AI سے پوچھیں",
      "results_header":         "یہ کھانے بن سکتے ہیں!",
      "plan_cta":               "پلان بنائیں ←",
      "cooking_start":          "کوکنگ موڈ شروع کریں 🍳",
      "loading_recommend":      "AI سوچ رہی ہے... 🤔",
      "error_network":          "انٹرنیٹ کنیکشن چیک کریں",
      "nav_home":               "ہوم",
      "nav_search":             "تلاش",
      "nav_cookbook":           "کک بک",
      "nav_history":            "ہسٹری",
      "nav_settings":           "سیٹنگز"
    },
    "english": {
      "home_cta":               "🍛 What to cook today?",
      "pantry_hint":            "Tomato, yogurt, chicken... whatever you have",
      "pantry_cta":             "🤖 Ask AI",
      "results_header":         "Here's what you can cook!",
      "plan_cta":               "Create Plan →",
      "cooking_start":          "Start Cooking 🍳",
      "loading_recommend":      "AI is thinking... 🤔",
      "error_network":          "Check your internet connection",
      "nav_home":               "Home",
      "nav_search":             "Search",
      "nav_cookbook":           "Cookbook",
      "nav_history":            "History",
      "nav_settings":           "Settings"
    }
  };

  static String get(String key, String language) {
    return strings[language]?[key] ?? strings["english"]?[key] ?? key;
  }
}