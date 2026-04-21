def classify_demand(avg_units_sold):
    if avg_units_sold >= 50:
        return "High"
    elif avg_units_sold >= 20:
        return "Medium"
    else:
        return "Low"


def recommend_price(current_price, competitor_price, stock_available, demand):
    recommended_price = current_price
    reason_parts = []

    if demand == "High" and stock_available < 30:
        recommended_price = current_price * 1.08
        reason_parts.append("High demand and low stock")
    elif demand == "Low" and stock_available > 100:
        recommended_price = current_price * 0.90
        reason_parts.append("Low demand and excess stock")
    elif demand == "Medium":
        recommended_price = current_price * 1.02
        reason_parts.append("Stable demand trend")

    if competitor_price is not None:
        if competitor_price < recommended_price:
            recommended_price = max(competitor_price - 5, 1)
            reason_parts.append("Adjusted based on competitor pricing")
        elif competitor_price > current_price and demand == "High":
            recommended_price = min(recommended_price, competitor_price - 1)
            reason_parts.append("Competitor pricing supports slight increase")

    recommended_price = round(recommended_price, 2)

    if not reason_parts:
        reason_parts.append("Price retained based on current market conditions")

    return recommended_price, ", ".join(reason_parts)