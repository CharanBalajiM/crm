# Sree Balaji CRM - Project Specification (MVP v1.0)

## Project Overview

### About the Business

Sree Balaji Advertising is a family-owned advertising business established in **2000** and headquartered in **Erode, Tamil Nadu**. The company primarily serves schools and colleges across Tamil Nadu by providing Sunpack advertising boards, no-parking boards, and other signage solutions.

The company follows an agency-based business model:

- Customer places an order.
- Design is created by a designer.
- Final design is sent to a printing agency.
- Printing agency manufactures the product.
- Product is shipped directly to the customer.

The business does not own printing machinery and operates through trusted relationships with customers and vendors.

---

# Project Goal

Develop an internal CRM (Customer Relationship Management) application that digitizes the daily workflow of the business.

This application is **not** intended to be a SaaS product. It is an internal business tool designed for managing customers, orders, portfolio, and business activities.

---

# Tech Stack

## Frontend

- Flutter
- Dart
- Material 3
- BLoC Architecture

## Backend

- Firebase Firestore
- Firebase Storage

## Authentication

Use local authentication only.

- PIN Authentication
- Biometric Authentication (Future)
- flutter_secure_storage
- local_auth package

Firebase Authentication will **not** be used.

---

# Architecture

The application should follow Clean Architecture.

```
Presentation
    Screens
    Widgets
    BLoCs

Domain
    Models
    Repositories

Data
    Firebase Services
    Repository Implementations
```

The project should be scalable and maintainable.

---

# Design Principles

The application should have a premium business appearance.

Style Guidelines:

- Minimal UI
- Professional
- Material 3
- Plenty of whitespace
- Rounded cards
- Soft shadows
- Green accent color
- Smooth animations
- Responsive layouts
- Consistent spacing

The UI should resemble a modern business application rather than a basic CRUD app.

---

# Application Modules

## 1. Dashboard

Purpose

Provide a quick overview of the business.

### Dashboard Cards

- Total Customers
- Active Orders
- Orders by Status
- Total Portfolio Items

### Sections

Recent Customers

Recent Orders

Activity Timeline

---

## Activity Timeline

Every important action should automatically generate a timeline entry.

Examples

- Customer Created
- Customer Updated
- Customer Deleted
- Order Created
- Order Updated
- Order Status Changed
- Portfolio Item Added

Example Timeline

```
09:20 AM

Order Created

ABC Engineering College

Admission Board

----------------------

Yesterday

Customer Added

Sri Krishna Hospital

----------------------

2 Days Ago

Order Delivered

XYZ School
```

The Dashboard should display the most recent activities.

---

# 2. Customer Management

Purpose

Manage all business customers.

## Customer List

Features

- Search
- Filter
- Sort

Categories

- School
- College
- Hospital
- Business

## Customer Details

Fields

- Institution Name
- Contact Person
- Phone Number
- Email Address
- Address
- Category
- Customer Since
- Last Order Date
- Notes

Display all previous orders associated with the customer.

### Actions

- Call
- WhatsApp
- Edit
- Delete

---

# 3. Order Management

Purpose

Manage all customer orders.

## Order List

Features

- Search
- Filter by Status
- Sort

Statuses

- Inquiry
- Design
- Printing
- Dispatched
- Delivered

## Order Details

Fields

- Customer
- Product
- Material
- Size
- Quantity
- Description
- Images
- Status
- Created Date
- Expected Delivery Date

Each order should maintain its own history.

Example

```
Order Created

↓

Design Started

↓

Printing Started

↓

Dispatched

↓

Delivered
```

---

# 4. Portfolio

Purpose

Maintain a gallery of completed projects.

Gallery View

Each item contains

- Cover Image
- Customer Name
- Product
- Completion Date

Portfolio Details

- Multiple Images
- Description
- Customer
- Related Order

Images will be stored in Firebase Storage.

---

# 5. Profile

Contains

- Business Information
- About Application
- Lock Application
- Future Settings

---

# 6. Floating Action Button

A global Floating Action Button should be available throughout the application.

Actions

```
+

Create Customer

Create Order
```

---

# Firebase Database Structure

Firestore Collections

```
customers

orders

portfolio

activities
```

Firebase Storage

```
portfolio/

orders/
```

---

# Folder Structure

```
lib/

core/
    constants/
    theme/
    services/
    utils/

features/
    dashboard/
    customers/
    orders/
    portfolio/
    profile/

models/

repositories/

widgets/

main.dart
```

---

# Future Scope (Not Part of MVP)

The following features should **not** be implemented in Version 1.0.

- Push Notifications
- Revenue Analytics
- Payment Tracking
- Quotation Generator
- Invoice Generator
- Vendor Management
- Designer Management
- Reports
- AI Features
- Multi-user Roles
- Cloud Authentication

These modules are planned for future releases.

---

# Development Goals

The application should prioritize:

- Clean Architecture
- Maintainable Code
- Reusable Components
- Scalable Folder Structure
- Responsive UI
- Smooth User Experience
- Firebase Best Practices

The MVP should be polished enough to be used as the primary day-to-day management application for Sree Balaji Advertising.
