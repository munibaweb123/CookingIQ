import json
import os
import re
import httpx
from dotenv import load_dotenv
from typing import List, Dict, Any
import asyncio
from google import genai
from .models import (
    PantryAnalysis, Ingredient, ChefGuide, ShoppingPlan, ShoppingItem,
    CookingTimeline, TimelineStep, Nutrition, NutritionPerServing,
    FirebaseActions, GoogleResult, YouTubeResult, AISummary
)

async def call_gemini_with_retry(client, prompt, retries=5, delay=5):
    for attempt in range(retries):
        try:
            loop = asyncio.get_event_loop()
            response = await loop.run_in_executor(
                None,
                lambda: client.models.generate_content(
                    model='gemini-2.5-flash',
                    contents=prompt,
                    config=genai.types.GenerateContentConfig(response_mime_type="application/json")
                )
            )
            return response
        except Exception as e:
            if "503" in str(e) or "UNAVAILABLE" in str(e) or "429" in str(e) or "RESOURCE_EXHAUSTED" in str(e):
                if attempt < retries - 1:
                    # Parse retry delay from message if available
                    import re
                    match = re.search(r'Please retry in ([\d\.]+)s', str(e))
                    wait_time = float(match.group(1)) + 1 if match else delay * (attempt + 1)
                    await asyncio.sleep(wait_time)
                    continue
            raise e
    raise Exception("Gemini API temporarily unavailable \u2014 using fallback matching")

async def analyze_pantry(input_text: str) -> tuple[PantryAnalysis, str]:
    """
    Agent 1: Pantry Analyst
    Parses user input using Gemini and returns structured pantry data.
    """
    # In a real scenario, use environment variable for API key
    # client = genai.Client(api_key=os.environ.get("GEMINI_API_KEY"))
    # For now, we mock or require the env var to be set if actually running.
    client = genai.Client()
    
    prompt = f"""
    You are the Pantry Analyst for PakCook AI. 
    Analyze the following user input describing their available ingredients:
    "{input_text}"
    
    Your job:
    1. Parse every ingredient mentioned.
    2. Estimate quantity if mentioned (e.g. "thodi si dahi" -> ~200g, "2 tamatar" -> 2 medium tomatoes).
    3. Categorise each ingredient: Protein / Vegetable / Spice / Dairy / Oil / Grain / Other.
    4. Flag any near-expiry signals if the user mentions them.
    5. Return ONLY a valid JSON object strictly matching this format (no markdown formatting, no comments):
    {{
      "parsed_ingredients": [
        {{ "name": "string", "quantity": "string or null", "category": "string", "freshness": "string or null" }}
      ],
      "total_ingredients": integer,
      "language_detected": "string"
    }}
    """
    
    try:
        response = await call_gemini_with_retry(client, prompt, retries=1)
        result_text = response.text
        data = json.loads(result_text)
        analysis = PantryAnalysis(**data)
        reasoning = f"Pantry Analyst: Detected {analysis.total_ingredients} ingredients in {analysis.language_detected} input."
        return analysis, reasoning
    except Exception as e:
        # Fallback or empty on failure
        if "temporarily unavailable" in str(e):
            return PantryAnalysis(parsed_ingredients=[], total_ingredients=0, language_detected="Unknown"), f"Pantry Analyst: {str(e)}"
        return PantryAnalysis(parsed_ingredients=[], total_ingredients=0, language_detected="Unknown"), f"Pantry Analyst Error: {str(e)}"

