import pandas as pd

async def import_properties(file):
    df = pd.read_csv(file.file)
    # من هنا ربط مع DB وإضافة كل عقار
    return {"msg": f"تم استيراد {len(df)} عقار/وحدة بنجاح!"}

async def import_clients(file):
    df = pd.read_csv(file.file)
    # من هنا ربط مع DB وإضافة كل عميل
    return {"msg": f"تم استيراد {len(df)} عميل بنجاح!"}
