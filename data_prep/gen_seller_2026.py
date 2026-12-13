"""Sinh cột seller cho ecommerce_orders_transactions_2026.csv (dữ liệu gốc không có seller).

Chỉ sửa Customer_Rating (và Review_Sentiment theo rating) của đơn đã giao bị trễ. Mỗi đơn được gán cho một seller đang hoạt động, bán đúng category đó,
với xác suất phụ thuộc chính các thuộc tính sẵn có của đơn (rating, giao trễ, giá, phí ship, giao quốc tế),
để 10 đặc trưng của notebook phân cụm seller v3 có khác biệt giữa các seller:
order_count, recency_days, tenure_days, late_delivery_rate, review_score_mean, category_count,
avg_ship_distance_km, delivery_days_mean, price_index, freight_per_item.
Seller là dữ liệu MÔ PHỎNG, cần ghi rõ trong báo cáo.
"""
import sys
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "ecommerce_orders_transactions_2026.csv"
OUT = ROOT / "ecommerce_orders_2026_with_seller.csv"
N_SELLERS = 2000
SEED = 42
# Hạn giao hứa với khách theo phương thức (dữ liệu gốc không có ngày dự kiến)
PROMISED_DAYS = {"Same Day": 1, "Express": 2, "Standard": 6, "Economy": 7, "International": 22}

# Seller đặt tại 12 thành phố kho có trong dữ liệu
SELLER_CITIES = {
    "London": ("United Kingdom", 51.51, -0.13), "Dubai": ("United Arab Emirates", 25.20, 55.27),
    "Mumbai": ("India", 19.08, 72.88), "Amsterdam": ("Netherlands", 52.37, 4.90),
    "Los Angeles": ("United States", 34.05, -118.24), "Hong Kong": ("China", 22.32, 114.17),
    "Sydney": ("Australia", -33.87, 151.21), "Singapore": ("Singapore", 1.35, 103.82),
    "Frankfurt": ("Germany", 50.11, 8.68), "Karachi": ("Pakistan", 24.86, 67.00),
    "Toronto": ("Canada", 43.65, -79.38), "New York": ("United States", 40.71, -74.01),
}
# Tọa độ gần đúng của thủ đô/trung tâm mỗi nước khách hàng (đủ cho khoảng cách km)
COUNTRY_LATLON = {
    "Argentina": (-34.60, -58.38), "Australia": (-33.87, 151.21), "Austria": (48.21, 16.37),
    "Bangladesh": (23.81, 90.41), "Belgium": (50.85, 4.35), "Brazil": (-23.55, -46.63),
    "Canada": (43.65, -79.38), "Chile": (-33.45, -70.67), "China": (31.23, 121.47),
    "Colombia": (4.71, -74.07), "Czech Republic": (50.08, 14.44), "Denmark": (55.68, 12.57),
    "Egypt": (30.04, 31.24), "Finland": (60.17, 24.94), "France": (48.86, 2.35),
    "Germany": (52.52, 13.40), "Greece": (37.98, 23.73), "Hungary": (47.50, 19.04),
    "India": (28.61, 77.21), "Indonesia": (-6.21, 106.85), "Ireland": (53.35, -6.26),
    "Israel": (32.09, 34.78), "Italy": (41.90, 12.50), "Japan": (35.68, 139.69),
    "Kenya": (-1.29, 36.82), "Kuwait": (29.38, 47.99), "Malaysia": (3.14, 101.69),
    "Mexico": (19.43, -99.13), "Morocco": (33.57, -7.59), "Netherlands": (52.37, 4.90),
    "New Zealand": (-36.85, 174.76), "Nigeria": (6.52, 3.38), "Norway": (59.91, 10.75),
    "Pakistan": (24.86, 67.00), "Philippines": (14.60, 120.98), "Poland": (52.23, 21.01),
    "Portugal": (38.72, -9.14), "Qatar": (25.29, 51.53), "Saudi Arabia": (24.71, 46.68),
    "Singapore": (1.35, 103.82), "South Africa": (-26.20, 28.05), "South Korea": (37.57, 126.98),
    "Spain": (40.42, -3.70), "Sweden": (59.33, 18.07), "Switzerland": (47.38, 8.54),
    "Thailand": (13.76, 100.50), "Turkey": (41.01, 28.98), "United Arab Emirates": (25.20, 55.27),
    "United Kingdom": (51.51, -0.13), "United States": (39.83, -98.58), "Vietnam": (10.82, 106.63),
}

