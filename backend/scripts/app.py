import streamlit as st
import pandas as pd
import os

# ============ دوال مساعدة (بديل استدعاء ملفات utils في البداية) =============

AREAS = [
    "القاهرة الجديدة", "العاصمة الإدارية", "الشيخ زايد", "6 أكتوبر", "العلمين", "الشروق", "بدر",
    "الساحل الشمالي", "العين السخنة", "رأس الحكمة", "سيدي عبدالرحمن", "سيدي حنيش", "الضبعة", "مارينا", "نيو زايد"
]

# توقع سعر بسيط (للتجربة، يمكن ربط AI أو قواعد سوق)
def predict_price(area, location):
    base = 10000
    location_score = 1.5 if location in ["القاهرة الجديدة", "العاصمة الإدارية"] else 1
    return int(area * base * location_score)

def smart_recommendation(client_type, area, location):
    if client_type == "استثمار":
        return "يوصى بالمناطق عالية النمو مثل العاصمة الإدارية أو الشيخ زايد."
    if client_type == "استقرار":
        return "اختر موقع هادئ وسهل الخدمات مثل الشروق أو زايد."
    return "اختر ما يناسب ميزانيتك والموقع!"

def calculate_payment_options(proj, years, down_percent):
    down_payment = int(proj["price_from"] * down_percent / 100)
    rest = proj["price_from"] - down_payment
    installment = int(rest / (years * 12))
    return {"down_payment": down_payment, "installment": installment, "years": years}

def generate_marketing_post(proj):
    return f"فرصة رائعة: {proj['type']} في {proj['area']} بسعر يبدأ من {proj['price_from']} جنيه فقط!"

def advanced_marketing_copy(proj):
    return f"""استثمر الآن في {proj['area']}! 
    • نوع الوحدة: {proj['type']}
    • مميزات: {', '.join(proj['features'])}
    • بداية السعر: {proj['price_from']} جنيه
    تواصل معنا الآن!"""

def stats_summary(projects):
    if not projects: return {"لا يوجد مشاريع": 0}
    df = pd.DataFrame(projects)
    return df['area'].value_counts().to_dict()

def local_backup(filename="projects.json"):
    import json
    with open(filename, "w", encoding="utf-8") as f:
        json.dump(projects, f, ensure_ascii=False, indent=2)
    return filename

def send_telegram_message(token, chat_id, message):
    import requests
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    data = {"chat_id": chat_id, "text": message}
    try:
        res = requests.post(url, data=data)
        return res.ok
    except Exception as e:
        return False

def generate_pdf_report(proj):
    from fpdf import FPDF
    pdf = FPDF()
    pdf.add_page()
    pdf.set_font("Arial", size=14)
    pdf.cell(200, 10, txt="تقرير مشروع عقاري", ln=True, align="C")
    for k, v in proj.items():
        pdf.cell(200, 10, txt=f"{k}: {v}", ln=True)
    filename = f"{proj['name']}_report.pdf"
    pdf.output(filename)
    return filename

def auto_summary(text, api_key):
    return f"AI ملخص للمحتوى: {text[:60]}..."

# قاعدة بيانات مؤقتة (بدل الملفات)
if "projects" not in st.session_state:
    st.session_state["projects"] = []

projects = st.session_state["projects"]

# ============= واجهة STREAMLIT ==============

st.set_page_config(page_title="KMT Land Dashboard", layout="wide")
st.sidebar.title("لوحة تحكم KMT Land PRO")
page = st.sidebar.selectbox("اختر القسم", [
    "توقع السعر/التوصية", "العروض والمشاريع", "الحاسبة الذكية", "بوستات تسويق", "تحليل السوق",
    "بحث متقدم", "Backup/صيانة", "تقرير PDF/تلخيص", "إعدادات/Bot"
])

if "login_ok" not in st.session_state:
    st.session_state["login_ok"] = False

if not st.session_state["login_ok"]:
    pwd = st.text_input("رمز الدخول (اختياري)", type="password")
    if st.button("دخول"):
        if pwd == "1234":
            st.session_state["login_ok"] = True
            st.success("تم الدخول!")
        else:
            st.error("كلمة المرور خطأ!")
    st.stop()

if page == "توقع السعر/التوصية":
    st.title("🔮 تحليل أسعار وتوصيات ذكية")
    area = st.number_input("المساحة (متر)", min_value=50, max_value=1500, step=10)
    location = st.selectbox("اختر المنطقة", AREAS)
    client_type = st.selectbox("نوع العميل", ["استثمار", "استقرار", "فوري/تقسيط", "أخرى"])
    if st.button("توقع السعر"):
        price = predict_price(area, location)
        st.success(f"💰 السعر المتوقع: {price:,} جنيه")
        st.info(smart_recommendation(client_type, area, location))