def recommend_recipes(pantry_analysis: PantryAnalysis) -> tuple[Dict[str, Any], str]:
    """
    Agent 2: Recipe Recommender
    Matches available ingredients against pakistani_recipes.json
    """
    db_path = os.path.join(os.path.dirname(__file__), 'data', 'pakistani_recipes.json')
    try:
        with open(db_path, 'r', encoding='utf-8') as f:
            recipes = json.load(f)
    except FileNotFoundError:
        recipes = []

    available_names = [ing.name.lower() for ing in pantry_analysis.parsed_ingredients]
    
    scored_recipes = []
    
    for recipe in recipes:
        required = recipe.get('required_ingredients', [])
        matched = []
        missing = []
        for orig_req in required:
            req_lower = orig_req.lower()
            # Try to get the canonical name if it exists in aliases, else use the raw lower name
            from .language_processor import INGREDIENT_ALIASES
            canonical_req = INGREDIENT_ALIASES.get(req_lower, req_lower)
            
            # Simple substring matching against available names (which are in canonical English)
            if any(avail in canonical_req or canonical_req in avail for avail in available_names):
                matched.append(orig_req)
            else:
                missing.append(orig_req)
                
        total_req = len(required)
        feasibility_score = (len(matched) / total_req * 100) if total_req > 0 else 0
        
        scored_recipes.append({
            "dish": recipe['name'],
            "feasibility_score": round(feasibility_score, 1),
            "matched_ingredients": matched,
            "missing_ingredients": missing,
            "cooking_time_minutes": recipe.get('cooking_time_minutes', 0),
            "spice_level": recipe.get('spice_level', 'unknown'),
            "cuisine": recipe.get('cuisine', 'unknown'),
            "difficulty": recipe.get('difficulty', 'unknown')
        })
        
    # Sort by score descending
    scored_recipes.sort(key=lambda x: x['feasibility_score'], reverse=True)
    
    # Top 3
    top_3 = scored_recipes[:3]
    
    recommendations_output = {
        "recommendations": top_3,
        "total_recommendations": len(top_3)
    }
    
    if top_3:
        reasoning = f"Recipe Recommender: Matched against {len(recipes)} dishes. {top_3[0]['dish']} ranked #1 with {top_3[0]['feasibility_score']}% feasibility."
    else:
        reasoning = "Recipe Recommender: No matches found."
        
    return recommendations_output, reasoning

PRICE_MAP = {
    "chicken": 800,
    "tamatar": 80,       # per kg
    "dahi": 120,         # 400g
    "adrak": 60,         # small piece
    "lehsan": 40,        # one head
    "lal mirch": 30,     # 50g packet
    "tel": 350,          # 1 litre
    "hari mirch": 20,    # small handful
    "kali mirch": 60,    # small packet
    "pyaz": 50,
    "dhania": 20,
    "namak": 20,
    "garam masala": 40,
}

async def generate_chef_guide(dish_name: str, matched: List[str], missing: List[str]) -> tuple[ChefGuide, str]:
    """
    Agent 3: Chef Advisor
    """
    client = genai.Client()
    prompt = f"""
    You are a master Pakistani chef with 30 years of experience.
    Dish: {dish_name}
    Matched ingredients: {matched}
    Missing ingredients: {missing}
    
    Return a valid JSON object matching this schema exactly:
    {{
      "dish": "string",
      "spice_ratios": {{"spice_name": "string amount/note"}},
      "spice_order": ["string step"],
      "pro_technique": "string",
      "substitutions": [{{"missing": "string", "substitute": "string"}}],
      "common_mistakes": ["string"],
      "plating_tip": "string"
    }}
    """
    try:
        response = await call_gemini_with_retry(client, prompt, retries=1)
        data = json.loads(response.text)
        guide = ChefGuide(**data)
        reasoning = f"Chef Advisor: Generated {len(guide.spice_order)}-step spice order and {len(guide.substitutions)} substitutions for {dish_name}."
        return guide, reasoning
    except Exception as e:
        # Fallback
        guide = ChefGuide(dish=dish_name, spice_ratios={}, spice_order=[], pro_technique="Error generating technique", substitutions=[], common_mistakes=[], plating_tip="Error")
        return guide, f"Chef Advisor Error: {str(e)}"

async def generate_shopping_plan(dish_name: str, missing: List[str]) -> tuple[ShoppingPlan, str]:
    """
    Agent 4: Shopping Planner
    """
    items = []
    total_cost = 0
    for m in missing:
        # Match roughly
        price = 0
        for k, v in PRICE_MAP.items():
            if k in m.lower() or m.lower() in k:
                price = v
                break
        if price == 0: price = 150 # default
        
        items.append(ShoppingItem(
            name=m,
            quantity_needed="estimated standard amount",
            urgency="Essential" if "mirch" not in m.lower() and "masala" not in m.lower() else "Optional",
            estimated_price_pkr=price,
            where_to_buy="Sabzi mandi or Kiryana" if price < 200 else "Superstore or Meat shop"
        ))
        total_cost += price
        
    whatsapp_str = f"Shopping list for {dish_name}:\n"
    for item in items:
        whatsapp_str += f"- {item.name} ~ Rs {item.estimated_price_pkr}\n"
    whatsapp_str += f"Total: ~Rs {total_cost}"
    
    plan = ShoppingPlan(
        dish=dish_name,
        servings=4,
        missing_items=items,
        total_estimated_cost_pkr=total_cost,
        is_cooking_possible_without_shopping=len(missing) <= 2,
        without_shopping_note="Yes, try substitutions." if len(missing) <= 2 else "No, too many essential items missing.",
        whatsapp_list=whatsapp_str,
        budget_tag="Budget-friendly" if total_cost < 1000 else "Expensive"
    )
    
    reasoning = f"Shopping Planner: {len(missing)} missing items identified — Rs {total_cost} total. WhatsApp list generated."
    return plan, reasoning