# Region thật của từng thành phố (dữ liệu gốc gán region ngẫu nhiên theo đơn); thành phố không có ở đây thì region = tên thành phố
CITY_REGION = {
    "Rosario": "Santa Fe", "Adelaide": "South Australia", "Brisbane": "Queensland", "Melbourne": "Victoria",
    "Perth": "Western Australia", "Sydney": "New South Wales", "Graz": "Styria", "Linz": "Upper Austria",
    "Ghent": "East Flanders", "Brasilia": "Federal District", "Fortaleza": "Ceara", "Salvador": "Bahia",
    "Calgary": "Alberta", "Edmonton": "Alberta", "Montreal": "Quebec", "Toronto": "Ontario",
    "Vancouver": "British Columbia", "Concepcion": "Biobio", "La Serena": "Coquimbo",
    "Santiago": "Santiago Metropolitan", "Chengdu": "Sichuan", "Guangzhou": "Guangdong",
    "Shenzhen": "Guangdong", "Hangzhou": "Zhejiang", "Barranquilla": "Atlantico", "Bogota": "Bogota D.C.",
    "Cali": "Valle del Cauca", "Medellin": "Antioquia", "Brno": "South Moravian", "Ostrava": "Moravian-Silesian",
    "Aarhus": "Central Denmark", "Copenhagen": "Capital Region", "Odense": "Southern Denmark",
    "Shubra El Kheima": "Qalyubia", "Espoo": "Uusimaa", "Helsinki": "Uusimaa", "Tampere": "Pirkanmaa",
    "Lyon": "Auvergne-Rhone-Alpes", "Marseille": "Provence-Alpes-Cote d'Azur",
    "Nice": "Provence-Alpes-Cote d'Azur", "Paris": "Ile-de-France", "Toulouse": "Occitanie",
    "Cologne": "North Rhine-Westphalia", "Frankfurt": "Hesse", "Munich": "Bavaria", "Athens": "Attica",
    "Thessaloniki": "Central Macedonia", "Debrecen": "Hajdu-Bihar", "Szeged": "Csongrad",
    "Ahmedabad": "Gujarat", "Bengaluru": "Karnataka", "Chennai": "Tamil Nadu", "Hyderabad": "Telangana",
    "Kolkata": "West Bengal", "Mumbai": "Maharashtra", "Pune": "Maharashtra", "Bandung": "West Java",
    "Medan": "North Sumatra", "Surabaya": "East Java", "Florence": "Tuscany", "Milan": "Lombardy",
    "Naples": "Campania", "Rome": "Lazio", "Turin": "Piedmont", "Nagoya": "Aichi", "Yokohama": "Kanagawa",
    "Eldoret": "Uasin Gishu", "George Town": "Penang", "Johor Bahru": "Johor", "Guadalajara": "Jalisco",
    "Monterrey": "Nuevo Leon", "Casablanca": "Casablanca-Settat", "Fez": "Fez-Meknes",
    "Marrakech": "Marrakech-Safi", "Rabat": "Rabat-Sale-Kenitra", "Amsterdam": "North Holland",
    "Rotterdam": "South Holland", "The Hague": "South Holland", "Christchurch": "Canterbury",
    "Hamilton": "Waikato", "Abuja": "Federal Capital Territory", "Ibadan": "Oyo", "Bergen": "Vestland",
    "Stavanger": "Rogaland", "Trondheim": "Trondelag", "Faisalabad": "Punjab", "Lahore": "Punjab",
    "Multan": "Punjab", "Rawalpindi": "Punjab", "Islamabad": "Islamabad Capital Territory",
    "Karachi": "Sindh", "Peshawar": "Khyber Pakhtunkhwa", "Cebu City": "Cebu", "Davao City": "Davao",
    "Krakow": "Lesser Poland", "Poznan": "Greater Poland", "Warsaw": "Masovian", "Wroclaw": "Lower Silesian",
    "Jeddah": "Makkah", "Mecca": "Makkah", "Cape Town": "Western Cape", "Durban": "KwaZulu-Natal",
    "Johannesburg": "Gauteng", "Pretoria": "Gauteng", "Barcelona": "Catalonia", "Seville": "Andalusia",
    "Gothenburg": "Vastra Gotaland", "Malmo": "Skane", "Basel": "Basel-Stadt", "Pattaya": "Chonburi",
    "Birmingham": "England", "Bristol": "England", "Leeds": "England", "Liverpool": "England",
    "London": "England", "Manchester": "England", "Edinburgh": "Scotland", "Boston": "Massachusetts",
    "Chicago": "Illinois", "Dallas": "Texas", "Houston": "Texas", "Los Angeles": "California",
    "San Francisco": "California", "Miami": "Florida", "Phoenix": "Arizona", "Seattle": "Washington",
}
# region thật không có trong danh sách region gốc của nước đó
NEW_REGIONS = {"Qalyubia", "Gujarat", "Massachusetts", "Arizona"}


