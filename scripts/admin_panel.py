import streamlit as st
import os
from scripts.ai_chat import chat_ai

st.set_page_config(page_title="AREVA Admin Panel", layout="wide")
st.title("لوحة إدارة AREVA")

if st.button("عمل نسخة Backup الآن"):
    os.system("bash scripts/backup.sh")
    st.success("تم عمل نسخة احتياطية")

if st.button("تشغيل الصيانة التلقائية"):
    os.system("python3 scripts/auto_update.py")
    st.info("تم التحديث بنجاح!")

q = st.text_input("اسأل الذكاء الصناعي العقاري (AI Chatbot):")
if q:
    st.write(chat_ai(q))

st.header("System Logs")
if os.path.exists("logs/security.log"):
    with open("logs/security.log") as log:
        st.code(log.read())
if os.path.exists("logs/app.log"):
    with open("logs/app.log") as log:
        st.code(log.read())
