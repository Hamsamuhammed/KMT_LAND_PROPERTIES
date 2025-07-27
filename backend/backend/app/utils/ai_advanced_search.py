def smart_search(properties, query):
    # بحث ذكي بالذكاء الاصطناعي
    return [p for p in properties if query.lower() in str(p).lower()]
