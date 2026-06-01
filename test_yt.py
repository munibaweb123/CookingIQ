import requests
import json

YOUTUBE_API_KEY = "AIzaSyDUj5oRYNGfNF6wgaakC9a5zhN66DmxIw4"

url = "https://www.googleapis.com/youtube/v3/search"
params = {
    "key": YOUTUBE_API_KEY,
    "q": "Chicken Karahi Pakistani recipe",
    "part": "snippet",
    "type": "video",
    "maxResults": 2,
    "relevanceLanguage": "ur",
    "regionCode": "PK"
}
resp = requests.get(url, params=params)
print("YouTube Search Code:", resp.status_code)
if resp.status_code == 200:
    print("YouTube Search Success!")
else:
    print("YouTube Error:", resp.text)
