import pandas as pd

def export_properties_to_csv(properties, file_path="backend/exports/properties_export.csv"):
    """تصدير العقارات إلى ملف CSV"""
    df = pd.DataFrame(properties)
    df.to_csv(file_path, index=False)
    return file_path
