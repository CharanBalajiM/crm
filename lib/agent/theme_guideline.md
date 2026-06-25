# UI/UX Design System Specification

## Overview

The UI of **Sree Balaji CRM** should follow the same visual identity as the company's visiting card.

The application should feel like an established business management system rather than a modern startup dashboard. The focus is on **simplicity, trust, elegance, and professionalism**.

Design inspiration comes from:

- Apple
- Notion
- Linear
- Stripe Dashboard
- Material 3 (Customized)

Avoid flashy colors, gradients, oversized cards, or excessive animations.

---

# Design Principles

The UI should communicate:

- Professional
- Premium
- Minimal
- Elegant
- Calm
- Trustworthy

The interface should have plenty of whitespace and avoid visual clutter.

---

# Color Palette

## Primary Color

Use a deep forest green similar to the company's branding.

```dart
Primary Color
#1F5E4A
```

Used for:

- Primary Buttons
- FAB
- Selected Navigation Items
- Icons
- Active Chips
- Highlights

---

## Background

```dart
#FAFAF8
```

Use an off-white background instead of pure white to create a softer and more premium appearance.

---

## Surface

```dart
#FFFFFF
```

Used for:

- Cards
- Dialogs
- Bottom Sheets

---

## Surface Variant

```dart
#F5F2EB
```

Used for:

- Light Containers
- Secondary Cards
- Empty States

---

## Border

```dart
#E8E8E3
```

Very subtle borders only where necessary.

---

## Divider

```dart
#D8D8D2
```

---

## Text Colors

Primary Text

```dart
#1E1E1E
```

Secondary Text

```dart
#6E6E6E
```

Disabled Text

```dart
#A0A0A0
```

---

## Status Colors

Success

```dart
#2E7D32
```

Warning

```dart
#C48A00
```

Error

```dart
#B3261E
```

---

# Typography

## Headings

Use one of the following:

- Cormorant Garamond
- Libre Baskerville

These fonts reflect the elegant style of the business branding.

Examples

- Dashboard
- Customers
- Orders
- Profile

---

## Body Text

Use:

- Inter

or

- Manrope

These fonts provide excellent readability while maintaining a premium appearance.

---

# Spacing

The application should use generous spacing.

Recommended spacing scale

```text
4
8
12
16
24
32
```

Avoid cramped layouts.

---

# Border Radius

Cards

```text
16 px
```

Buttons

```text
10 px
```

Dialogs

```text
16 px
```

Text Fields

```text
12 px
```

---

# Shadows

Use extremely soft shadows.

Example

```text
Blur Radius

12

Opacity

5%
```

Avoid heavy elevation.

---

# Icons

Use

Material Symbols Rounded (Filled)

Do not use outlined icons unless specifically required.

Icons should use the primary green color where appropriate.

---

# Buttons

Primary Button

- Forest Green Background
- White Text
- Rounded Corners

Secondary Button

- White Background
- Green Border
- Green Text

Text Button

- Green Text Only

---

# Cards

Cards should be clean with plenty of whitespace.

Avoid adding unnecessary icons or decorations.

Example

---

ABC Engineering College

Principal

Mr. Ramesh

Last Order

12 April 2026

---

Cards should feel lightweight and readable.

---

# Dashboard

The dashboard should present business information clearly.

Use small statistic cards.

Example

---

Customers

48

+2 This Month

---

Recent Orders

Recent Customers

Activity Timeline

Everything should be easy to scan at a glance.

---

# Bottom Navigation

Style

- White Background
- Green Selected Icon
- Grey Unselected Icons
- Minimal Labels
- No excessive animations

---

# Floating Action Button

Use a single floating action button.

Color

Forest Green

Icon

White Add Icon

Expands to

- Create Customer
- Create Order

---

# Activity Timeline

The timeline should resemble a clean activity feed.

Example

Today

✔ Order Created

ABC Engineering College

09:30 AM

---

Yesterday

✔ Order Delivered

XYZ School

03:15 PM

---

Use simple dividers and timestamps.

---

# Search

Search bars should be minimal.

Rounded corners.

Light grey background.

Leading search icon.

No heavy borders.

---

# Forms

Use Material 3 text fields.

Consistent spacing between fields.

Clear labels.

Minimal helper text.

Validation messages should use the error color.

---

# Tables & Lists

Avoid dense tables.

Prefer modern list cards with clear hierarchy.

Display only important information.

Use detail screens for additional information.

---

# Empty States

Every empty screen should include

- Minimal illustration or icon
- Short title
- Small description
- Primary action button

Example

No Orders Yet

Create your first order to start managing customer requests.

---

# Animations

Animations should be subtle.

Allowed

- Fade
- Slide
- Scale

Avoid

- Bounce
- Elastic
- Oversized transitions
- Flashy effects

---

# Overall Visual Style

The application should feel like software built for a business that has been operating successfully since 2000.

The design should prioritize:

- Trust
- Simplicity
- Readability
- Professionalism
- Long-term usability

The CRM should feel like a premium internal business application rather than a colorful marketing app.
