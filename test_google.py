import requests
import json

GOOGLE_API_KEY = "AIzaSyCOECMSCR1lvX3s8kYxkGoF_cURK91C02U"
GOOGLE_CX = "339e53f11eb084d4b"

url = "https://www.googleapis.com/customsearch/v1"
params = {
    "key": GOOGLE_API_KEY,
    "cx": GOOGLE_CX,
    "q": "Chicken Karahi Pakistani recipe",
    "num": 2
}
resp = requests.get(url, params=params)
print("Google Search Code:", resp.status_code)
if resp.status_code == 200:
    print("Google Search Success!")
else:
    print("Google Error:", resp.text)
