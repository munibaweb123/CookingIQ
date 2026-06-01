import requests
import json

base_url = "http://127.0.0.1:8000"

print("--- Running Phase 1 ---")
r1 = requests.post(f"{base_url}/api/v1/recommend", json={
    "user_id": "test_user",
    "input_text": "Mere paas chicken hai"
})
phase1_data = r1.json()

print("\n--- Running Phase 2 with Invalid Dish ---")
r2 = requests.post(f"{base_url}/api/v1/plan", json={
    "user_id": "test_user",
    "session_id": phase1_data["session_id"],
    "selected_dish": "Pizza",
    "phase1_data": phase1_data
})

print("Status Code:", r2.status_code)
print("Response:", r2.text)
