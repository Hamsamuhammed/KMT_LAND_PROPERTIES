def generate_marketing_post(project):
    msg = (
        f"🔥 {project['name']} في {project['area']} ({project['type']})\n"
        f"السعر يبدأ من: {project['price_from']} جنيه\n"
        f"مقدم: {project['down_payment']} - القسط الشهري: {project['installment']} - سنوات: {project['years']}\n"
        f"مميزات: {', '.join(project['features'])}\n"
        "للتواصل أسرع عبر WhatsApp أو Telegram 👇\n"
    )
    # ادمجي هنا أي لينكات أو call-to-action تلقائي أو سوشيال
    return msg
