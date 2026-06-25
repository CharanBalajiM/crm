# Sree Balaji CRM - UI/UX Theme & Design Guidelines

## Overview

The UI should reflect the identity of **Sree Balaji Advertising**, a trusted family business established in **2000**.

The application should feel like a premium internal business management system—not a generic Flutter CRUD application or a colorful startup dashboard.

### Design Inspiration

- Apple
- Linear
- Notion
- Stripe Dashboard
- Material 3 (Customized)

---

# Design Philosophy

The application should communicate:

- Trust
- Professionalism
- Elegance
- Simplicity
- Heritage
- Premium Quality

The design should use generous whitespace, subtle colors, and excellent typography.

---

# Visual Theme

## Primary Color

Use the company's forest green.

```text
#1F5E4A
```

Use for:

- Primary Buttons
- FAB
- Active Navigation
- Icons
- Status Highlights
- Section Accents

---

## Background

Use an off-white background.

```text
#FAFAF8
```

Avoid pure white backgrounds.

---

## Surface

```text
#FFFFFF
```

Cards and dialogs.

---

## Surface Variant

```text
#F5F2EB
```

Use for highlighted containers and secondary cards.

---

## Border

```text
#E8E8E3
```

Very subtle borders.

---

## Text Colors

Primary

```text
#1E1E1E
```

Secondary

```text
#6E6E6E
```

Disabled

```text
#A0A0A0
```

---

# Typography

## Headings

Use:

- Cormorant Garamond

or

- Libre Baskerville

These match the elegant branding.

---

## Body

Use:

- Inter

or

- Manrope

---

# Border Radius

Cards

```text
20px
```

Buttons

```text
12px
```

Text Fields

```text
14px
```

---

# Shadows

Use only soft shadows.

Avoid heavy elevation.

Example

```text
Blur: 12

Opacity: 5%
```

---

# Icons

Use

Material Symbols Rounded (Filled)

Avoid outlined icons.

---

# Dashboard Layout

Instead of displaying identical statistic cards, establish a clear visual hierarchy.

## Layout

```
Hero Header

↓

Primary KPI Card

↓

Secondary KPI Cards

↓

Quick Actions

↓

Recent Orders

↓

Recent Customers

↓

Activity Timeline

↓

Portfolio Preview
```

---

# Hero Header

The dashboard should begin with a branded header.

Contents

- Greeting
- Company Name
- Company Slogan
- Current Date
- Notification Button

Example

```
Good Morning, Arun 👋

Sree Balaji Advertising

Making You Visible Since 2000

Wednesday • 25 June
```

The header should use the primary green background with white typography.

---

# Dashboard Cards

Do not make every statistic card identical.

## Primary Card

Highlight the most important KPI.

Example

```
Active Orders

12

3 Currently in Design
```

This card should be larger than the others.

---

## Secondary Cards

Examples

- Customers
- Printing
- Portfolio
- Delivered Orders

These should be smaller supporting cards.

---

# Status Colors

Each order status should have its own subtle color.

| Status     | Color  |
| ---------- | ------ |
| Inquiry    | Grey   |
| Design     | Amber  |
| Printing   | Blue   |
| Dispatched | Purple |
| Delivered  | Green  |

Do not use the same green for every status.

---

# Quick Actions

Place directly below dashboard statistics.

Include

- New Customer
- New Order
- Add Portfolio

These should be displayed as rounded action buttons.

---

# Recent Orders

Cards should contain

- Customer Name
- Product
- Quantity
- Due Date
- Status Badge

Example

```
ABC Engineering College

Admission Board

150 Pieces

Due Tomorrow

[ Printing ]
```

Avoid clutter.

---

# Recent Customers

Display

- Initial Avatar
- Institution Name
- Category
- Last Order

Generate avatars using customer initials instead of placeholder images.

Example

```
AE

ABC Engineering College

College
```

---

# Activity Timeline

Display recent business activity.

Example

```
Today

✔ Order Created

ABC Engineering College

09:30 AM

--------------------------

Yesterday

✔ Order Delivered

XYZ School

03:15 PM
```

This should resemble a professional activity feed.

---

# Portfolio Preview

Show recently completed projects.

Each card should display

- Cover Image
- Customer Name
- Product
- Completion Date

---

# Bottom Navigation

Five navigation items

- Dashboard
- Customers
- Orders
- Portfolio
- Profile

Design

- White Background
- Green Selected Icon
- Grey Unselected Icons
- Minimal Labels
- Smooth Selection Animation

---

# Floating Action Button

Use an Extended FAB.

```
+ New
```

Expands to

- Create Customer
- Create Order

---

# Search

Search bars should have

- Rounded Corners
- Light Grey Background
- Search Icon
- No Heavy Borders

---

# Forms

Use Material 3 input fields.

Maintain consistent spacing.

Provide clear labels.

Validation messages should use the error color.

---

# Empty States

Each empty screen should contain

- Minimal Illustration
- Title
- Short Description
- Primary Action Button

Example

```
No Orders Yet

Create your first order to begin managing customer requests.
```

---

# Animations

Allowed

- Fade
- Slide
- Scale

Avoid

- Bounce
- Elastic
- Flashy Effects

Animations should feel subtle and premium.

---

# Overall User Experience

The CRM should feel like software built for a business with over two decades of trust and experience.

Every screen should prioritize:

- Readability
- Simplicity
- Consistency
- Professionalism

The interface should leave users with the impression that the application is stable, polished, and designed specifically for Sree Balaji Advertising.
