import requests
import json

base_url = "http://127.0.0.1:8000"

print("--- Running Phase 3: Search Fetcher ---")
r = requests.post(f"{base_url}/api/v1/search", json={
    "query": "Chicken Karahi recipe",
    "query_language": "English",
    "search_types": ["google", "youtube"],
    "max_results": 5,
    "user_preference": "quick and authentic Pakistani"
})

print("Status Code:", r.status_code)
try:
    print("Response:", json.dumps(r.json(), indent=2))
except Exception as e:
    print("Response:", r.text)
