# Resort Booking System (SQL / DBMS Project)

A relational database design and query project simulating a full resort
booking system — covering room reservations, staff management, facility
usage, food ordering, invoicing, and payments.

## Overview

The system models a resort with multiple room types, staff roles, guest
facilities, and a restaurant menu. It supports the full guest lifecycle:
making a reservation, using facilities, ordering food, generating an
invoice, and processing payment — with automated business rules enforced
via constraints, stored procedures, and triggers.

## Entity Overview

- **Customers** — guest details (name, phone, email, CNIC, address)
- **Staff** — resort employees (Manager, Receptionist, Housekeeping,
  Concierge, Chef roles)
- **Room_Types** — room categories with base price and max capacity
  (e.g. Standard Single, Executive Suite, Presidential Suite)
- **Rooms** — individual rooms, linked to a room type and current
  reservation/status
- **Facilities** — resort amenities (pool, gym, spa, etc.) with hourly rates
- **Menu_Items** — restaurant menu with category and price
- **Reservations** — booking records linking customers to stay dates
- **Invoices** / **Payments** — billing and payment tracking, 1:1 with reservations
- **Res_Staff**, **Res_Fac**, **Res_Menu** — bridge tables linking
  reservations to the staff who managed them, facilities used, and food ordered
- **Reservations_Log**, **Staff_Log** — audit tables tracking deleted
  bookings and salary change history

## Entity Relationship Diagram

The database was designed starting from an ER diagram, then refined into
an Enhanced ER diagram (EERD) to properly resolve many-to-many
relationships (Reservations↔Staff, Reservations↔Facilities,
Reservations↔Menu Items) into dedicated bridge tables — `Res_Staff`,
`Res_Fac`, and `Res_Menu`.

*(ERD/EERD diagram images can be added here — see `/diagrams` if included.)*

## What's Included

| File | Contents |
|---|---|
| `01_schema.sql` | Table definitions, constraints, and sample seed data |
| `02_queries.sql` | Basic selection/filtering, aggregate functions, nested subqueries, all join types, UPDATE/DELETE examples |
| `03_functions.sql` | User-defined scalar and table-valued functions |
| `04_stored_procedures.sql` | Stored procedures for reservations, invoicing, and payments |
| `05_triggers.sql` | Triggers for automated room status updates and audit logging |

## Key Features Demonstrated

**Schema Design**
- Primary/foreign key constraints, `CHECK` constraints, `DEFAULT` values
- Bridge tables to properly normalize many-to-many relationships
- Audit/log tables for tracking historical changes

**Queries**
- Aggregate functions (`SUM`, `AVG`, `COUNT`, `MIN`, `MAX`)
- Nested/subqueries — scalar, `GROUP BY`/`HAVING`, and multi-row `IN` subqueries
- All join types — Inner, Left, Right, Full Outer, Cross, Self, and Equi joins

**Functions**
- Scalar function to calculate a customer's total historical spend
- Scalar function to estimate a stay's cost for quoting guests
- Table-valued function to list available rooms by type

**Stored Procedures**
- Reservation status updates with business-rule validation (can't mark
  "Completed" until the invoice is paid)
- Automated invoice generation, summing room + food + facility charges
- Payment processing wrapped in a transaction with rollback on failure
- Reservation creation with room-availability checking

**Triggers**
- Auto-free a room when its reservation is completed or cancelled
- Archive deleted reservations to a log table
- Track staff salary changes in a history log

## How to Run

This project was built for SQL Server (T-SQL syntax — `IDENTITY`,
`GETDATE()`, `sp_rename`, etc.).

1. Run `01_schema.sql` first to create the database, tables, and seed data
2. Run `03_functions.sql` to create the user-defined functions
3. Run `04_stored_procedures.sql` to create the stored procedures
4. Run `05_triggers.sql` to create the triggers
5. Run queries from `02_queries.sql` as needed to explore the data

## Note

Originally developed as a university DBMS lab project; rebuilt/documented
here as a personal portfolio project. Sample data is fictional/dummy data
for demonstration purposes only.

## Author

Taheer Abdullah