def haversine_km(lat1, lon1, lat2, lon2):
    lat1, lon1, lat2, lon2 = map(np.radians, (lat1, lon1, lat2, lon2))
    a = np.sin((lat2 - lat1) / 2) ** 2 + np.cos(lat1) * np.cos(lat2) * np.sin((lon2 - lon1) / 2) ** 2
    return 6371 * 2 * np.arcsin(np.sqrt(a))


def z(s):
    return (s - s.mean()) / s.std()


def make_sellers(rng, cat_share):
    cats = cat_share.index.to_numpy()
    n_cat = rng.choice([1, 2, 3], N_SELLERS, p=[0.6, 0.3, 0.1])
    city = rng.choice(list(SELLER_CITIES), N_SELLERS)
    start = pd.Timestamp("2026-01-01") + pd.to_timedelta(
        np.where(rng.random(N_SELLERS) < 0.4, 0, rng.integers(0, 330, N_SELLERS)), unit="D")
    churn = rng.random(N_SELLERS) < 0.15
    end = start + pd.to_timedelta(rng.integers(30, 365, N_SELLERS), unit="D")
    end = end.where(churn & (end < pd.Timestamp("2026-12-31")), pd.Timestamp("2026-12-31"))
    sellers = pd.DataFrame({
        "seller_id": [f"SELL-{i:05d}" for i in range(1, N_SELLERS + 1)],
        "seller_city": city,
        "seller_country": [SELLER_CITIES[c][0] for c in city],
        "lat": [SELLER_CITIES[c][1] for c in city],
        "lon": [SELLER_CITIES[c][2] for c in city],
        "start": start, "end": end,
        "log_weight": np.log(rng.pareto(1.2, N_SELLERS) + 0.05),  # ít seller lớn, nhiều seller nhỏ
        "quality": rng.normal(0, 1, N_SELLERS),
        "price_tier": rng.normal(0, 1, N_SELLERS),
        "freight_tier": rng.normal(0, 1, N_SELLERS),
    })
    sellers["categories"] = [set(rng.choice(cats, k, replace=False, p=cat_share.to_numpy())) for k in n_cat]
    # mỗi category luôn có seller hoạt động cả năm, để đơn nào cũng có ứng viên
    for i, c in enumerate(cats):
        sellers.at[i, "categories"] = sellers.at[i, "categories"] | {c}
        sellers.loc[i, ["start", "end"]] = [pd.Timestamp("2026-01-01"), pd.Timestamp("2026-12-31")]
    return sellers


def assign(df, sellers, rng):
    d = pd.to_datetime(df["Order_Date"])
    late = (df["Delivery_Days"] > df["Shipping_Method"].map(PROMISED_DAYS)).astype(float)
    experience = z(df["Customer_Rating"]) - 1.5 * late
    price = np.log(df["Unit_Price_USD"] / df.groupby("Product_Category")["Unit_Price_USD"].transform("median"))
    freight = z(np.log1p(df["Shipping_Cost_USD"] / df["Quantity"]))
    intl = (df["Shipping_Method"] == "International").to_numpy()
    clat = df["Customer_Country"].map(lambda c: COUNTRY_LATLON[c][0]).to_numpy()
    clon = df["Customer_Country"].map(lambda c: COUNTRY_LATLON[c][1]).to_numpy()

    out = np.empty(len(df), dtype=object)
    for cat, idx in df.groupby("Product_Category").indices.items():
        s = sellers[sellers["categories"].map(lambda cs: cat in cs)]
        dist = haversine_km(clat[idx, None], clon[idx, None], s["lat"].to_numpy()[None], s["lon"].to_numpy()[None]) / 10000
        score = (s["log_weight"].to_numpy()[None]
                 + 1.0 * experience.to_numpy()[idx, None] * s["quality"].to_numpy()[None]
                 + 1.0 * price.to_numpy()[idx, None] * s["price_tier"].to_numpy()[None]
                 + 0.7 * freight.to_numpy()[idx, None] * s["freight_tier"].to_numpy()[None]
                 + np.where(intl[idx, None], 1.0, -2.0) * dist)
        di = d.to_numpy()[idx, None]
        active = (s["start"].to_numpy()[None] <= di) & (di <= s["end"].to_numpy()[None])
        score = np.where(active, score, -np.inf)
        p = np.exp(score - score.max(1, keepdims=True))
        p /= p.sum(1, keepdims=True)
        pick = (p.cumsum(1) > rng.random((len(idx), 1))).argmax(1)
        out[idx] = s["seller_id"].to_numpy()[pick]
    return out, late


