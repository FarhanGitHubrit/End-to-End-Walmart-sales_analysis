# End-to-End-Walmart-sales_analysis

Here's a comprehensive GitHub README for your project:

---

# 🛒 Walmart Sales Data Analysis

![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-13+-316192.svg)
![Pandas](https://img.shields.io/badge/Pandas-1.3+-150458.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

A comprehensive end-to-end data analytics project analyzing Walmart sales transactions across multiple branches in Texas. This project demonstrates data engineering, ETL pipeline development, and advanced SQL analytics to extract actionable business insights.

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Dataset](#dataset)
- [Technologies Used](#technologies-used)
- [Project Structure](#project-structure)
- [Installation](#installation)
- [Usage](#usage)
- [Data Pipeline](#data-pipeline)
- [Business Questions](#business-questions)
- [Key Findings](#key-findings)
- [SQL Queries](#sql-queries)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Project Overview

This project analyzes 9,969 Walmart transactions from Q1 2019 to uncover insights about:
- Payment method preferences and transaction patterns
- Category performance across different branches
- Temporal sales trends (daily and hourly)
- Customer satisfaction metrics
- Profitability analysis by product category

**Key Achievements:**
- ✅ 99.2% data retention rate through rigorous cleaning
- ✅ Automated ETL pipeline with PostgreSQL integration
- ✅ 8 complex SQL queries answering critical business questions
- ✅ Scalable architecture for future analytics

## 📊 Dataset

**Source:** Walmart Sales Dataset (Q1 2019)

**Size:** 10,051 initial records → 9,969 cleaned records

**Columns:**
- `invoice_id` - Unique transaction identifier
- `Branch` - Store branch code (WALM001-WALM067)
- `City` - Branch location
- `category` - Product category
- `unit_price` - Price per unit
- `quantity` - Number of items purchased
- `date` - Transaction date
- `time` - Transaction time
- `payment_method` - Payment type (Cash, Credit card, Ewallet)
- `rating` - Customer rating (3-10)
- `profit_margin` - Profit percentage (0.18-0.57)
- `total` - Total transaction amount (calculated)

## 🛠️ Technologies Used

- **Python 3.8+**
  - pandas - Data manipulation and analysis
  - numpy - Numerical computations
  - psycopg2 - PostgreSQL adapter
  - sqlalchemy - Database ORM
  
- **PostgreSQL 13+** - Data warehouse and analytics

- **Jupyter Notebook** - Interactive development environment

## 📁 Project Structure

```
walmart-sales-analysis/
│
├── data/
│   └── Walmart.csv                 # Raw dataset
│
├── notebooks/
│   └── Walmart.ipynb              # Data cleaning and ETL pipeline
│
├── sql/
│   └── walmart_pgsql_2.sql        # Business analytics queries
│
├── docs/
│   └── project_report.md          # Comprehensive project report
│
├── requirements.txt               # Python dependencies
├── README.md                      # Project documentation
└── LICENSE                        # MIT License
```

## 🚀 Installation

### Prerequisites

- Python 3.8 or higher
- PostgreSQL 13 or higher
- pip package manager

### Step 1: Clone the Repository

```bash
git clone https://github.com/yourusername/walmart-sales-analysis.git
cd walmart-sales-analysis
```

### Step 2: Install Python Dependencies

```bash
pip install -r requirements.txt
```

### Step 3: Set Up PostgreSQL Database

```sql
-- Create database
CREATE DATABASE walmart_db;

-- Connect to database
\c walmart_db
```

### Step 4: Configure Database Connection

Update the database credentials in `Walmart.ipynb`:

```python
host = "localhost"
port = 5432
user = "your_username"
password = "your_password"
database = "walmart_db"
```

## 💻 Usage

### Step 1: Data Cleaning and ETL

Open and run the Jupyter notebook:

```bash
jupyter notebook notebooks/Walmart.ipynb
```

The notebook will:
1. Load the raw CSV data
2. Clean and validate the data
3. Remove duplicates and handle missing values
4. Transform data types
5. Create calculated fields
6. Load data into PostgreSQL

### Step 2: Run SQL Analytics

Execute the SQL queries in PostgreSQL:

```bash
psql -U your_username -d walmart_db -f sql/walmart_pgsql_2.sql
```

Or use any PostgreSQL client (pgAdmin, DBeaver, etc.) to run individual queries.

## 🔄 Data Pipeline

### 1. **Data Extraction**
```python
df = pd.read_csv("Walmart.csv")
```

### 2. **Data Cleaning**
- Remove 51 duplicate records
- Handle 31 missing values
- Convert `unit_price` from string to float
- Validate data types

### 3. **Feature Engineering**
```python
df['total'] = df['unit_price'] * df['quantity']
```

### 4. **Data Loading**
```python
df.to_sql(name="walmart", con=engine_psql, if_exists="replace", index=False)
```

## ❓ Business Questions

### Q1: Payment Method Analysis
**Question:** What are the different payment methods, and how many transactions and items were sold through each?

**Query:**
```sql
SELECT payment_method, 
       COUNT(*) AS no_of_payment, 
       SUM(quantity) AS no_of_qty_sold
FROM walmart
GROUP BY payment_method;
```

### Q2: Highest Rated Category by Branch
**Question:** Which product category has the highest average rating in each branch?

**Query:**
```sql
SELECT * FROM (
    SELECT branch, category, AVG(rating) AS avg_rating, 
           RANK() OVER(PARTITION BY branch ORDER BY AVG(rating) DESC) AS rank
    FROM walmart
    GROUP BY branch, category
)
WHERE rank = 1;
```

### Q3: Busiest Day Analysis
**Question:** What is the busiest day of the week for each branch based on transaction volume?

**Query:**
```sql
SELECT * FROM (
    SELECT branch, 
           TO_CHAR(TO_DATE(date, 'DD/MM/YY'), 'Day') AS day_name,
           COUNT(*) AS no_transactions,
           RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank
    FROM walmart 
    GROUP BY branch, day_name
)
WHERE rank = 1;
```

### Q4: Quantity by Payment Method
**Question:** How many items were sold through each payment method?

**Query:**
```sql
SELECT payment_method, 
       SUM(quantity) AS total_qty
FROM walmart 
GROUP BY payment_method;
```

### Q5: Rating Distribution
**Question:** What are the average, minimum, and maximum ratings for each category in each city?

**Query:**
```sql
SELECT city, category,
       MIN(rating) AS min_rating,
       MAX(rating) AS max_rating, 
       AVG(rating) AS avg_rating
FROM walmart
GROUP BY city, category;
```

### Q6: Profitability by Category
**Question:** What is the total profit for each category?

**Query:**
```sql
SELECT category,
       SUM(total) AS total_revenue,
       SUM(total * profit_margin) AS profit
FROM walmart
GROUP BY category
ORDER BY profit DESC;
```

### Q7: Preferred Payment Method by Branch
**Question:** What is the most common payment method at each branch?

**Query:**
```sql
WITH cte AS (
    SELECT branch, payment_method,
           COUNT(*) as total_transaction,
           RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank
    FROM walmart
    GROUP BY branch, payment_method
)
SELECT * FROM cte
WHERE rank = 1;
```

### Q8: Sales by Time of Day
**Question:** How are sales distributed across different times of the day (Morning, Afternoon, Evening)?

**Query:**
```sql
SELECT branch, 
       CASE 
           WHEN EXTRACT(HOUR FROM(time::TIME)) < 12 THEN 'Morning'
           WHEN EXTRACT(HOUR FROM(time::TIME)) BETWEEN 12 AND 17 THEN 'Afternoon'
           ELSE 'Evening'
       END day_time,
       COUNT(*)
FROM walmart
GROUP BY branch, day_time
ORDER BY branch, COUNT(*) DESC;
```

## 🔍 Key Findings

1. **Data Quality:** Achieved 99.2% data retention with rigorous cleaning processes
2. **Payment Preferences:** Identified dominant payment methods by branch
3. **Peak Performance:** Determined busiest days and times for optimal staffing
4. **Category Insights:** Ranked categories by profitability and customer satisfaction
5. **Geographic Trends:** Analyzed rating patterns across different cities

## 📈 SQL Techniques Demonstrated

- **Window Functions:** RANK(), PARTITION BY
- **Common Table Expressions (CTEs)**
- **Aggregate Functions:** COUNT(), SUM(), AVG(), MIN(), MAX()
- **Date/Time Manipulation:** TO_CHAR(), TO_DATE(), EXTRACT()
- **Conditional Logic:** CASE statements
- **Subqueries and Joins**

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a new branch (`git checkout -b feature/improvement`)
3. Make your changes
4. Commit your changes (`git commit -am 'Add new feature'`)
5. Push to the branch (`git push origin feature/improvement`)
6. Create a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your Profile](https://linkedin.com/in/yourprofile)
- Email: your.email@example.com

## 🙏 Acknowledgments

- Dataset source: Walmart Sales Data
- Inspired by real-world retail analytics challenges
- Thanks to the open-source community for amazing tools

---

