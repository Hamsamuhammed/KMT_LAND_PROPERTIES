def calculate_lead_score(property_data, user_profile):
    # نموذج تجريبي: يمكنك ربط خوارزميات أقوى أو API خارجي
    score = 0
    if property_data['price'] < user_profile.get('budget', 1e9):
        score += 50
    if property_data['location'] == user_profile.get('preferred_location'):
        score += 30
    return min(score, 100)
