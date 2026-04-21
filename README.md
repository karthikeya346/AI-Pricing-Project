# AI-Based Dynamic Pricing and Product Price Optimization System for E-Commerce Platforms

A full-stack AI-powered dynamic pricing system for e-commerce platforms that predicts demand and recommends optimized product prices using inventory, sales history, and competitor data.

An AI-driven web application that helps e-commerce businesses optimize product prices by analyzing sales trends, stock availability, and competitor pricing.  
The system predicts product demand and recommends optimized selling prices through a Flask backend, MySQL database, and interactive frontend dashboard.

---

## Overview

In modern e-commerce platforms, product prices cannot remain static because demand, stock, and market competition change continuously.  
This project automates pricing decisions by combining demand prediction logic with dynamic pricing strategies.

The system:
- predicts product demand as **Low / Medium / High**
- recommends optimized prices based on stock and competitor data
- allows admin login and account creation
- supports product, stock, and competitor price management
- displays results in a professional dashboard

---

## Features

- Admin registration and login
- Product management
- Inventory / stock update
- Competitor price entry
- Demand prediction
- Dynamic price recommendation
- Recommendation storage in database
- Dashboard with pricing results
- Full-stack integration using frontend, backend, and MySQL

---

## Tech Stack

**Frontend**
- HTML
- CSS
- JavaScript

**Backend**
- Python
- Flask
- Flask-CORS

**Database**
- MySQL

**AI / Logic**
- Pandas
- Rule-based pricing logic
- Demand classification logic

**Tools**
- VS Code
- MySQL Workbench
- Git & GitHub

---

## System Architecture

Frontend (HTML/CSS/JS)  
→ Backend API (Flask)  
→ Database (MySQL)  
→ AI Logic (Demand Prediction + Pricing Recommendation)

---

## Project Structure

```bash
AI-Pricing-Project/
│
├── backend/
│   ├── app.py
│   ├── db_config.py
│   ├── model_logic.py
│   ├── routes.py
│   ├── requirements.txt
│   └── .env
│
├── frontend/
│   ├── login.html
│   ├── register.html
│   ├── dashboard.html
│   ├── style.css
│   └── script.js
│
└── ecommerce_pricing.sql
