import streamlit as st
import subprocess

st.title("لوحة إدارة KMT Land Properties")
if st.button("تشغيل صيانة شاملة تلقائيًا 🛠️"):
    result = subprocess.run(["bash", "backend/scripts/super_maintenance.sh"], capture_output=True, text=True)
    st.code(result.stdout)
    st.success("انتهت الصيانة! شوف فوق اللوج.")
