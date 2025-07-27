from .areas import areas

def location_to_score(location: str) -> int:
    return areas.get(location, 15000)  # افتراضي 15 ألف لو مش موجود
