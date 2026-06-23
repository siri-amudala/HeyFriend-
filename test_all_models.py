import urllib.request
import json
import urllib.error

api_key = "GEMINI_API_KEY"
models_to_test = [
    "gemini-2.5-flash",
    "gemini-2.0-flash",
    "gemini-2.0-flash-lite",
    "gemini-3.5-flash",
    "gemini-3.1-flash-lite",
    "gemini-flash-latest",
    "gemini-pro-latest",
    "gemini-2.5-flash-lite"
]

for model in models_to_test:
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"
    headers = {"Content-Type": "application/json"}
    body = {
        "contents": [{
            "parts": [{"text": "Hi"}]
        }]
    }
    req = urllib.request.Request(url, data=json.dumps(body).encode('utf-8'), headers=headers, method='POST')
    
    print(f"Testing {model}...")
    try:
        with urllib.request.urlopen(req) as response:
            html = response.read().decode('utf-8')
            res_json = json.loads(html)
            print(f"  -> SUCCESS! Response: {res_json['candidates'][0]['content']['parts'][0]['text'].strip()}")
    except urllib.error.HTTPError as e:
        print(f"  -> HTTP Error Code: {e.code}")
        try:
            err_body = e.read().decode('utf-8')
            err_json = json.loads(err_body)
            print(f"  -> Message: {err_json['error']['message']}")
        except Exception:
            print("  -> Could not parse error body")
    except Exception as e:
        print(f"  -> Generic Error: {e}")
    print("-" * 50)
