import streamlit as st
import pandas as pd

from backend.utils.areas import areas
from backend.utils.ai_suggestions import predict_price, generate_offer
from backend.utils.offers import calculate_payment_options
from backend.utils.marketing_post import generate_marketing_post
from backend.utils.dashboard_stats import stats_summary

# إعداد الصفحة
st.set_page_config(page_title="KMT LAND PROPERTIES", layout="wide")
st.title("KMT LAND PROPERTIES: منصة الإدارة العقارية الذكية")

# الشريط الجانبي: للتنقل بين الأقسام
st.sidebar.header("خيارات العرض")
page = st.sidebar.selectbox(
    "اختار القسم", [
        "توقع سعر وحدة",
        "حساب القسط والمقدم",
        "توليد بوست تسويق",
        "تحليلات وإحصائيات",
        "جدول أسعار المناطق",
        "عن المنصة"
    ]
)

# بيانات مشاريع تجريبية (تقدر تجيبها من قاعدة بياناتك بعدين)
projects = [
    {"name": "مراسي", "area": "سيدي عبدالرحمن", "type": "شاليه", "price_from": 5500000, "down_payment": 550000, "installment": 40000, "years": 8, "features": ["بحر", "جولف", "موقع مميز"]},
    {"name": "هايد بارك", "area": "القاهرة الجديدة", "type": "شقة", "price_from": 3200000, "down_payment": 320000, "installment": 22000, "years": 7, "features": ["حدائق", "أمن", "مولات"]},
]

if page == "توقع سعر وحدة":
    st.subheader("🔮 توقع السعر بالذكاء الاصطناعي")
    area = st.number_input("المساحة (متر مربع)", min_value=50, max_value=1000, step=10)
    location = st.selectbox("اختار الموقع", list(areas.keys()))
    if st.button("توقّع السعر"):
        price = predict_price(area, location)
        st.success(f"💰 السعر المتوقع: {price:,} جنيه")
    if st.button("توليد عرض تسويق تلقائي"):
        offer = generate_offer(area, location)
        st.info(offer)

elif page == "حساب القسط والمقدم":
    st.subheader("💰 حاسبة القسط والمقدم")
    project_names = [p["name"] for p in projects]
    selected_project = st.selectbox("اختر مشروع", project_names)
    years = st.slider("عدد سنوات التقسيط", 1, 10, 5)
    down_percent = st.slider("نسبة المقدم", 0, 50, 10)
    proj = next(p for p in projects if p["name"] == selected_project)
    payment = calculate_payment_options(proj, years, down_percent)
    st.info(f"مقدم: {payment['down_payment']:,} جنيه | قسط شهري: {payment['installment']:,} جنيه | مدة: {payment['years']} سنة")

elif page == "توليد بوست تسويق":
    st.subheader("📣 توليد بوست تسويق عقاري تلقائي")
    selected_project = st.selectbox("اختر مشروع", [p["name"] for p in projects])
    proj = next(p for p in projects if p["name"] == selected_project)
    st.code(generate_marketing_post(proj), language="markdown")

elif page == "تحليلات وإحصائيات":
    st.subheader("📊 تحليلات وعدد المشاريع حسب المنطقة")
    summary = stats_summary(projects)
    st.bar_chart(pd.Series(summary))

elif page == "جدول أسعار المناطق":
    st.subheader("📑 أسعار المتر لكل منطقة")
    df = pd.DataFrame({"المنطقة": list(areas.keys()), "سعر المتر": list(areas.values())})
    st.dataframe(df)

elif page == "عن المنصة":
    st.header("KMT LAND PROPERTIES")
    st.write("""
    منصة عقارية ذكية شاملة:
    - كل مناطق مصر العقارية الهامة.
    - توقع أسعار ذكي.
    - حساب قسط ومقدم تلقائي.
    - توليد بوست تسويق جاهز.
    - تحليلات فورية.
    - تكامل مع Google Sheets/Telegram/WhatsApp (قريبًا).
    - دعم إدارة كل أنواع المشاريع والوحدات (شقق/فلل/محلات/مكاتب...).
    """)

# ============== END ================
