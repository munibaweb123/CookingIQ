import uuid
from typing import List
from fastapi import FastAPI, HTTPException
import firebase_admin
from firebase_admin import credentials, firestore
from pydantic import ValidationError

import asyncio
from .models import UserInputRequest, OrchestrationResponse, PlanRequest, Phase2Response, Phase1Summary, SearchRequest, SearchResponse
from .agents import analyze_pantry, recommend_recipes, generate_chef_guide, generate_shopping_plan, simulate_execution, fetch_google_results, fetch_youtube_results, generate_search_summary
from .language_processor import process_language, mirror_response_language
from .firebase_service import (
    write_cooking_plan, decrement_pantry,
    create_cooking_log, schedule_notification,
    build_state_snapshot
)

app = FastAPI(title="PakCook AI Orchestration API", version="1.0.0")

from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize Firebase (mock or real)
try:
    # Assuming serviceAccountKey.json is in the root directory if it exists
    cred = credentials.Certificate("serviceAccountKey.json")
    firebase_admin.initialize_app(cred)
    db = firestore.client()
    FIREBASE_ENABLED = True
    print("Firebase initialized successfully.")
except Exception as e:
    print(f"Firebase not initialized (running without DB writes): {e}")
    FIREBASE_ENABLED = False
    db = None

@app.post("/api/v1/recommend", response_model=OrchestrationResponse)
async def get_recommendations(request: UserInputRequest):
    if not request.input_text:
        raise HTTPException(status_code=400, detail="input_text is required.")
        
    session_id = str(uuid.uuid4())
    reasoning_trace = []
    
    # Phase 4 — language pre-processing
    lang_result = await process_language(request.input_text)
    
    # Feed normalised ingredient names into Phase 1
    normalised_names = ", ".join([item["name"] for item in lang_result["normalised_ingredients"]])
    detected_lang = lang_result["detected_language"]
    
    # --- Agent 1: Pantry Analyst ---
    pantry_analysis, agent1_reasoning = await analyze_pantry(normalised_names)
    reasoning_trace.append(f"Language Detector: Input detected as '{detected_lang}'")
    reasoning_trace.append(f"Language Parser: {lang_result['total_ingredients_found']} ingredients extracted")
    reasoning_trace.append("Ingredient Normaliser: All names mapped to canonical English")
    reasoning_trace.append(agent1_reasoning)
    
    # --- Agent 2: Recipe Recommender ---
    recommendations_data, agent2_reasoning = recommend_recipes(pantry_analysis)
    reasoning_trace.append(agent2_reasoning)
    
    top = recommendations_data.get("recommendations", [])
    top_rec = top[0] if top else None
    
    mirrored = mirror_response_language(
        lang=detected_lang,
        dish=top_rec["dish"] if top_rec else "",
        score=top_rec["feasibility_score"] if top_rec else 0,
        missing=top_rec["missing_ingredients"] if top_rec else [],
        chef_tip=""  # filled after Phase 2
    )
    
    # Assemble final response
    response_data = OrchestrationResponse(
        session_id=session_id,
        language_processing=lang_result,
        pantry_analysis=pantry_analysis,
        recommendations=recommendations_data,
        response_strings=mirrored,
        reasoning_trace=reasoning_trace
    )
    
    # --- Firebase Write ---
    if FIREBASE_ENABLED and db is not None:
        try:
            doc_ref = db.collection("users").document(request.user_id).collection("recommendations").document(session_id)
            doc_ref.set(response_data.model_dump())
            reasoning_trace.append(f"Firebase: Recommendations saved to users/{request.user_id}/recommendations/{session_id}")
        except Exception as e:
            reasoning_trace.append(f"Firebase Error: Could not save recommendations ({e})")
    else:
        reasoning_trace.append(f"Firebase: Skipped saving (Firebase not initialized)")

    # Update reasoning trace in the response object before returning
    response_data.reasoning_trace = reasoning_trace
    return response_data

