import pandas as pd
from sklearn.linear_model import LinearRegression
from .location_to_score import location_to_score

def predict_price(area: float, location: str) -> int:
    data = pd.DataFrame({
        'area': [100, 150, 200, 250, 300],
        'location_score': [15000, 20000, 25000, 30000, 35000],
        'price': [1500000, 3000000, 5000000, 7500000, 10000000]
    })

    X = data[['area', 'location_score']]
    y = data['price']
    model = LinearRegression()
    model.fit(X, y)

    location_score = location_to_score(location)
    predicted_price = model.predict([[area, location_score]])[0]
    return int(predicted_price)

def generate_offer(area, location):
    price = predict_price(area, location)
    return (
        f"🏡 فرصة ذهبية في {location}!\n"
        f"مساحة: {area} متر – سعر متوقع: {price:,} جنيه.\n"
        f"أنظمة دفع متنوعة، تواصل معنا فورًا!"
    )
