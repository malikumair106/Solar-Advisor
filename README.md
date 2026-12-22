# ☀️ Solar Advisor

**A Flutter-Based Solar Energy Planning and Product Advisory Application**

Solar Advisor is a cross-platform application developed using Flutter and Dart to help homeowners make informed decisions about solar energy systems. The application provides tools for estimating solar requirements, exploring solar products, comparing available options, and planning estimated installation costs through a simple and user-friendly interface.

The primary objective of Solar Advisor is to simplify the solar planning process by bringing essential information and planning tools together in one application.

---

## 📌 Project Overview

Choosing an appropriate solar system can be challenging for homeowners due to limited technical knowledge, different product options, and uncertainty about system requirements and costs.

Solar Advisor addresses these challenges by providing a centralized platform where users can:

- Estimate their electricity requirements.
- Calculate estimated solar system requirements.
- Explore available solar products.
- View detailed product information.
- Compare different solar products.
- Estimate solar system costs.
- Save solar plans and products for future reference.
- Manage their user profile.

## ✨ Key Features

### 1. User Authentication
- User registration and login.
- Supabase-based authentication.
- User profile information management.
- Logout functionality.

### 2. Solar Requirement Calculator
- Select household appliances.
- Enter appliance power consumption and daily usage.
- Estimate daily electricity consumption.
- Calculate estimated solar system requirements.

### 3. Solar Products Catalog
- Browse available solar products.
- Explore solar panels, inverters, and batteries.
- View product specifications and details.
- Navigate through product categories.

### 4. Product Comparison
- Select products for comparison.
- Compare product specifications.
- Review available product information to support purchasing decisions.

### 5. Cost Estimation
- Estimate solar system costs.
- Review estimated system expenses.
- Support preliminary solar installation planning.

### 6. Saved Plans
- Save calculated solar plans.
- Access previously saved plans.
- Manage saved planning information.

### 7. Saved Products
- Save interesting solar products.
- View saved products separately.
- Remove products from the saved list.

### 8. User Profile
- View user information.
- Update profile name.
- Manage account-related actions.

### 9. Dashboard
- Centralized home dashboard.
- Navigation to application modules.
- Organized access to major features.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Supabase | Authentication and cloud services |
| Hive CE | Local data persistence |
| Provider | State management |
| Material UI | User interface components |

---

## 🏗️ Project Architecture

Solar Advisor follows a modular project structure that separates application screens, data models, database operations, services, and shared state management.

```text
lib/
│
├── main.dart
│
├── config/
│   └── supabase_config.dart
│
├── database/
│   ├── hive_database.dart
│   └── supabase_database.dart
│
├── models/
│   ├── appliance_model.dart
│   ├── solar_plan_model.dart
│   └── user_model.dart
│
├── providers/
│   └── user_provider.dart
│
├── screens/
│   ├── auth_screen.dart
│   ├── home_screen.dart
│   ├── solar_calculator_screen.dart
│   ├── products_screen.dart
│   ├── product_details_screen.dart
│   ├── compare_screen.dart
│   ├── cost_estimation_screen.dart
│   ├── saved_plans_screen.dart
│   ├── saved_products_screen.dart
│   ├── profile_screen.dart
│   └── loading_screen.dart
│
├── services/
│   ├── hive_service.dart
│   └── solar_calculator_service.dart
│
├── theme/
│   └── app_theme.dart
│
└── widgets/
    ├── benefit_row.dart
    └── service_card.dart
```

### Architectural Components

- **Screens:** Handle application interfaces and user interactions.
- **Models:** Define the structure of application data.
- **Database:** Handle local and cloud database operations.
- **Services:** Contain reusable application logic and operations.
- **Providers:** Manage shared application state.
- **Widgets:** Provide reusable UI components.
- **Config:** Contains application configuration.

---

## ⚙️ Installation and Setup

### Prerequisites

Make sure the following tools are installed:

- Flutter SDK
- Dart SDK
- Visual Studio Code or Android Studio
- Git
- A Supabase account

### 1. Clone the Repository

```bash
git clone https://github.com/malikumair106/Solar-Advisor.git
```

### 2. Navigate to the Project Directory

```bash
cd Solar-Advisor
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Supabase

Create a Supabase project and configure the required project URL and publishable/anonymous client key in the application's Supabase configuration.

Update:

```text
lib/config/supabase_config.dart
```

Do not commit private credentials, service-role keys, or other secrets to GitHub.

### 5. Run the Application

For Chrome:

```bash
flutter run -d chrome
```

For an available Android device:

```bash
flutter run
```

---

## 📦 Build APK

To generate an Android release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🎯 Project Objectives

The main objectives of Solar Advisor are:

1. Make solar system planning easier for homeowners.
2. Help users understand their household electricity requirements.
3. Provide access to solar product information.
4. Enable product comparison for informed decision-making.
5. Provide preliminary solar cost estimation.
6. Offer a convenient way to save and manage solar plans.

---

## 🔮 Future Improvements

Potential future enhancements include:

- Live solar product pricing and availability.
- More detailed installation cost breakdowns.
- Improved solar generation estimates based on geographical location.
- Integration with real-time solar market information.
- Additional solar planning and analytical tools.

---

## ⚠️ Disclaimer

Solar Advisor is intended as a preliminary solar planning and product advisory tool. Its calculated requirements and cost estimates are indicative and should not replace a professional site assessment, electrical inspection, or consultation with a qualified solar installation professional.

Product information and estimates may vary depending on actual market conditions and installation requirements.

---

## 👨‍💻 Development

**Project Name:** Solar Advisor  
**Platform:** Flutter  
**Language:** Dart  
**Project Type:** Academic Semester Project

---

## 📄 License

This project was developed for academic and educational purposes.