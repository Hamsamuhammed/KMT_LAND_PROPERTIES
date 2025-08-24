"""
Upload CSV to Meta Custom Audience (basic).
Env: META_ACCESS_TOKEN, META_AD_ACCOUNT_ID
"""
import os, sys, requests

CSV_PATH="exports/facebook_custom_audience.csv"

def main():
    token=os.environ.get("META_ACCESS_TOKEN")
    account=os.environ.get("META_AD_ACCOUNT_ID")
    if not token or not account:
        print("ERROR: missing META_ACCESS_TOKEN or META_AD_ACCOUNT_ID", file=sys.stderr); sys.exit(2)
    if not os.path.exists(CSV_PATH):
        print("ERROR: CSV not found", file=sys.stderr); sys.exit(3)

    url=f"https://graph.facebook.com/v20.0/act_{account}/customaudiences"
    params={
        "access_token":token,
        "name":"Aqario Audience Upload",
        "subtype":"CUSTOM",
        "customer_file_source":"USER_PROVIDED_ONLY"
    }
    resp=requests.post(url,data=params)
    print(resp.text)
    sys.exit(0)

if __name__=="__main__": main()
