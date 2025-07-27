# backend/utils/stats_dashboard.py

def get_main_stats(properties, users, offers):
    return {
        "إجمالي العقارات": len(properties),
        "إجمالي العملاء": len(users),
        "عدد العروض النشطة": sum(1 for o in offers if o.get("active")),
    }

def area_distribution(properties):
    areas = {}
    for p in properties:
        a = p.get("area")
        areas[a] = areas.get(a, 0) + 1
    return areas

def meter_price_distribution(properties):
    # تجمع الأسعار وتقسم على العدد بكل منطقة
    prices = {}
    counts = {}
    for p in properties:
        a = p.get("area")
        prices[a] = prices.get(a, 0) + p.get("price", 0)
        counts[a] = counts.get(a, 0) + 1
    avg = {a: round(prices[a] / counts[a]) for a in prices}
    return avg

def offer_distribution(offers):
    # احسب العروض النشطة وغير النشطة
    active = sum(1 for o in offers if o.get("active"))
    inactive = len(offers) - active
    return {"نشطة": active, "غير نشطة": inactive}

def client_interest(users):
    interests = {}
    for u in users:
        i = u.get("interest")
        interests[i] = interests.get(i, 0) + 1
    return interests