elif page == "العروض والمشاريع":
    st.title("إدارة المشاريع والعروض")
    name = st.text_input("اسم المشروع")
    area_name = st.selectbox("المنطقة", AREAS)
    project_type = st.selectbox("نوع الوحدة", ["شقة", "فيلا", "دوبلكس", "استوديو", "محل", "مكتب", "عيادة"])
    price_from = st.number_input("السعر يبدأ من", min_value=100000, step=10000)
    down_payment = st.number_input("المقدم", min_value=10000, step=5000)
    installment = st.number_input("القسط الشهري", min_value=1000, step=1000)
    years = st.slider("عدد سنوات التقسيط", 1, 15, 8)
    features = st.text_area("مميزات المشروع (افصلهم بفاصلة)", "موقع مميز,أمن,حدائق,بحر")
    image_path = st.text_input("رابط صورة المشروع (اختياري)")

    if st.button("أضف المشروع/العرض"):
        project = {
            "name": name, "area": area_name, "type": project_type,
            "price_from": price_from, "down_payment": down_payment,
            "installment": installment, "years": years,
            "features": [f.strip() for f in features.split(',')],
            "image": image_path
        }
        projects.append(project)
        st.session_state["projects"] = projects
        st.success("✅ تم حفظ المشروع بنجاح!")

    if st.checkbox("عرض كل المشاريع والعروض"):
        df_proj = pd.DataFrame(projects)
        st.dataframe(df_proj)
        search = st.text_input("ابحث باسم المشروع/منطقة/ميزة...")
        if search:
            filtered = [
                p for p in projects if search in p['name'] or search in p['area'] or search in ','.join(p['features'])
            ]
            st.dataframe(pd.DataFrame(filtered))

elif page == "الحاسبة الذكية":
    st.title("💰 الحاسبة الذكية للأقساط والمقدم")
    if projects:
        select_proj = st.selectbox("اختر مشروع", [p["name"] for p in projects])
        proj = next(p for p in projects if p["name"] == select_proj)
        years = st.slider("عدد سنوات التقسيط", 1, 15, proj["years"])
        down_percent = st.slider("نسبة المقدم", 0, 50, 10)
        pay = calculate_payment_options(proj, years, down_percent)
        st.info(f"مقدم: {pay['down_payment']:,} | قسط شهري: {pay['installment']:,} لمدة {pay['years']} سنة")
    else:
        st.warning("لا توجد مشاريع مسجلة بعد!")

elif page == "بوستات تسويق":
    st.title("🚀 توليد بوست تسويق عقاري تلقائي")
    if projects:
        select_proj = st.selectbox("اختر مشروع", [p["name"] for p in projects])
        proj = next(p for p in projects if p["name"] == select_proj)
        if st.button("توليد بوست AI تلقائي"):
            st.code(generate_marketing_post(proj), language="markdown")
            st.code(advanced_marketing_copy(proj), language="markdown")
    else:
        st.warning("لا توجد مشاريع!")

elif page == "تحليل السوق":
    st.title("📊 تحليلات وإحصائيات السوق")
    st.subheader("توزيع المشاريع على المناطق")
    st.bar_chart(pd.Series(stats_summary(projects)))

elif page == "بحث متقدم":
    st.title("🔎 بحث وتصفية")
    keyword = st.text_input("كلمة البحث...")
    if keyword:
        filtered = [
            p for p in projects if keyword in p['name'] or keyword in p['area'] or keyword in ','.join(p['features'])
        ]
        st.dataframe(pd.DataFrame(filtered))

elif page == "Backup/صيانة":
    st.title("🗄️ النسخ الاحتياطي والإدارة")
    backup_file = local_backup("projects.json")
    st.success(f"تم حفظ نسخة احتياطية: {backup_file}")
    if st.button("إرسال النسخة إلى Telegram"):
        # غيري TOKEN و CHAT_ID حسب بوتك!
        ok = send_telegram_message("7936054175:AAFPjef78w15gGiud4p4YKw7K1kMiQcACyM", "YOUR_CHAT_ID", f"Backup saved: {backup_file}")
        st.info("تم الإرسال!" if ok else "فشل الإرسال!")

elif page == "تقرير PDF/تلخيص":
    st.title("📝 تلخيص وتقرير PDF ذكي")
    if projects:
        select_proj = st.selectbox("اختر مشروع", [p["name"] for p in projects])
        proj = next(p for p in projects if p["name"] == select_proj)
        if st.button("توليد تقرير PDF"):
            pdf_file = generate_pdf_report(proj)
            with open(pdf_file, "rb") as f:
                st.download_button("تحميل التقرير", f, file_name=pdf_file)
        if st.button("تلخيص المشروع بالذكاء الاصطناعي"):
            st.info(auto_summary(str(proj), "YOUR_OPENAI_API_KEY"))
    else:
        st.warning("لا توجد مشاريع بعد!")

elif page == "إعدادات/Bot":
    st.title("⚙️ إعدادات وTelegram Bot")
    st.write("يمكنك دمج أي Telegram Bot أو API هنا. مثال إرسال إشعار للمشرف عند إضافة مشروع جديد.")
    # أضف أكواد دمج أو أتمتة أو إعدادات متقدمة حسب رغبتك

st.caption("كل الحقوق محفوظة © KMT Land Properties | تطوير ذكاء عقاري متكامل | 2025")
