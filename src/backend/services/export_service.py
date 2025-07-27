import pandas as pd

def export_properties():
    # Stub: هنا بنجيب البيانات من DB
    df = pd.DataFrame([
        {"id": 1, "address": "شقة التجمع", "price": 2200000},
        {"id": 2, "address": "فيلا زايد", "price": 6500000}
    ])
    df.to_csv("backups/exported_properties.csv", index=False)
    return {"file": "backups/exported_properties.csv", "msg": "تم التصدير بنجاح"}

def export_clients():
    df = pd.DataFrame([
        {"id": 1, "name": "عميل ذكي", "status": "VIP"},
        {"id": 2, "name": "عميل جديد", "status": "جديد"}
    ])
    df.to_csv("backups/exported_clients.csv", index=False)
    return {"file": "backups/exported_clients.csv", "msg": "تم التصدير بنجاح"}
