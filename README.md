# my_firebase_auth_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# 🏨 Hotel_Finder Hotels

A **Flutter mobile application** built as part of the **Hotel_Finder Technical Assessment**.  
This app allows users to **sign in with Google (frontend only)**, view **popular hotels**, and perform **hotel searches** via the Hotel_Finder public API with **pagination support**.

---

## 🚀 Features

### 🧩 Page 1 - Google Sign In / Sign Up

- Frontend-only Google Sign-In screen
- Mock Google authentication flow to demonstrate understanding of GoogleAuth integration

### 🏠 Page 2 - Home Page (Hotel List)

- Displays a list of sample/popular hotels
- Integrates with Hotel_Finder’s `popularStay` API
- Clean UI built with Flutter widgets and provider-based state management

### 🔍 Page 3 - Search Results

- Search by **hotel name**, **city**, **state**, or **country**
- Uses Hotel_Finder’s `searchAutoComplete` API endpoint
- Supports **pagination** for large result sets
- Dynamic loading and error handling

---

## 🧠 Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Provider with ChangeNotifier
- **API Calls:** HTTP package
- **Architecture:** MVC pattern (Models, Controllers, Views)
- **Platform:** Android (tested), supports iOS/Web

---

## 🗂️ Project Structure
