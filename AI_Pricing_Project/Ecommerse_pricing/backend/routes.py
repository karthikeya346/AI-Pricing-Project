from flask import Blueprint, jsonify, request
from db_config import get_db_connection
from model_logic import classify_demand, recommend_price

pricing_bp = Blueprint("pricing_bp", __name__)


# ================= HEALTH =================
@pricing_bp.route("/health", methods=["GET"])
def health():
    return jsonify({"message": "Backend is running"}), 200


# ================= REGISTER =================
@pricing_bp.route("/register", methods=["POST"])
def register():
    connection = None
    cursor = None

    try:
        data = request.get_json()

        admin_name = data.get("admin_name", "").strip()
        email = data.get("email", "").strip()
        password = data.get("password", "").strip()
        role = data.get("role", "Pricing Manager").strip()

        if not admin_name or not email or not password:
            return jsonify({"success": False, "message": "All fields required"}), 400

        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute("SELECT admin_id FROM admin WHERE email = %s", (email,))
        if cursor.fetchone():
            return jsonify({"success": False, "message": "Email already exists"}), 409

        query = """
        INSERT INTO admin (admin_name, email, password, role)
        VALUES (%s, %s, %s, %s)
        """
        cursor.execute(query, (admin_name, email, password, role))
        connection.commit()

        return jsonify({"success": True, "message": "Account created"}), 201

    except Exception as e:
        return jsonify({"success": False, "message": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()


# ================= LOGIN =================
@pricing_bp.route("/login", methods=["POST"])
def login():
    connection = None
    cursor = None

    try:
        data = request.get_json()

        email = data.get("email", "").strip()
        password = data.get("password", "").strip()

        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        query = """
        SELECT admin_id, admin_name, email, role
        FROM admin
        WHERE email = %s AND password = %s
        """

        cursor.execute(query, (email, password))
        admin = cursor.fetchone()

        if admin:
            return jsonify({
                "success": True,
                "admin": admin
            }), 200
        else:
            return jsonify({
                "success": False,
                "message": "Invalid email or password"
            }), 401

    except Exception as e:
        return jsonify({"success": False, "message": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()


# ================= GET RECOMMENDATIONS =================
@pricing_bp.route("/recommendations", methods=["GET"])
def get_recommendations():
    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        query = """
        SELECT 
            p.product_id,
            p.product_name,
            p.brand,
            p.current_price,
            i.stock_available,
            COALESCE(AVG(s.units_sold), 0) AS avg_units_sold,
            (
                SELECT cp.competitor_price
                FROM competitor_price cp
                WHERE cp.product_id = p.product_id
                ORDER BY cp.recorded_date DESC, cp.competitor_id DESC
                LIMIT 1
            ) AS competitor_price
        FROM product p
        JOIN inventory i ON p.product_id = i.product_id
        LEFT JOIN sales_history s ON p.product_id = s.product_id
        GROUP BY p.product_id, p.product_name, p.brand, p.current_price, i.stock_available
        ORDER BY p.product_id;
        """

        cursor.execute(query)
        rows = cursor.fetchall()

        result = []

        for row in rows:
            demand = classify_demand(float(row["avg_units_sold"]))

            recommended_price, reason = recommend_price(
                current_price=float(row["current_price"]),
                competitor_price=float(row["competitor_price"]) if row["competitor_price"] is not None else None,
                stock_available=int(row["stock_available"]),
                demand=demand
            )

            result.append({
                "product_id": row["product_id"],
                "product_name": row["product_name"],
                "brand": row["brand"],
                "current_price": float(row["current_price"]),
                "stock_available": int(row["stock_available"]),
                "avg_units_sold": float(row["avg_units_sold"]),
                "competitor_price": float(row["competitor_price"]) if row["competitor_price"] is not None else None,
                "predicted_demand": demand,
                "recommended_price": recommended_price,
                "reason": reason
            })

        return jsonify(result), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()


# ================= SAVE RECOMMENDATIONS =================
@pricing_bp.route("/recommendations/save", methods=["GET"])
def save_recommendations():
    connection = None
    cursor = None

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        fetch_query = """
        SELECT 
            p.product_id,
            p.current_price,
            i.stock_available,
            COALESCE(AVG(s.units_sold), 0) AS avg_units_sold,
            (
                SELECT cp.competitor_price
                FROM competitor_price cp
                WHERE cp.product_id = p.product_id
                ORDER BY cp.recorded_date DESC, cp.competitor_id DESC
                LIMIT 1
            ) AS competitor_price
        FROM product p
        JOIN inventory i ON p.product_id = i.product_id
        LEFT JOIN sales_history s ON p.product_id = s.product_id
        GROUP BY p.product_id, p.current_price, i.stock_available
        ORDER BY p.product_id;
        """

        cursor.execute(fetch_query)
        rows = cursor.fetchall()

        insert_query = """
        INSERT INTO price_recommendation
        (product_id, predicted_demand, recommended_price, reason, generated_on, approved_by_admin)
        VALUES (%s, %s, %s, %s, NOW(), NULL)
        """

        count = 0

        for row in rows:
            demand = classify_demand(float(row["avg_units_sold"]))

            recommended_price, reason = recommend_price(
                current_price=float(row["current_price"]),
                competitor_price=float(row["competitor_price"]) if row["competitor_price"] is not None else None,
                stock_available=int(row["stock_available"]),
                demand=demand
            )

            cursor.execute(insert_query, (
                row["product_id"],
                demand,
                recommended_price,
                reason
            ))

            count += 1

        connection.commit()

        return jsonify({
            "message": "Recommendations saved successfully",
            "rows_inserted": count
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()


# ================= ADD PRODUCT + INVENTORY =================
@pricing_bp.route("/add_product", methods=["POST"])
def add_product():
    connection = None
    cursor = None

    try:
        data = request.get_json()

        product_name = data.get("product_name", "").strip()
        category_id = data.get("category_id")
        brand = data.get("brand", "").strip()
        base_price = data.get("base_price")
        current_price = data.get("current_price")
        cost_price = data.get("cost_price")
        stock_available = data.get("stock_available")
        reorder_level = data.get("reorder_level")

        if not product_name or not brand or not category_id or not base_price or not current_price or not cost_price or stock_available is None or reorder_level is None:
            return jsonify({"error": "All product and inventory fields are required"}), 400

        connection = get_db_connection()
        cursor = connection.cursor()

        product_query = """
        INSERT INTO product (
            product_name, category_id, brand, base_price, current_price, cost_price, product_status
        )
        VALUES (%s, %s, %s, %s, %s, %s, 'Active')
        """

        cursor.execute(product_query, (
            product_name, category_id, brand, base_price, current_price, cost_price
        ))

        new_product_id = cursor.lastrowid

        inventory_query = """
        INSERT INTO inventory (product_id, stock_available, reorder_level, last_updated)
        VALUES (%s, %s, %s, NOW())
        """

        cursor.execute(inventory_query, (
            new_product_id, stock_available, reorder_level
        ))

        connection.commit()

        return jsonify({
            "message": "Product added successfully",
            "product_id": new_product_id
        }), 201

    except Exception as e:
        if connection:
            connection.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()


# ================= UPDATE STOCK =================
@pricing_bp.route("/update_stock", methods=["POST"])
def update_stock():
    connection = None
    cursor = None

    try:
        data = request.get_json()

        product_id = data.get("product_id")
        stock = data.get("stock")

        if not product_id or stock is None:
            return jsonify({"error": "Product ID and stock are required"}), 400

        connection = get_db_connection()
        cursor = connection.cursor()

        query = """
        UPDATE inventory
        SET stock_available = %s, last_updated = NOW()
        WHERE product_id = %s
        """

        cursor.execute(query, (stock, product_id))
        connection.commit()

        if cursor.rowcount == 0:
            return jsonify({"error": "No inventory record found for this product ID"}), 404

        return jsonify({"message": "Stock updated successfully"}), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()


# ================= ADD COMPETITOR PRICE =================
@pricing_bp.route("/add_competitor_price", methods=["POST"])
def add_competitor_price():
    connection = None
    cursor = None

    try:
        data = request.get_json()

        product_id = data.get("product_id")
        competitor_name = data.get("competitor_name", "").strip()
        competitor_price = data.get("competitor_price")

        if not product_id or not competitor_name or competitor_price is None:
            return jsonify({"error": "Product ID, competitor name, and competitor price are required"}), 400

        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        check_query = "SELECT product_id FROM product WHERE product_id = %s"
        cursor.execute(check_query, (product_id,))
        product_exists = cursor.fetchone()

        if not product_exists:
            return jsonify({"error": "Product ID does not exist"}), 404

        insert_query = """
        INSERT INTO competitor_price (product_id, competitor_name, competitor_price, recorded_date)
        VALUES (%s, %s, %s, CURDATE())
        """

        cursor.execute(insert_query, (product_id, competitor_name, competitor_price))
        connection.commit()

        return jsonify({"message": "Competitor price added successfully"}), 201

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if cursor:
            cursor.close()
        if connection:
            connection.close()