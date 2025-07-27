# backend/utils/ai_marketing_copy.py

def generate_marketing_copy(area, property_type, offer, target, price, benefits):
    # نص تسويقي بسيط وقابل للتوسيع
    lines = []
    lines.append(f"🏡 فرصة العمر في {area}!")
    lines.append(f"{property_type} {offer['title']}")
    lines.append(offer['desc'])
    lines.append(f"السعر: {price:,} جنيه")
    lines.append(f"مميزات: {' | '.join(benefits)}")
    lines.append(f"العرض مناسب لـ: {target}")
    lines.append("اتصل الآن قبل نفاذ الوحدات! 📞")
    return "\n".join(lines)