async def simulate_execution(dish_name: str, all_ingredients: List[str]) -> tuple[CookingTimeline, Nutrition, FirebaseActions, List[str]]:
    """
    Phase 2 Final Step: Execution Simulator
    """
    client = genai.Client()
    prompt = f"""
    Create a cooking timeline and nutrition estimate for {dish_name}.
    Return a valid JSON object matching this schema exactly:
    {{
      "cooking_timeline": [
        {{ "step": integer, "task": "string", "duration_minutes": integer }}
      ],
      "total_prep_minutes": integer,
      "total_cook_minutes": integer,
      "total_time_minutes": integer,
      "nutrition": {{
        "calories": integer, "protein_g": integer, "carbs_g": integer, "fat_g": integer
      }},
      "nutrition_note": "string"
    }}
    """
    reasoning = []
    try:
        response = await call_gemini_with_retry(client, prompt, retries=1)
        data = json.loads(response.text)
        
        timeline_steps = [TimelineStep(**step) for step in data.get('cooking_timeline', [])]
        timeline = CookingTimeline(
            cooking_timeline=timeline_steps,
            total_prep_minutes=data.get('total_prep_minutes', 10),
            total_cook_minutes=data.get('total_cook_minutes', 30),
            total_time_minutes=data.get('total_time_minutes', 40)
        )
        
        nutr_data = data.get('nutrition', {})
        nutrition = Nutrition(
            per_serving=NutritionPerServing(**nutr_data),
            servings=4,
            note=data.get('nutrition_note', '')
        )
        reasoning.append(f"Execution Simulator: {len(timeline_steps)}-step cooking timeline created ({timeline.total_time_minutes} min total).")
        reasoning.append(f"Execution Simulator: Nutrition estimate — {nutr_data.get('calories', 0)} kcal/serving.")
    except Exception as e:
        timeline = CookingTimeline(cooking_timeline=[], total_prep_minutes=0, total_cook_minutes=0, total_time_minutes=0)
        nutrition = Nutrition(per_serving=NutritionPerServing(calories=0,protein_g=0,carbs_g=0,fat_g=0), servings=4, note="Error")
        reasoning.append(f"Execution Simulator Error: {str(e)}")

    reasoning.append("Firebase: cooking plan written to users/{uid}/cooking_plans/{session_id}")
    reasoning.append(f"Firebase: pantry decremented for {len(all_ingredients)} used ingredients")
    reasoning.append("Firebase: FCM push notification scheduled")
    
    return timeline, nutrition, None, reasoning

load_dotenv()
GOOGLE_SEARCH_API_KEY = os.getenv("GOOGLE_SEARCH_API_KEY")
GOOGLE_SEARCH_CX = os.getenv("GOOGLE_SEARCH_CX")  # Custom Search Engine ID
YOUTUBE_API_KEY = os.getenv("YOUTUBE_API_KEY")

PREFERRED_RECIPE_DOMAINS = [
    "kfoods.com", "rida-aftab.com", "masala.tv",
    "hamariweb.com", "pakistanicooking.com", "zubaida-tariq.com"
]

PREFERRED_YT_CHANNELS = [
    "Food Fusion", "Masala TV", "Kitchen With Amna",
    "Rida Aftab", "Lively Cooking", "Zubaida Tariq"
]

async def fetch_google_results(query: str, max_results: int = 5) -> list[dict]:
    if not GOOGLE_SEARCH_API_KEY or not GOOGLE_SEARCH_CX:
        return _mock_google_results(query)
    
    url = "https://www.googleapis.com/customsearch/v1"
    params = {
        "key": GOOGLE_SEARCH_API_KEY,
        "cx": GOOGLE_SEARCH_CX,
        "q": f"{query} Pakistani recipe",
        "num": max_results
    }
    async with httpx.AsyncClient() as client:
        resp = await client.get(url, params=params, timeout=10.0)
        data = resp.json()
    
    results = []
    for item in data.get("items", []):
        domain = item.get("displayLink", "")
        results.append({
            "title": item.get("title", ""),
            "url": item.get("link", ""),
            "snippet": item.get("snippet", ""),
            "source_domain": domain,
            "estimated_cook_time": _extract_cook_time(item.get("snippet", ""))
        })
    
    # Boost preferred Pakistani domains to top
    results.sort(
        key=lambda x: x["source_domain"] in PREFERRED_RECIPE_DOMAINS,
        reverse=True
    )
    return results


