# scripts/telegram_publisher.py
"""
سكربت نشر تلقائي للعقارات أو الرسائل على قناة/جروب Telegram عبر Bot
- يدعم الصور والنصوص والجدولة البسيطة
"""

import os
import requests
import time
from typing import Optional, Dict, Any
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def get_required_env_var(var_name: str) -> str:
    """Get required environment variable or raise error."""
    value = os.getenv(var_name)
    if not value:
        raise ValueError(f"Required environment variable {var_name} is not set")
    return value

# Get required environment variables
try:
    TELEGRAM_BOT_TOKEN = get_required_env_var("TELEGRAM_BOT_TOKEN")
    TELEGRAM_CHAT_ID = get_required_env_var("TELEGRAM_CHAT_ID")
    API_URL = get_required_env_var("AREVA_API_URL")
except ValueError as e:
    logger.error(f"Configuration error: {e}")
    exit(1)

# Rate limiting: max 20 messages per minute (Telegram limit)
RATE_LIMIT_DELAY = 3  # seconds between messages
last_message_time = 0

def rate_limit():
    """Implement rate limiting to avoid hitting Telegram API limits."""
    global last_message_time
    current_time = time.time()
    time_since_last = current_time - last_message_time
    if time_since_last < RATE_LIMIT_DELAY:
        sleep_time = RATE_LIMIT_DELAY - time_since_last
        logger.info(f"Rate limiting: waiting {sleep_time:.1f} seconds")
        time.sleep(sleep_time)
    last_message_time = time.time()

def send_message(text: str) -> bool:
    """Send text message to Telegram with error handling."""
    try:
        rate_limit()
        url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendMessage"
        payload = {"chat_id": TELEGRAM_CHAT_ID, "text": text, "parse_mode": "HTML"}
        
        response = requests.post(url, data=payload, timeout=30)
        response.raise_for_status()
        
        result = response.json()
        if result.get("ok"):
            logger.info("Message sent successfully")
            return True
        else:
            logger.error(f"Telegram API error: {result.get('description', 'Unknown error')}")
            return False
            
    except requests.exceptions.RequestException as e:
        logger.error(f"Network error sending message: {e}")
        return False
    except Exception as e:
        logger.error(f"Unexpected error sending message: {e}")
        return False

def send_photo(photo_path: str, caption: str = "") -> bool:
    """Send photo to Telegram with error handling."""
    try:
        if not os.path.exists(photo_path):
            logger.error(f"Photo file not found: {photo_path}")
            return False
            
        rate_limit()
        url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendPhoto"
        
        with open(photo_path, "rb") as photo:
            files = {"photo": photo}
            data = {"chat_id": TELEGRAM_CHAT_ID, "caption": caption}
            
            response = requests.post(url, files=files, data=data, timeout=60)
            response.raise_for_status()
            
            result = response.json()
            if result.get("ok"):
                logger.info("Photo sent successfully")
                return True
            else:
                logger.error(f"Telegram API error: {result.get('description', 'Unknown error')}")
                return False
                
    except FileNotFoundError:
        logger.error(f"Photo file not found: {photo_path}")
        return False
    except requests.exceptions.RequestException as e:
        logger.error(f"Network error sending photo: {e}")
        return False
    except Exception as e:
        logger.error(f"Unexpected error sending photo: {e}")
        return False

def publish_latest_property() -> bool:
    """Publish latest property with error handling."""
    try:
        response = requests.get(f"{API_URL}/properties/", timeout=30)
        response.raise_for_status()
        
        props = response.json()
        if not props:
            logger.info("No properties found to publish")
            return True
            
        prop = props[-1]
        
        # Validate required fields
        required_fields = ['title', 'price', 'location', 'description']
        for field in required_fields:
            if field not in prop or not prop[field]:
                logger.error(f"Property missing required field: {field}")
                return False
        
        msg = f"""<b>{prop['title']}</b>
السعر: {prop['price']}
الموقع: {prop['location']}
{prop['description']}
"""
        
        success = send_message(msg)
        if success and 'image' in prop and prop['image']:
            # Send photo if available
            send_photo(prop['image'], caption=prop['title'])
            
        return success
        
    except requests.exceptions.RequestException as e:
        logger.error(f"Error fetching properties from API: {e}")
        return False
    except Exception as e:
        logger.error(f"Unexpected error publishing property: {e}")
        return False

if __name__ == "__main__":
    try:
        success = publish_latest_property()
        if success:
            print("تم النشر على تيليجرام!")
        else:
            print("فشل في النشر على تيليجرام")
            exit(1)
    except KeyboardInterrupt:
        print("\nتم إيقاف العملية بواسطة المستخدم")
        exit(0)
    except Exception as e:
        logger.error(f"Critical error: {e}")
        exit(1)
