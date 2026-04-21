function registerAdmin() {
    const admin_name = document.getElementById("registerName")?.value.trim();
    const email = document.getElementById("registerEmail")?.value.trim();
    const password = document.getElementById("registerPassword")?.value.trim();
    const role = document.getElementById("registerRole")?.value.trim() || "Pricing Manager";
    const registerMessage = document.getElementById("registerMessage");

    fetch("http://127.0.0.1:5000/register", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({
            admin_name: admin_name,
            email: email,
            password: password,
            role: role
        })
    })
    .then(res => res.json())
    .then(data => {
        if (data.success) {
            registerMessage.innerText = data.message;
            registerMessage.style.color = "green";

            setTimeout(() => {
                window.location.href = "login.html";
            }, 1500);
        } else {
            registerMessage.innerText = data.message;
            registerMessage.style.color = "red";
        }
    })
    .catch(error => {
        registerMessage.innerText = "Registration failed";
        registerMessage.style.color = "red";
        console.error(error);
    });
}

function loginAdmin() {
    const email = document.getElementById("email")?.value.trim();
    const password = document.getElementById("password")?.value.trim();
    const loginMessage = document.getElementById("loginMessage");

    fetch("http://127.0.0.1:5000/login", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({
            email: email,
            password: password
        })
    })
    .then(res => res.json())
    .then(data => {
        if (data.success) {
            localStorage.setItem("adminData", JSON.stringify(data.admin));
            window.location.href = "dashboard.html";
        } else {
            loginMessage.innerText = data.message;
            loginMessage.style.color = "red";
        }
    })
    .catch(error => {
        loginMessage.innerText = "Login failed";
        loginMessage.style.color = "red";
        console.error(error);
    });
}

function checkLogin() {
    const adminData = localStorage.getItem("adminData");

    if (!adminData) {
        window.location.href = "login.html";
        return null;
    }

    const admin = JSON.parse(adminData);

    const welcomeText = document.getElementById("welcomeText");
    if (welcomeText) {
        welcomeText.innerText = `Welcome, ${admin.admin_name} (${admin.role})`;
    }

    return admin;
}

function logoutAdmin() {
    localStorage.removeItem("adminData");
    window.location.href = "login.html";
}

function loadData() {
    const admin = checkLogin();
    if (!admin) return;

    fetch("http://127.0.0.1:5000/recommendations")
        .then(res => res.json())
        .then(data => {
            const tableBody = document.querySelector("#dataTable tbody");
            tableBody.innerHTML = "";

            let high = 0;
            let low = 0;

            data.forEach(item => {
                if (item.predicted_demand === "High") high++;
                if (item.predicted_demand === "Low") low++;

                const demandClass = item.predicted_demand.toLowerCase();

                const row = `
                    <tr>
                        <td>${item.product_id}</td>
                        <td>${item.product_name}</td>
                        <td>${item.brand}</td>
                        <td>${item.stock_available}</td>
                        <td class="${demandClass}">${item.predicted_demand}</td>
                        <td>${item.current_price}</td>
                        <td>${item.competitor_price ?? "-"}</td>
                        <td>${item.recommended_price}</td>
                        <td>${item.reason}</td>
                    </tr>
                `;

                tableBody.innerHTML += row;
            });

            document.getElementById("totalProducts").innerText = data.length;
            document.getElementById("highDemand").innerText = high;
            document.getElementById("lowDemand").innerText = low;
        })
        .catch(error => {
            console.error("Error:", error);
        });
}

function addProduct() {
    const productMessage = document.getElementById("productMessage");

    const data = {
        product_name: document.getElementById("pname").value.trim(),
        brand: document.getElementById("brand").value.trim(),
        category_id: document.getElementById("category").value.trim(),
        base_price: document.getElementById("base_price").value.trim(),
        current_price: document.getElementById("current_price").value.trim(),
        cost_price: document.getElementById("cost_price").value.trim(),
        stock_available: document.getElementById("stock_available").value.trim(),
        reorder_level: document.getElementById("reorder_level").value.trim()
    };

    if (
        !data.product_name || !data.brand || !data.category_id ||
        !data.base_price || !data.current_price || !data.cost_price ||
        !data.stock_available || !data.reorder_level
    ) {
        productMessage.innerText = "Please fill all product fields";
        productMessage.style.color = "red";
        return;
    }

    fetch("http://127.0.0.1:5000/add_product", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(data)
    })
    .then(res => res.json())
    .then(response => {
        if (response.message) {
            productMessage.innerText = `${response.message}. New Product ID: ${response.product_id}`;
            productMessage.style.color = "green";

            document.getElementById("pname").value = "";
            document.getElementById("brand").value = "";
            document.getElementById("category").value = "";
            document.getElementById("base_price").value = "";
            document.getElementById("current_price").value = "";
            document.getElementById("cost_price").value = "";
            document.getElementById("stock_available").value = "";
            document.getElementById("reorder_level").value = "";

            loadData();
        } else {
            productMessage.innerText = response.error || "Failed to add product";
            productMessage.style.color = "red";
        }
    })
    .catch(error => {
        productMessage.innerText = "Failed to add product";
        productMessage.style.color = "red";
        console.error(error);
    });
}

function updateStock() {
    const stockMessage = document.getElementById("stockMessage");

    const data = {
        product_id: document.getElementById("pid").value.trim(),
        stock: document.getElementById("stock").value.trim()
    };

    if (!data.product_id || !data.stock) {
        stockMessage.innerText = "Please enter product ID and stock";
        stockMessage.style.color = "red";
        return;
    }

    fetch("http://127.0.0.1:5000/update_stock", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(data)
    })
    .then(res => res.json())
    .then(response => {
        if (response.message) {
            stockMessage.innerText = response.message;
            stockMessage.style.color = "green";

            document.getElementById("pid").value = "";
            document.getElementById("stock").value = "";

            loadData();
        } else {
            stockMessage.innerText = response.error || "Failed to update stock";
            stockMessage.style.color = "red";
        }
    })
    .catch(error => {
        stockMessage.innerText = "Failed to update stock";
        stockMessage.style.color = "red";
        console.error(error);
    });
}

function addCompetitorPrice() {
    const competitorMessage = document.getElementById("competitorMessage");

    const data = {
        product_id: document.getElementById("comp_product_id").value.trim(),
        competitor_name: document.getElementById("competitor_name").value.trim(),
        competitor_price: document.getElementById("competitor_price").value.trim()
    };

    if (!data.product_id || !data.competitor_name || !data.competitor_price) {
        competitorMessage.innerText = "Please fill all competitor fields";
        competitorMessage.style.color = "red";
        return;
    }

    fetch("http://127.0.0.1:5000/add_competitor_price", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(data)
    })
    .then(res => res.json())
    .then(response => {
        if (response.message) {
            competitorMessage.innerText = response.message;
            competitorMessage.style.color = "green";

            document.getElementById("comp_product_id").value = "";
            document.getElementById("competitor_name").value = "";
            document.getElementById("competitor_price").value = "";

            loadData();
        } else {
            competitorMessage.innerText = response.error || "Failed to add competitor price";
            competitorMessage.style.color = "red";
        }
    })
    .catch(error => {
        competitorMessage.innerText = "Failed to add competitor price";
        competitorMessage.style.color = "red";
        console.error(error);
    });
}

window.onload = function () {
    if (window.location.pathname.includes("dashboard.html")) {
        const admin = checkLogin();
        if (admin) {
            loadData();
        }
    }
};