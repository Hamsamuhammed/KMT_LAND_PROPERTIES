def location_to_score(location: str) -> int:
    from .areas import areas
    return areas.get(location, 15000)  # لو المنطقة مش موجودة بيرجع 15000 تلقائي
