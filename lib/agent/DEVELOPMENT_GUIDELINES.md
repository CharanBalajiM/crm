# Content IQ - Development Guidelines

This document outlines the strict coding standards, naming conventions, and architectural rules to be followed throughout the development of the **Content IQ** Flutter application.

---

## 1. Project Structure & Architecture

- **Target Framework:** Flutter (Mobile App).
- **Clean Architecture:** Keep code modular. Business logic (services/state) must be completely separated from UI presentation.

---

## 2. File & Naming Conventions

- **File Naming Convention:** All `.dart` files must follow the **snake_case** naming convention, using lowercase letters and underscores between words (e.g., `main_screen.dart`, `auth_service.dart`, `app_colors.dart`).
- **PascalCase Class Names:** Classes must be written in PascalCase (e.g., `class HomeScreen extends StatefulWidget`).

---

## 3. Function & Method Structure

- **Keep Methods Short:** Every function and method must be concise and do only one thing.
- **Refactor Long Code:** If a method becomes too long, extract sub-logics/widgets into separate helper functions or components, and call/reference them in the main function.
- **Clean UI Declarations:** Keep the main `build` method of widgets clean by extracting complex sub-layouts into smaller private helper methods or separate widgets.

---

## 4. Screen Layout & Code Flow

- **Top-to-Bottom Flow:** Screen layouts and code declarations must flow sequentially from top to bottom.
- Helper methods or widget build blocks must be ordered in the same sequence as they appear visually on the screen (e.g., Header widget first, then Body, then Footer).
- Ensure variables and state initialization are always declared at the top of the class, followed by lifecycle methods (`initState`, `dispose`), followed by helper methods, and ending with the main `build` method.

---

## 5. Standardized Error Handling

- **Constant Error Format:** Use a uniform class/model for representing errors across the app.
- **Visual Consistency:** All errors must be handled gracefully and displayed using a consistent error message component (e.g., banner, dialog, or inline error widget) with clear action buttons (like "Retry").
- **Try-Catch Wrapper:** Every service layer call (API, Local DB) must be wrapped in structured try-catch blocks returning custom error responses.

---

## 6. Production Ready Code

- No placeholder screens or hardcoded layouts for the final submission.
- Implement proper state boundaries (Loading, Success, Empty, Error).
- Ensure the code builds clean without warnings or analysis errors.
