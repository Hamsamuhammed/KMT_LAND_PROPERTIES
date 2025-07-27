def stats_summary(projects):
    stats = {}
    for p in projects:
        stats[p["area"]] = stats.get(p["area"], 0) + 1
    return stats
