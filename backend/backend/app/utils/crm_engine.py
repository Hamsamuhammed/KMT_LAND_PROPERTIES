def calculate_lead_score(property_data, client_data):
    """حساب نقاط العميل المحتمل بشكل ذكي"""
    score = 0
    if property_data.get("budget") and client_data.get("expected_budget"):
        diff = abs(property_data["budget"] - client_data["expected_budget"])
        if diff < 20000:
            score += 40
    if property_data.get("location") == client_data.get("preferred_location"):
        score += 40
    if property_data.get("type") == client_data.get("interest_type"):
        score += 20
    return min(100, score)
