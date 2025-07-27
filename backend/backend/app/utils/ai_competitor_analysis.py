def analyze_competitors(properties, market_data):
    """تحليل تنافسي عقاري تلقائي"""
    report = {}
    for prop in properties:
        market_avg = market_data.get(prop["location"], 0)
        report[prop["id"]] = {
            "price_vs_market": prop["price"] - market_avg,
            "is_above_market": prop["price"] > market_avg
        }
    return report
