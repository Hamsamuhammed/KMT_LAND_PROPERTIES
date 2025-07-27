# ai_marketing_copy.py — توليد أوصاف ونصوص تسويقية تلقائيًا بالعربي أو الإنجليزي
import random

MARKETING_TEMPLATES = [
    "امتلك الآن {type} في قلب {area} بسعر مميز فقط {price} جنيه! تواصل معنا.",
    "عقار للبيع: {desc} — موقع متميز ومساحات متعددة.",
    "فرصة لن تتكرر: {desc} — احجز وحدتك اليوم."
]

def generate_marketing_copy(desc, price=""):
    template = random.choice(MARKETING_TEMPLATES)
    return template.format(type="شقة/فيلا", area="التجمع", price=price, desc=desc)
