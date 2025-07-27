# مثال: Stub يمكن تعديله لأي Gateway مثل Fawry, Stripe, Paymob
def initiate_payment(data):
    # من هنا يتم التعامل مع Gateway حقيقي وربطه بالحساب
    return {"msg": "تم استلام بيانات الدفع وسيتم تأكيد العملية تلقائيًا"}

def confirm_payment(data):
    # عملية تأكيد الدفع الفعلية
    return {"msg": "تم تأكيد الدفع بنجاح وحفظ العملية"}
