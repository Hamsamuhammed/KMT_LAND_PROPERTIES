import streamlit as st
import requests

st.set_page_config(page_title="AREVA Admin Panel", layout="wide")
st.title("لوحة إدارة منصة AREVA العقارية 👑")

menu = ["الرئيسية", "المستخدمين", "العقارات", "AI Chat", "Backup", "إعدادات"]
choice = st.sidebar.selectbox("اختر القائمة", menu)

if choice == "الرئيسية":
    st.success("أهلاً بك في لوحة الإدارة الذكية! 🚀")
elif choice == "المستخدمين":
    st.header("إدارة المستخدمين")
    st.write("هنا يمكنك إضافة/حذف المستخدمين (سيتم الربط مستقبلاً مع API).")
elif choice == "العقارات":
    st.header("إدارة العقارات")
    st.write("هنا تظهر العقارات المسجلة (سيتم الربط مستقبلاً مع API).")
elif choice == "Backup":
    st.header("نسخ احتياطي للبيانات")
    if st.button("Backup Now"):
        st.info("سيتم تنفيذ backup.sh تلقائياً!")
elif choice == "AI Chat":
    st.header("شات ذكاء صناعي (اسأل أي سؤال)")
    msg = st.text_area("اكتب استفسارك")
    if st.button("اسأل الذكاء الصناعي"):
        with st.spinner("جاري المعالجة..."):
            try:
                response = requests.post("http://127.0.0.1:8000/ai/chat", params={"msg": msg})
                st.success(response.json().get("answer", "لا يوجد رد"))
            except Exception as e:
                st.error(f"AI Chat Error: {e}")
elif choice == "إعدادات":
    st.header("إعدادات متقدمة")
    st.write("هنا يتم الربط مع .env وقاعدة البيانات والتوكنات.")

st.markdown("---\n<small>AREVA © 2025</small>", unsafe_allow_html=True)
