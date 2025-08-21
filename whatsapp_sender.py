import requests
import os
import re
import time
import logging
from typing import Optional, Dict, Any

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Get environment variables
token = os.getenv("WHATSAPP_API_TOKEN")
phone_id = os.getenv("WHATSAPP_PHONE_ID")

# Validate required environment variables
if not token:
    raise ValueError("WHATSAPP_API_TOKEN environment variable is required")
if not phone_id:
    raise ValueError("WHATSAPP_PHONE_ID environment variable is required")

# Rate limiting: WhatsApp allows max 1000 messages per day
RATE_LIMIT_DELAY = 1  # seconds between messages
last_message_time = 0

def validate_phone_number(phone: str) -> bool:
    """Validate phone number format for WhatsApp."""
    # Remove any non-digit characters
    clean_phone = re.sub(r'\D', '', phone)
    
    # Check if it's a valid international format
    if clean_phone.startswith('0'):
        # Convert Egyptian local format to international
        clean_phone = '20' + clean_phone[1:]
    
    # Validate length (should be 10-15 digits)
    if len(clean_phone) < 10 or len(clean_phone) > 15:
        return False
    
    # Check if it starts with a valid country code
    if not clean_phone.startswith(('1', '20', '44', '33', '49', '81', '86', '91')):
        return False
    
    return True

def validate_message(message: str) -> bool:
    """Validate message content."""
    if not message or not message.strip():
        return False
    
    # Check message length (WhatsApp limit is 4096 characters)
    if len(message) > 4096:
        return False
    
    # Check for potentially harmful content
    harmful_patterns = [
        r'<script',
        r'javascript:',
        r'data:text/html',
        r'vbscript:',
        r'onload=',
        r'onerror='
    ]
    
    for pattern in harmful_patterns:
        if re.search(pattern, message, re.IGNORECASE):
            return False
    
    return True

def rate_limit():
    """Implement rate limiting to avoid hitting WhatsApp API limits."""
    global last_message_time
    current_time = time.time()
    time_since_last = current_time - last_message_time
    if time_since_last < RATE_LIMIT_DELAY:
        sleep_time = RATE_LIMIT_DELAY - time_since_last
        logger.info(f"Rate limiting: waiting {sleep_time:.1f} seconds")
        time.sleep(sleep_time)
    last_message_time = current_time

def send_whatsapp(phone: str, message: str) -> Dict[str, Any]:
    """
    Send WhatsApp message with validation and error handling.
    
    Args:
        phone: Phone number in international format
        message: Message content
        
    Returns:
        Dict containing success status and response data
    """
    try:
        # Input validation
        if not validate_phone_number(phone):
            error_msg = f"Invalid phone number format: {phone}"
            logger.error(error_msg)
            return {"success": False, "error": error_msg}
        
        if not validate_message(message):
            error_msg = "Invalid message content or length"
            logger.error(error_msg)
            return {"success": False, "error": error_msg}
        
        # Rate limiting
        rate_limit()
        
        # Prepare request
        url = f"https://graph.facebook.com/v19.0/{phone_id}/messages"
        headers = {
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json"
        }
        
        # Clean phone number for API
        clean_phone = re.sub(r'\D', '', phone)
        if clean_phone.startswith('0'):
            clean_phone = '20' + clean_phone[1:]
        
        data = {
            "messaging_product": "whatsapp",
            "to": clean_phone,
            "type": "text",
            "text": {"body": message.strip()}
        }
        
        # Send request with timeout
        response = requests.post(
            url, 
            headers=headers, 
            json=data, 
            timeout=30
        )
        
        # Handle response
        if response.status_code == 200:
            result = response.json()
            if result.get("messages") and result["messages"][0].get("id"):
                logger.info(f"WhatsApp message sent successfully to {clean_phone}")
                return {
                    "success": True,
                    "message_id": result["messages"][0]["id"],
                    "phone": clean_phone
                }
            else:
                error_msg = f"WhatsApp API error: {result.get('error', 'Unknown error')}"
                logger.error(error_msg)
                return {"success": False, "error": error_msg}
        else:
            error_msg = f"HTTP {response.status_code}: {response.text}"
            logger.error(error_msg)
            return {"success": False, "error": error_msg}
            
    except requests.exceptions.Timeout:
        error_msg = "Request timeout - WhatsApp API is slow to respond"
        logger.error(error_msg)
        return {"success": False, "error": error_msg}
    except requests.exceptions.RequestException as e:
        error_msg = f"Network error: {str(e)}"
        logger.error(error_msg)
        return {"success": False, "error": error_msg}
    except Exception as e:
        error_msg = f"Unexpected error: {str(e)}"
        logger.error(error_msg)
        return {"success": False, "error": error_msg}

# Example usage and testing
if __name__ == "__main__":
    # Test with valid data
    test_phone = "01234567890"  # Egyptian format
    test_message = "Hello from WhatsApp API test!"
    
    result = send_whatsapp(test_phone, test_message)
    print(f"Result: {result}")
