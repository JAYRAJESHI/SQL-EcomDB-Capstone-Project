# EcomDB: An E-Commerce Platform Database

SQL Capstone Project covering database design, joins, window functions, stored procedures, triggers, and access control — built using MySQL.

## Project Overview

This project simulates a simple e-commerce platform, with customers, products, and orders. It covers everything from basic table design to advanced database programmability.

## Phases Covered

**Phase 1 — Database Setup & Basic Commands**
Schema design (customers, products, orders), constraints (PRIMARY KEY, FOREIGN KEY, UNIQUE), data insertion, basic filtering, UPDATE, and DELETE using a subquery.

**Phase 2 — Intermediate Queries & Aggregations**
Multi-table JOINs, a reusable VIEW for customer spending, GROUP BY aggregations, and subquery-based filtering.

**Phase 3 — Advanced Concepts (Window Functions & Indexing)**
ROW_NUMBER(), RANK(), DENSE_RANK() for ranking products by category, running totals using window functions, and indexing for query performance.

**Phase 4 — Programmability (Stored Procedures & Triggers)**
An AFTER INSERT trigger for automatic audit logging, and a stored procedure (PlaceOrder) with transaction handling (COMMIT/ROLLBACK) for stock validation.

**Phase 5 — Security & User Permissions**
Creating a MySQL user, granting/revoking SELECT permissions on specific tables.

## Tech Used

- MySQL / MySQL Workbench

## How to Run

1. Open the `.sql` file in MySQL Workbench.
2. Run the script from top to bottom — each phase builds on the previous one.
3. Some sections (like the stored procedure) include test CALL statements to verify the logic.

## Author

Jayraj Eshi — 
