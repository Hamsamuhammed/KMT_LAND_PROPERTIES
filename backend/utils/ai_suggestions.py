import random
from .areas import get_area_price

def predict_price(area, location):
    score = get_area_price(location)
    noise = random.randint(-2000, 3000)
    price = max(100000, int(area * score + noise))
    return price

def smart_recommendation(client_type, area, location):
    tips = [
        f"أفضل المناطق حاليًا للاستثمار: {location}.",
        "نرشح الدفع بالتقسيط إذا كنت بتدور على أمان مالي.",
        "تابع العروض الحصرية دائمًا من خلال البوت أو الإيميل.",
        f"للمساحات {area}م، ممكن يكون فيه مفاجآت بالسعر في {location}!"
    ]
    base = f"تحليل {client_type} لمنطقة {location} بمساحة {area}م: "
    return base + random.choice(tips)