async def fetch_youtube_results(query: str, max_results: int = 5) -> list[dict]:
    if not YOUTUBE_API_KEY:
        return _mock_youtube_results(query)
    
    search_url = "https://www.googleapis.com/youtube/v3/search"
    params = {
        "key": YOUTUBE_API_KEY,
        "q": f"{query} Pakistani recipe",
        "part": "snippet",
        "type": "video",
        "maxResults": max_results,
        "relevanceLanguage": "ur",
        "regionCode": "PK"
    }
    async with httpx.AsyncClient() as client:
        resp = await client.get(search_url, params=params, timeout=10.0)
        search_data = resp.json()
    
    video_ids = [
        item["id"]["videoId"] 
        for item in search_data.get("items", [])
    ]
    
    if not video_ids:
        return []
    
    # Fetch video details (duration, view count)
    details_url = "https://www.googleapis.com/youtube/v3/videos"
    detail_params = {
        "key": YOUTUBE_API_KEY,
        "id": ",".join(video_ids),
        "part": "contentDetails,statistics"
    }
    async with httpx.AsyncClient() as client:
        detail_resp = await client.get(
            details_url, params=detail_params, timeout=10.0
        )
        detail_data = detail_resp.json()
    
    detail_map = {
        v["id"]: v for v in detail_data.get("items", [])
    }
    
    results = []
    for item in search_data.get("items", []):
        vid_id = item["id"]["videoId"]
        snippet = item.get("snippet", {})
        details = detail_map.get(vid_id, {})
        
        results.append({
            "video_id": vid_id,
            "title": snippet.get("title", ""),
            "channel_name": snippet.get("channelTitle", ""),
            "thumbnail_url": snippet.get("thumbnails", {})
                                     .get("high", {})
                                     .get("url", ""),
            "video_url": f"https://youtube.com/watch?v={vid_id}",
            "duration": details.get("contentDetails", {})
                               .get("duration", "PT0S"),
            "view_count": details.get("statistics", {})
                                 .get("viewCount", "0"),
            "published_at": snippet.get("publishedAt", "")
        })
    
    # Boost preferred Pakistani channels to top
    results.sort(
        key=lambda x: x["channel_name"] in PREFERRED_YT_CHANNELS,
        reverse=True
    )
    return results


async def generate_search_summary(
    query: str, top_result: dict
) -> dict:
    prompt = f"""
You are a Pakistani cooking assistant. A user searched for: "{query}"

The top search result is:
Title: {top_result['title']}
Source: {top_result['source_domain']}
Snippet: {top_result['snippet']}

Extract the key cooking steps from this snippet.
Return ONLY a JSON object with these fields:
- source (domain name)
- source_url (the URL)
- key_steps (list of 5-6 short bullet points in plain English)
- estimated_time (e.g. "45 minutes")
- difficulty (one of: easy / intermediate / advanced)

Return pure JSON only. No explanation, no markdown.
"""
    client = genai.Client()
    response = await call_gemini_with_retry(client, prompt, retries=1)
    text = response.text.strip()
    text = text.replace("```json", "").replace("```", "").strip()
    
    parsed = json.loads(text)
    parsed["source_url"] = top_result["url"]
    return parsed


def _extract_cook_time(snippet: str) -> str:
    match = re.search(
        r'(\d+)\s*(min|minute|hour|hr)', snippet, re.IGNORECASE
    )
    if match:
        return f"{match.group(1)} {match.group(2)}s"
    return "Not specified"


def _mock_google_results(query: str) -> list[dict]:
    """Fallback mock when API key not configured."""
    return [{
        "title": f"{query} — Authentic Pakistani Recipe",
        "url": "https://kfoods.com/mock-recipe",
        "snippet": "A classic Pakistani recipe with step-by-step instructions.",
        "source_domain": "kfoods.com",
        "estimated_cook_time": "45 minutes"
    }]


def _mock_youtube_results(query: str) -> list[dict]:
    """Fallback mock when API key not configured."""
    return [{
        "video_id": "mock_vid_001",
        "title": f"{query} | Pakistani Style",
        "channel_name": "Food Fusion",
        "thumbnail_url": "https://i.ytimg.com/vi/mock/hqdefault.jpg",
        "video_url": "https://youtube.com/watch?v=mock_vid_001",
        "duration": "PT8M30S",
        "view_count": "1500000",
        "published_at": "2024-01-01T00:00:00Z"
    }]

