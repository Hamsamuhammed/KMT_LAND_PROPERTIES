def list_clients():
    # ربط فعلي بجدول العملاء في الداتابيز أو CRM خارجي
    # Stub: بيانات وهمية، يمكن ربطه لاحقًا بقاعدة البيانات الفعلية
    return [{"id": 1, "name": "عميل ذكي", "status": "VIP"}]

def add_client(data):
    # Stub: إضافة عميل جديد لقاعدة البيانات أو CRM
    return {"msg": f"تم إضافة العميل: {data.get('name', 'بدون اسم')}"}
