def recommend_property(user_profile, properties):
    # مثال بسيط: فلترة حسب الميزانية والموقع
    recommended = [prop for prop in properties
                   if prop.get("price", 0) <= user_profile.get("budget", 1e12)
                   and prop.get("location", "") == user_profile.get("location", "")]
    return recommended[:5]
