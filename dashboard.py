import streamlit as st
from app.services import (
    user_service, property_service, rent_service, ai_service, social_service,
    notifier_service, backup_service, sms_service, whatsapp_service,
    telegram_service, payment_service, reports_service
)
from app.utils import google_drive_backup, ai_tools

st.set_page_config(page_title="KMT Land Dashboard", layout="wide")

st.title("لوحة إدارة KMT Land Properties")
st.markdown("كل وحدات النظام في مكان واحد – إدارة ذكية – تحديث لحظي – تحكم كامل 🤖")

tabs = st.tabs([
    "المستخدمين", "العقارات", "الإيجارات", "الذكاء الاصطناعي", "السوشيال", "الإشعارات",
    "النسخ الاحتياطي", "SMS", "واتساب", "تليجرام", "الدفع", "التقارير", "إعدادات"
])

with tabs[0]:
    st.header("إدارة المستخدمين")
    users = user_service.get_all_users()
    st.dataframe(users)
    st.button("إضافة مستخدم جديد", on_click=user_service.add_user_form)

with tabs[1]:
    st.header("إدارة العقارات")
    properties = property_service.get_all_properties()
    st.dataframe(properties)
    st.button("إضافة عقار", on_click=property_service.add_property_form)

with tabs[2]:
    st.header("إدارة الإيجارات")
    rents = rent_service.get_all_rents()
    st.dataframe(rents)
    st.button("إضافة إيجار", on_click=rent_service.add_rent_form)

with tabs[3]:
    st.header("أدوات الذكاء الاصطناعي")
    st.text_area("Prompt", key="ai_prompt")
    if st.button("شغل AI الآن"):
        result = ai_service.ask_ai(st.session_state["ai_prompt"])
        st.write(result)

with tabs[4]:
    st.header("إدارة السوشيال")
    st.button("جدولة منشور على الفيسبوك", on_click=social_service.schedule_facebook_post)
    st.button("جدولة ريلز على انستجرام", on_click=social_service.schedule_instagram_reel)

with tabs[5]:
    st.header("إشعارات وتنبيهات")
    st.button("إرسال إشعار واتساب", on_click=notifier_service.send_whatsapp)
    st.button("إرسال SMS", on_click=notifier_service.send_sms)
    st.button("إرسال تليجرام", on_click=notifier_service.send_telegram)
    st.button("إرسال بريد إلكتروني", on_click=notifier_service.send_email)

with tabs[6]:
    st.header("النسخ الاحتياطي")
    st.button("Backup Now (Google Drive)", on_click=backup_service.backup_to_drive)
    st.button("Backup Now (Telegram)", on_click=backup_service.backup_to_telegram)

with tabs[7]:
    st.header("SMS")
    st.text_input("رقم الجوال")
    st.text_area("الرسالة")
    st.button("إرسال SMS", on_click=sms_service.send_sms)

with tabs[8]:
    st.header("واتساب")
    st.text_input("رقم الواتساب")
    st.text_area("الرسالة")
    st.button("إرسال واتساب", on_click=whatsapp_service.send_whatsapp)

with tabs[9]:
    st.header("تليجرام")
    st.text_input("تليجرام شات ID")
    st.text_area("الرسالة")
    st.button("إرسال تليجرام", on_click=telegram_service.send_telegram)

with tabs[10]:
    st.header("إدارة الدفع")
    st.button("إنشاء فاتورة دفع", on_click=payment_service.create_invoice)
    st.button("عرض كل المدفوعات", on_click=payment_service.show_payments)

with tabs[11]:
    st.header("التقارير")
    st.button("عرض تقرير العملاء", on_click=reports_service.show_users_report)
    st.button("عرض تقرير العقارات", on_click=reports_service.show_properties_report)

with tabs[12]:
    st.header("الإعدادات")
    st.write("اضبط كل إعدادات المنصة من هنا.")
    st.button("تحديث الإعدادات", on_click=backup_service.update_settings)
