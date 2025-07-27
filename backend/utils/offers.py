def calculate_payment_options(project, years, down_percent):
    price = int(project["price_from"])
    down_payment = int(price * down_percent / 100)
    months = years * 12
    rest = price - down_payment
    installment = int(rest / months) if months else rest
    return {
        "down_payment": down_payment,
        "installment": installment,
        "years": years,
        "total": price,
        "months": months
    }
