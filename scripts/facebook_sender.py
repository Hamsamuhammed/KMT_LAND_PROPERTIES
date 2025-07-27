import sys
import requests

if len(sys.argv) < 4:
    print("Usage: python3 facebook_sender.py <access_token> <page_id> <message>")
    sys.exit(1)

access_token = sys.argv[1]
page_id = sys.argv[2]
message = sys.argv[3]

url = f"https://graph.facebook.com/{page_id}/feed"
params = {
    "message": message,
    "access_token": access_token
}
r = requests.post(url, params=params)
print(r.json())
