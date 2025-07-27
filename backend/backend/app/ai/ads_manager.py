def optimize_ads_budget(campaign_data):
    # تحليل بيانات الحملات لتخصيص الميزانية بكفاءة
    # نموذج بسيط ويمكن ربط AI أقوى
    best_channels = sorted(campaign_data, key=lambda x: x['roi'], reverse=True)
    return best_channels[:3]
