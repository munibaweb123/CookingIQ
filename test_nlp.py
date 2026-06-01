import requests
import json
import sys

# Fix encoding issue for Windows terminal printing Urdu characters
sys.stdout.reconfigure(encoding='utf-8')

base_url = "http://127.0.0.1:8000"

TEST_INPUTS = [
    # Roman Urdu
    "Mere paas chicken, dahi, tamatar aur adrak hai",
    # Urdu script
    "میرے پاس مرغی، دہی اور ٹماٹر ہیں",
    # English
    "I have chicken, yogurt, tomatoes, ginger and garlic",
    # Mixed
    "I have chicken aur tamatar bhi hai, thori si dahi bhi",
    # Quantity expressions
    "Aadha kilo murgh, do teen tamatar, thori si dahi",
    # Typos / variations
    "murghi, tamaatar, piyaz, lehsun, adarak",
]

for idx, user_input in enumerate(TEST_INPUTS, 1):
    print(f"\n--- Testing Input {idx}: {user_input} ---")
    r = requests.post(f"{base_url}/api/v1/recommend", json={
        "user_id": "test_user_nlp",
        "input_text": user_input
    })
    
    if r.status_code == 200:
        data = r.json()
        print("Language:", data.get("language_processing", {}).get("detected_language"))
        print("Response Language:", data.get("response_strings", {}).get("response_language"))
        print("Normalised Ingredients:", json.dumps(data.get("language_processing", {}).get("normalised_ingredients", []), indent=2))
        print("Top Recommendation Message:", data.get("response_strings", {}).get("top_dish_message"))
    else:
        print("Error:", r.status_code, r.text)