@app.post("/api/v1/plan", response_model=Phase2Response)
async def generate_plan(request: PlanRequest):
    session_id = str(uuid.uuid4())
    uid = request.uid or "demo_user"
    fcm_token = request.fcm_token or ""
    trace = []

    # Run Phase 2 agents in parallel (existing)
    chef_task = asyncio.create_task(
        generate_chef_guide(
            request.dish,
            request.matched_ingredients,
            request.missing_ingredients
        )
    )
    shop_task = asyncio.create_task(
        generate_shopping_plan(
            request.dish,
            request.missing_ingredients
        )
    )
    (chef_guide, chef_reasoning), (shopping_plan, shop_reasoning) = await asyncio.gather(
        chef_task, shop_task
    )
    
    trace.append(chef_reasoning)
    trace.append(shop_reasoning)

    # Execution simulation
    timeline, nutrition, _, sim_reasonings = await simulate_execution(
        request.dish, request.matched_ingredients
    )
    
    trace.extend(sim_reasonings)
    
    # Extract raw models
    timeline_model = timeline
    nutrition_model = nutrition

    # Phase 5 — Firebase actions (run in parallel)
    quantities_used = {
        i: "unspecified" for i in request.matched_ingredients
    }

    (plan_result,
     pantry_result,
     log_result,
     notif_result,
     snapshot) = await asyncio.gather(
        write_cooking_plan(uid, session_id, {
            "dish": request.dish,
            "chef_guide": chef_guide.model_dump() if hasattr(chef_guide, 'model_dump') else {},
            "cooking_timeline": timeline_model.model_dump() if hasattr(timeline_model, 'model_dump') else {},
            "nutrition": nutrition_model.model_dump() if hasattr(nutrition_model, 'model_dump') else {},
            "shopping_plan": shopping_plan.model_dump() if hasattr(shopping_plan, 'model_dump') else {},
            "language": request.language or "roman_urdu"
        }),
        decrement_pantry(uid, request.matched_ingredients,
                         quantities_used),
        create_cooking_log(
            uid, session_id, request.dish,
            request.matched_ingredients,
            timeline_model.total_time_minutes if hasattr(timeline_model, 'total_time_minutes') else 50,
            nutrition_model.model_dump().get("per_serving", {}) if hasattr(nutrition_model, 'model_dump') else {}
        ),
        schedule_notification(
            fcm_token, request.dish, session_id,
            timeline_model.total_time_minutes if hasattr(timeline_model, 'total_time_minutes') else 50,
            request.language or "roman_urdu"
        ),
        build_state_snapshot(
            uid, request.matched_ingredients, request.dish
        )
    )

    # Collect all trace entries
    trace.extend([
        plan_result.get("trace", ""),
        pantry_result.get("trace", ""),
        log_result.get("trace", ""),
        notif_result.get("trace", ""),
        snapshot.get("trace", ""),
    ])

    return Phase2Response(
        session_id=session_id,
        dish=request.dish,
        phase1_summary=request.phase1_summary,
        chef_guide=chef_guide,
        shopping_plan=shopping_plan,
        cooking_timeline=timeline_model,
        nutrition=nutrition_model,
        firebase_actions={
            "cooking_plan_written": plan_result.get("success", False),
            "pantry_updated": pantry_result.get("success", False),
            "notification_scheduled": notif_result.get("success", False),
            "cooking_log_created": log_result.get("success", False),
            "state_snapshot": snapshot
        },
        reasoning_trace=trace
    )

@app.post("/api/v1/search", response_model=SearchResponse)
async def search_recipes(request: SearchRequest):
    """
    Phase 3 — Search Fetcher Agent.
    Runs only on explicit user request.
    Fetches Google + YouTube results in parallel, returns AI summary.
    """
    trace = []
    trace.append(f"Search Fetcher: Query received — '{request.query}'")
    
    google_task = asyncio.create_task(fetch_google_results(request.query, request.max_results))
    youtube_task = asyncio.create_task(fetch_youtube_results(request.query, request.max_results))
    
    google_results, youtube_results = await asyncio.gather(
        google_task, youtube_task, return_exceptions=True
    )
    
    # Handle partial failures gracefully
    if isinstance(google_results, Exception):
        google_results = []
        trace.append("Search Fetcher: Google search unavailable — skipped")
    else:
        trace.append(f"Search Fetcher: Google search returned {len(google_results)} results")
    
    if isinstance(youtube_results, Exception):
        youtube_results = []
        trace.append("Search Fetcher: YouTube search unavailable — skipped")
    else:
        trace.append(f"Search Fetcher: YouTube search returned {len(youtube_results)} results")
    
    # Only summarise if we have Google results
    ai_summary = None
    if google_results:
        try:
            ai_summary = await generate_search_summary(
                request.query, google_results[0]
            )
            trace.append("Search Fetcher: AI summary generated from top Google result")
        except Exception as e:
            trace.append(f"Search Fetcher: AI summary generation failed: {e}")
    
    return SearchResponse(
        query=request.query,
        google_results=google_results,
        youtube_results=youtube_results,
        ai_summary=ai_summary,
        reasoning_trace=trace
    )
