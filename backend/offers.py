def calculate_payment_options(project, years, down_percent):
    down_payment = int(project["price_from"] * down_percent / 100)
    left = project["price_from"] - down_payment
    installment = int(left / (years * 12))
    return {"down_payment": down_payment, "installment": installment, "years": years}