def seller_features(df):
    d = pd.to_datetime(df["Order_Date"])
    ref = d.max() + pd.Timedelta(days=1)
    cat_avg = df.groupby("Product_Category")["Unit_Price_USD"].transform("mean")
    t = df.assign(d=d, rel_price=df["Unit_Price_USD"] / cat_avg, fpi=df["Shipping_Cost_USD"] / df["Quantity"])
    return t.groupby("Seller_ID").agg(
        order_count=("Order_ID", "size"),
        recency_days=("d", lambda s: (ref - s.max()).days),
        tenure_days=("d", lambda s: (ref - s.min()).days),
        late_delivery_rate=("Is_Late", "mean"),
        review_score_mean=("Customer_Rating", "mean"),
        category_count=("Product_Category", "nunique"),
        avg_ship_distance_km=("Ship_Distance_KM", "mean"),
        delivery_days_mean=("Delivery_Days", "mean"),
        price_index=("rel_price", "mean"),
        freight_per_item=("fpi", "mean"),
    )


def main():
    rng = np.random.default_rng(SEED)
    df = pd.read_csv(SRC, low_memory=False)
    orig = df.copy()
    # Dữ liệu gốc: rating không phụ thuộc giao trễ. Trừ điểm đơn đã giao bị trễ, trễ càng lâu trừ càng nhiều
    days_late = df["Delivery_Days"] - df["Shipping_Method"].map(PROMISED_DAYS)
    hit = df["Order_Status"].isin(["Delivered", "Returned"]) & (days_late > 0)
    penalty = np.clip(0.6 + 0.25 * days_late + rng.normal(0, 0.3, len(df)), 0.2, 3.0)
    df.loc[hit, "Customer_Rating"] = (df["Customer_Rating"] - penalty).clip(1, 5).round(1)[hit]
    df["Review_Sentiment"] = np.select([df["Customer_Rating"] < 3, df["Customer_Rating"] < 4],
                                       ["Negative", "Neutral"], "Positive")
    sellers = make_sellers(rng, df["Product_Category"].value_counts(normalize=True))
    df["Seller_ID"], late = assign(df, sellers, rng)
    s = sellers.set_index("seller_id")
    df["Seller_City"] = df["Seller_ID"].map(s["seller_city"])
    df["Seller_Country"] = df["Seller_ID"].map(s["seller_country"])
    df["Promised_Delivery_Days"] = df["Shipping_Method"].map(PROMISED_DAYS)
    df["Is_Late"] = late.astype(bool)
    df["Ship_Distance_KM"] = haversine_km(
        df["Seller_ID"].map(s["lat"]), df["Seller_ID"].map(s["lon"]),
        df["Customer_Country"].map(lambda c: COUNTRY_LATLON[c][0]),
        df["Customer_Country"].map(lambda c: COUNTRY_LATLON[c][1])).round(1)

    # tự kiểm tra: ngoài rating/sentiment của đơn trễ, dữ liệu gốc giữ nguyên; mọi đơn có seller hợp lệ
    changed = ["Customer_Rating", "Review_Sentiment"]
    keep = orig.columns.difference(changed)
    pd.testing.assert_frame_equal(df[keep], orig[keep])
    pd.testing.assert_frame_equal(df.loc[~hit, changed], orig.loc[~hit, changed])
    assert (df.loc[hit, "Customer_Rating"] <= orig.loc[hit, "Customer_Rating"]).all()
    assert df["Seller_ID"].notna().all()
    d = pd.to_datetime(df["Order_Date"])
    assert ((s.loc[df["Seller_ID"], "start"].to_numpy() <= d.to_numpy())
            & (d.to_numpy() <= s.loc[df["Seller_ID"], "end"].to_numpy())).all()
    assert all(c in s.at[sid, "categories"] for sid, c in zip(df["Seller_ID"], df["Product_Category"]))

    # tiền xử lý thay cho bước Handle Null trong SSIS
    df["Return_Reason"] = df["Return_Reason"].fillna("No Return")
    df["Coupon_Code"] = df["Coupon_Code"].fillna("No Coupon")
    assert df.notna().all().all()
    region = df["Customer_City"].map(lambda c: CITY_REGION.get(c, c))
    old = df.groupby("Customer_Country")["Customer_Region"].agg(set)
    bad = {r for r, c in zip(region, df["Customer_Country"]) if r not in old[c]} - NEW_REGIONS
    assert not bad, bad
    df["Customer_Region"] = region

    df.to_csv(OUT, index=False)
    feats = seller_features(df)
    print(f"{len(df)} đơn, {df['Seller_ID'].nunique()} seller có đơn -> {OUT.name}")
    print(feats.describe().T.round(3).to_string())
    feats.to_csv(ROOT / "seller_features_2026.csv")


if __name__ == "__main__":
    sys.exit(main())
