# admin_panel.py
"""
لوحة تحكم ذكية سريعة لإدارة عقارات وCRM AREVA PROPERTY
- إضافة عقار/عميل
- عرض البيانات
- رفع صور وفيديوهات
- جدولة نشر سريع
"""

import streamlit as st
import requests
import os

# إعداد الاتصال بالـ API
API_URL = os.getenv("AREVA_API_URL", "http://localhost:8000")

st.set_page_config(page_title="AREVA Admin Panel", layout="wide")
st.title("لوحة تحكم AREVA العقارية الذكية")

# --- إضافة عقار ---
st.header("إضافة عقار جديد")
with st.form("add_property"):
    title = st.text_input("عنوان العقار")
    description = st.text_area("الوصف")
    price = st.number_input("السعر", min_value=0.0)
    location = st.text_input("الموقع")
    submitted = st.form_submit_button("إضافة")

    if submitted and title and price and location:
        data = {
            "title": title,
            "description": description,
            "price": price,
            "location": location
        }
        r = requests.post(f"{API_URL}/properties/", json=data)
        if r.status_code == 200 or r.status_code == 201:
            st.success("تمت إضافة العقار بنجاح!")
        else:
            st.error("حدث خطأ أثناء الإضافة.")

# --- عرض العقارات ---
st.header("قائمة العقارات")
if st.button("تحديث القائمة"):
    props = requests.get(f"{API_URL}/properties/").json()
    for prop in props:
        st.write(f"{prop['id']} - {prop['title']} - {prop['price']} - {prop['location']}")

# --- إضافة عميل جديد (CRM Lead) ---
st.header("إضافة عميل (Lead) جديد")
with st.form("add_lead"):
    name = st.text_input("اسم العميل")
    phone = st.text_input("موبايل العميل")
    email = st.text_input("الإيميل (اختياري)")
    budget_min = st.number_input("الميزانية من", min_value=0.0)
    budget_max = st.number_input("الميزانية إلى", min_value=0.0)
    source = st.text_input("مصدر العميل (مثلاً: Facebook, OLX...)")
    submitted_lead = st.form_submit_button("إضافة عميل")

    if submitted_lead and name and phone:
        data = {
            "name": name,
            "phone": phone,
            "email": email,
            "budget_min": budget_min,
            "budget_max": budget_max,
            "source": source
        }
        r = requests.post(f"{API_URL}/crm/", json=data)
        if r.status_code == 200 or r.status_code == 201:
            st.success("تمت إضافة العميل بنجاح!")
        else:
            st.error("حدث خطأ أثناء الإضافة.")

# --- رفع صور أو فيديوهات ---
st.header("رفع صورة/فيديو عقار")
uploaded_file = st.file_uploader("اختر صورة أو فيديو")
if uploaded_file is not None:
    # هنجهز API لرفع الملفات لاحقاً، مؤقتاً بنحفظ محلياً
    with open(f"data/{uploaded_file.name}", "wb") as f:
        f.write(uploaded_file.getbuffer())
    st.success("تم رفع الملف! (مؤقتاً، سيتم ربطه مع الـ API لاحقاً)")

st.info("**تقدر تدير كل حاجة وتضيف أكواد الذكاء الصناعي والنشر هنا أوتوماتيك بعد خطوة البناء**.")
