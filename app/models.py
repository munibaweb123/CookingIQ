from pydantic import BaseModel
from typing import List, Optional, Dict, Any

class Ingredient(BaseModel):
    name: str
    quantity: Optional[str] = None
    category: str
    freshness: Optional[str] = None

class PantryAnalysis(BaseModel):
    parsed_ingredients: List[Ingredient]
    total_ingredients: int
    language_detected: str

class Recommendation(BaseModel):
    dish: str
    feasibility_score: float
    matched_ingredients: List[str]
    missing_ingredients: List[str]
    cooking_time_minutes: int
    spice_level: str
    cuisine: str
    difficulty: str

class RecommendationsOutput(BaseModel):
    recommendations: List[Recommendation]
    total_recommendations: int

class NormalisedIngredient(BaseModel):
    name: str
    quantity: str = "unspecified"
    source_language: str

class LanguageProcessingResult(BaseModel):
    normalised_ingredients: list[NormalisedIngredient]
    total_ingredients_found: int
    detected_language: str
    input_was_mixed: bool

class ResponseStrings(BaseModel):
    response_language: str
    recommendation_message: str
    top_dish_message: str
    shopping_message: str
    chef_tip_translated: str = ""

class OrchestrationResponse(BaseModel):
    session_id: str
    language_processing: LanguageProcessingResult
    pantry_analysis: PantryAnalysis
    recommendations: Dict[str, Any]
    response_strings: ResponseStrings
    reasoning_trace: List[str]

class UserInputRequest(BaseModel):
    user_id: str
    input_text: Optional[str] = None
    # We could add an image field later if needed

class Phase1Summary(BaseModel):
    feasibility_score: float
    matched_ingredients: int
    total_required: int

class PlanRequest(BaseModel):
    dish: str
    uid: str = "demo_user"
    matched_ingredients: List[str]
    missing_ingredients: List[str]
    phase1_summary: Phase1Summary
    language: str = "roman_urdu"
    fcm_token: str = ""

class ChefGuide(BaseModel):
    dish: str
    spice_ratios: dict
    spice_order: List[str]
    pro_technique: str
    substitutions: List[dict]
    common_mistakes: List[str]
    plating_tip: str

class ShoppingItem(BaseModel):
    name: str
    quantity_needed: str
    urgency: str
    estimated_price_pkr: int
    where_to_buy: str

class ShoppingPlan(BaseModel):
    dish: str
    servings: int
    missing_items: List[ShoppingItem]
    total_estimated_cost_pkr: int
    is_cooking_possible_without_shopping: bool
    without_shopping_note: str
    whatsapp_list: str
    budget_tag: str

class TimelineStep(BaseModel):
    step: int
    task: str
    duration_minutes: int

class CookingTimeline(BaseModel):
    cooking_timeline: List[TimelineStep]
    total_prep_minutes: int
    total_cook_minutes: int
    total_time_minutes: int

class NutritionPerServing(BaseModel):
    calories: int
    protein_g: int
    carbs_g: int
    fat_g: int

class Nutrition(BaseModel):
    per_serving: NutritionPerServing
    servings: int
    note: str

class FirebaseActions(BaseModel):
    cooking_plan_written: bool
    pantry_updated: bool
    notification_scheduled: bool
    cooking_log_created: bool
    state_snapshot: dict



class Phase2Response(BaseModel):
    session_id: str
    dish: str
    phase1_summary: Phase1Summary
    chef_guide: ChefGuide
    shopping_plan: ShoppingPlan
    cooking_timeline: CookingTimeline
    nutrition: Nutrition
    firebase_actions: FirebaseActions
    reasoning_trace: List[str]

class SearchRequest(BaseModel):
    query: str
    query_language: str = "English"
    search_types: list[str] = ["google", "youtube"]
    max_results: int = 5
    user_preference: str = ""

class GoogleResult(BaseModel):
    title: str
    url: str
    snippet: str
    source_domain: str
    estimated_cook_time: str = "Not specified"

class YouTubeResult(BaseModel):
    video_id: str
    title: str
    channel_name: str
    thumbnail_url: str
    video_url: str
    duration: str
    view_count: str
    published_at: str

class AISummary(BaseModel):
    source: str
    source_url: str
    key_steps: list[str]
    estimated_time: str
    difficulty: str

class SearchResponse(BaseModel):
    query: str
    google_results: list[GoogleResult]
    youtube_results: list[YouTubeResult]
    ai_summary: Optional[AISummary] = None
    reasoning_trace: list[str]

