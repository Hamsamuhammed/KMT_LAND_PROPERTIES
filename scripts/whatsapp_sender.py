import sys

if len(sys.argv) < 3:
    print("Usage: python3 whatsapp_sender.py <phone_number> <message>")
    sys.exit(1)

phone = sys.argv[1]
message = sys.argv[2]
url = f"https://wa.me/{phone}?text={message.replace(' ', '%20')}"
print(url)  # ده هيطبعلك الرابط اللي تفتحيه بنفسك
