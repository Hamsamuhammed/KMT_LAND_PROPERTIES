import pandas as pd

def import_properties_from_csv(filepath):
    df = pd.read_csv(filepath)
    # هنا يمكنك معالجة البيانات المستوردة
    return df.to_dict(orient="records")
