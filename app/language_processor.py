import re
import json
from .agents import call_gemini_with_retry
from google import genai

client = genai.Client()

# ── Urdu Unicode range ──────────────────────────────────────────
URDU_SCRIPT_PATTERN = re.compile(r'[\u0600-\u06FF]')

ROMAN_URDU_MARKERS = {
    "paas", "hai", "hain", "mere", "mujhe", "aur", "bhi",
    "thora", "thori", "zyada", "kuch", "wala", "wali",
    "banana", "chahiye", "dena", "lena", "ek", "do", "teen",
    "aadha", "pao", "kilo"
}

# ── Alias map: all variants → canonical English name ───────────
INGREDIENT_ALIASES = {
    "murgh": "chicken", "murghi": "chicken", "chicken gosht": "chicken",
    "gosht": "beef",    "bakra gosht": "beef",
    "machli": "fish",   "machi": "fish",
    "dahi": "yogurt",   "dahi wala": "yogurt",
    "tamatar": "tomato","tamaatar": "tomato",
    "pyaz": "onion",    "piyaz": "onion",
    "adrak": "ginger",  "adarak": "ginger",
    "lehsan": "garlic", "lehsun": "garlic",
    "hari mirch": "green chilli",
    "lal mirch": "red chilli powder",
    "haldi": "turmeric","haldee": "turmeric",
    "dhania": "coriander","dhaniya": "coriander",
    "zeera": "cumin",   "cumin": "cumin",
    "tel": "oil",       "tayl": "oil",       "cooking oil": "oil",
    "makkhan": "butter",
    "desi ghee": "ghee","ghee": "ghee",
    "anda": "eggs",     "anday": "eggs",
    "aata": "wheat flour",
    "chawal": "rice",   "chaawal": "rice",
    "daal": "lentils",  "dal": "lentils",
    "namak": "salt",
    "cheeni": "sugar",  "shakkar": "sugar",
    "doodh": "milk",
    "paneer": "paneer",
    "kaju": "cashews",
    "badam": "almonds",
}

URDU_SCRIPT_ALIASES = {
    "مرغی": "chicken", "گوشت": "beef", "مچھلی": "fish",
    "دہی": "yogurt", "ٹماٹر": "tomato", "پیاز": "onion",
    "ادرک": "ginger", "لہسن": "garlic", "ہری مرچ": "green chilli",
    "لال مرچ": "red chilli powder", "ہلدی": "turmeric", "دھنیا": "coriander",
    "زیرہ": "cumin", "تیل": "oil", "مکھن": "butter",
    "انڈا": "eggs", "آٹا": "wheat flour", "چاول": "rice",
    "دال": "lentils", "نمک": "salt", "چینی": "sugar", "دودھ": "milk"
}

QUANTITY_MAP = {
    "thora sa": "50g",   "thori si": "100g",  "thora": "75g",
    "zyada": "300g",
    "aadha kilo": "500g","adha kilo": "500g",
    "ek kilo": "1000g",  "1 kilo": "1000g",
    "do teen": "2-3 pieces",
    "kuch": "unspecified",
    "half cup": "120ml", "adha cup": "120ml",
    "ek pao": "250g",    "char pao": "1000g",
    "ek": "1 piece",     "do": "2 pieces",    "teen": "3 pieces",
}

STOPWORDS = {
    "aur", "bhi", "hai", "hain", "mere", "mujhe", "paas",
    "mein", "se", "ko", "ka", "ki", "ke", "wala", "wali",
    "banana", "chahiye", "I", "have", "got", "some", "a", "an",
    "the", "and", "also", "there", "is", "are"
}


def detect_language(text: str) -> dict:
    has_urdu_script = bool(URDU_SCRIPT_PATTERN.search(text))
    words = set(text.lower().split())
    roman_urdu_score = len(words & ROMAN_URDU_MARKERS)
    has_roman_urdu = roman_urdu_score >= 1

    if has_urdu_script and has_roman_urdu:
        lang = "mixed"
    elif has_urdu_script:
        lang = "urdu_script"
    elif has_roman_urdu:
        lang = "roman_urdu"
    else:
        lang = "english"

    confidence = "high" if roman_urdu_score >= 2 or has_urdu_script else "medium"

    return {
        "detected_language": lang,
        "confidence": confidence,
        "original_input": text
    }


def parse_roman_urdu(text: str) -> list[dict]:
    text_lower = text.lower()
    
    # Remove stopwords
    tokens = [w for w in re.split(r'[,،\s]+', text_lower)
              if w and w not in STOPWORDS]
    
    ingredients = []
    i = 0
    while i < len(tokens):
        # Check two-word combinations first (e.g. "hari mirch", "desi ghee")
        two_word = f"{tokens[i]} {tokens[i+1]}" if i + 1 < len(tokens) else ""
        
        quantity = "unspecified"
        name_raw = tokens[i]
        
        # Check for quantity expression
        for q_phrase, q_val in QUANTITY_MAP.items():
            if text_lower.find(q_phrase) != -1:
                quantity = q_val
                break
        
        # Resolve two-word alias
        if two_word in INGREDIENT_ALIASES:
            canonical = INGREDIENT_ALIASES[two_word]
            ingredients.append({
                "raw_text": two_word,
                "canonical_name": canonical,
                "quantity_raw": quantity,
                "quantity_normalised": quantity,
                "language": "roman_urdu"
            })
            i += 2
            continue
        
        # Resolve single-word alias
        if name_raw in INGREDIENT_ALIASES:
            canonical = INGREDIENT_ALIASES[name_raw]
            ingredients.append({
                "raw_text": name_raw,
                "canonical_name": canonical,
                "quantity_raw": quantity,
                "quantity_normalised": quantity,
                "language": "roman_urdu"
            })
        
        i += 1
    
    return ingredients


