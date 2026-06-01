import requests
import json

base_url = "http://127.0.0.1:8000"

print("--- Running Phase 1 ---")
r1 = requests.post(f"{base_url}/api/v1/recommend", json={
    "user_id": "test_user",
    "input_text": "Mere paas chicken, dahi, tamatar, adrak, lehsan aur pyaz hai"
})

phase1_data = r1.json()
print("Phase 1 Output:", json.dumps(phase1_data, indent=2))

print("\n--- Running Phase 2 ---")
if phase1_data.get("recommendations", {}).get("recommendations"):
    top_dish = phase1_data["recommendations"]["recommendations"][0]["dish"]
    
    r2 = requests.post(f"{base_url}/api/v1/plan", json={
        "user_id": "test_user",
        "session_id": phase1_data["session_id"],
        "selected_dish": top_dish,
        "phase1_data": phase1_data
    })
    
    print("Phase 2 Output:", json.dumps(r2.json(), indent=2))
else:
    print("No recommendations from Phase 1")
