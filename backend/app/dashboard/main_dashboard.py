import streamlit as st
import pandas as pd

st.title("KMT Land Properties – Dashboard")
st.markdown("### منصة إدارة وتحليل عقاري ذكي 🏠")

# مثال: عرض عقارات مسجلة
df = pd.DataFrame([
    {"ID": 1, "العنوان": "شقة في التجمع", "السعر": 2200000},
    {"ID": 2, "العنوان": "فيلا بالشيخ زايد", "السعر": 6500000}
])
st.write(df)

st.markdown("**كل الحقوق محفوظة © 2025 KMT Land Properties**")