def _fallback_urdu_script(text: str) -> list[dict]:
    ingredients = []
    for urdu, eng in URDU_SCRIPT_ALIASES.items():
        if urdu in text:
            ingredients.append({
                "raw_text": urdu, "canonical_name": eng,
                "quantity_raw": "unspecified", "quantity_normalised": "unspecified",
                "language": "urdu_script"
            })
    return ingredients

async def parse_urdu_script(text: str) -> list[dict]:
    prompt = f"""You are a Pakistani cooking assistant.
The user has typed ingredient names in Urdu script: "{text}"

Extract each ingredient and its quantity.
Return a JSON array only — no explanation, no markdown.
Each object must have:
- raw_text (original Urdu word)
- canonical_name (English name, lowercase)
- quantity_raw (as written, or "unspecified")
- quantity_normalised (in grams/ml/pieces, or "unspecified")
- language (always "urdu_script")"""
    try:
        response = await call_gemini_with_retry(client, prompt, retries=1)
        text_out = response.text.strip()
        text_out = text_out.replace("```json", "").replace("```", "").strip()
        return json.loads(text_out)
    except Exception:
        return _fallback_urdu_script(text)


def normalise_ingredients(parsed: list[dict]) -> list[dict]:
    seen = {}
    for item in parsed:
        name = item["canonical_name"].lower().strip()
        # Also try alias map one more time for anything missed
        name = INGREDIENT_ALIASES.get(name, name)
        quantity = item.get("quantity_normalised")
        if not quantity:
            quantity = "unspecified"
        if name not in seen:
            seen[name] = {
                "name": name,
                "quantity": str(quantity),
                "source_language": item.get("language", "unknown")
            }
    return list(seen.values())


async def process_language(text: str) -> dict:
    detection = detect_language(text)
    lang = detection["detected_language"]

    if lang in ("roman_urdu", "mixed", "english"):
        parsed = parse_roman_urdu(text)
        # For English or mixed, also let Gemini fill gaps
        if lang == "english" or (lang == "mixed" and len(parsed) < 2):
            parsed += await _gemini_english_parse(text)
    else:
        parsed = await parse_urdu_script(text)

    normalised = normalise_ingredients(parsed)

    return {
        "normalised_ingredients": normalised,
        "total_ingredients_found": len(normalised),
        "detected_language": lang,
        "input_was_mixed": lang == "mixed"
    }


async def _gemini_english_parse(text: str) -> list[dict]:
    prompt = f"""Extract ingredients from this text: "{text}"
Return a JSON array. Each object: 
raw_text, canonical_name (English, lowercase), 
quantity_raw, quantity_normalised, language ("english").
Pure JSON only."""
    try:
        response = await call_gemini_with_retry(client, prompt, retries=1)
        out = response.text.strip().replace("```json","").replace("```","").strip()
        return json.loads(out)
    except Exception:
        return []


def mirror_response_language(
    lang: str, dish: str, score: float,
    missing: list[str], chef_tip: str
) -> dict:
    """
    Returns key UI strings translated into the user's detected language.
    Roman Urdu is used as fallback for mixed inputs.
    """
    if lang in ("roman_urdu", "mixed"):
        return {
            "response_language": "roman_urdu",
            "recommendation_message": 
                "Aapke ingredients se yeh dishes ban sakti hain:",
            "top_dish_message": 
                f"Sabse behtareen option: {dish} ({score:.0f}% match)",
            "shopping_message": (
                f"Sirf {len(missing)} cheez{'ein' if len(missing)!=1 else ''} "
                f"chahiye: {', '.join(missing)}"
                if missing else "Sab kuch available hai! Abhi pakao."
            ),
            "chef_tip_translated": chef_tip
        }
    elif lang == "urdu_script":
        return {
            "response_language": "urdu_script",
            "recommendation_message": "آپ کے اجزاء سے یہ کھانے بن سکتے ہیں:",
            "top_dish_message": f"بہترین آپشن: {dish} ({score:.0f}% میچ)",
            "shopping_message": (
                f"صرف {len(missing)} چیزیں چاہییں: {', '.join(missing)}"
                if missing else "سب کچھ موجود ہے! ابھی پکائیں۔"
            ),
            "chef_tip_translated": chef_tip
        }
    else:
        return {
            "response_language": "english",
            "recommendation_message": 
                "Here are dishes you can make with your ingredients:",
            "top_dish_message": 
                f"Best match: {dish} ({score:.0f}% feasibility)",
            "shopping_message": (
                f"Only {len(missing)} item(s) needed: {', '.join(missing)}"
                if missing else "You have everything! Start cooking."
            ),
            "chef_tip_translated": chef_tip
        }
