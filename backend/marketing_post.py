def generate_marketing_post(project):
    return f"""
**🏡 فرصة حقيقية في {project['name']} – {project['area']}**
نوع الوحدة: {project['type']}
سعر يبدأ من: {project['price_from']:,} جنيه
مقدم يبدأ من: {project['down_payment']:,} جنيه فقط
قسط شهري: {project['installment']:,} جنيه | مدة حتى {project['years']} سنوات
المميزات: {", ".join(project["features"])}
اتصل بنا لمعرفة التفاصيل!
"""
