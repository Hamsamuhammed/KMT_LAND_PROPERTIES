import requests
import sys

def post_facebook_page(page_access_token, page_id, message):
    url = f"https://graph.facebook.com/{page_id}/feed"
    data = {"message": message, "access_token": page_access_token}
    response = requests.post(url, data=data)
    print(response.json())

if __name__ == "__main__":
    if len(sys.argv) < 4:
        print("Usage: python3 facebook_publisher.py <page_access_token> <page_id> <message>")
        sys.exit(1)
    token = sys.argv[1]
    page_id = sys.argv[2]
    msg = sys.argv[3]
    post_facebook_page(token, page_id, msg)
