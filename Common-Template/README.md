# LeakAlert

## 1. App Name

**LeakAlert** — Smart IoT Water Leakage Monitoring & Plumbing Protection App

---

## 2. App Description

**LeakAlert** is a modern, responsive Flutter Android application designed for real-time IoT water leakage monitoring across a three-floor residential building. Built with a clean blue-and-navy dashboard interface, LeakAlert enables homeowners and facility managers to monitor moisture and water flow sensors, visualize plumbing networks in both an interactive 2D blueprint and a 3D three-floor house view, control the main intake water valve, track water tank and heater zones, and respond immediately to leakage alerts.

---

## 3. Key Features

### Monitoring Dashboard & Navigation
- **Premium Blue & Navy UI**: Clean typography, elevated cards with smooth shadows, and semantic status badges.
- **Responsive Sidebar Navigation**: Persistent navigation rail on desktop/tablet and slide-out drawer on mobile with six core sections: **Dashboard**, **House Blueprint**, **Sensors**, **Alerts**, **Analytics**, and **Settings**.
- **Real-Time KPI Cards**: Live summary cards for **Total Sensors**, **Active Sensors**, **Detected Leaks**, **Water Flow** (L/min and daily total), and **Smart Valve Control**.

### Three-Floor Building Blueprint (2D & 3D)
- **Interactive 2D House Blueprint**: Architectural floorplans for **three floors** (**1st Floor • Ground Level**, **2nd Floor • Living Quarters**, and **3rd Floor • Attic & Roofline**) with floor-switching controls, wet-zone highlighting, and animated pipe flow pulses.
- **Water Tank & Utility Monitoring**: Dedicated monitoring of the **Roof Tank & Heater** zone (`Water Heater Tank` node on Floor 3) alongside Kitchen, Utility & Valve, Powder Room, Master Bath, Laundry, Guest Bath, Attic Bath, and HVAC & Drainage zones.
- **Interactive 3D House View**: Optional isometric 3D three-floor stacked view with drag-to-rotate, zoom in/out/reset controls, smooth animated transitions between floors, and animated water flow along pipes when the main valve is open.

### Full Sensor Management & Status Indicators
- **Add Sensors**: Easy tap-to-place placement mode directly on the 2D blueprint or via room/floor selection dialog.
- **Edit Sensors**: Rename sensors and update their floor, room, and `(X%, Y%)` placement coordinates.
- **Remove Sensors**: Select and remove sensors with a confirmation prompt.
- **Sensor Details**: Click any sensor to inspect its **Sensor ID**, **Name**, **Location**, **Battery %**, **Connection Status**, **Flow Rate**, and **Leakage Status**.
- **Color-Coded Status Indicators**:
  - **Green**: Normal / Active
  - **Red**: Leakage Detected
  - **Grey**: Offline
  - **Yellow**: Low Battery (`<= 20%`)

### Main Water Valve, Alerts & Notifications
- **Smart Main Water Valve**: Simulated **ON / OFF** main intake valve controls with live line pressure (`bar`) and **automatic shutoff** when a leak is detected.
- **Animated Instant Leak Alerts**: Pulsing alert banner displaying the exact leaking sensor, room, and floor with quick inspection and clear actions.
- **In-App Notification System**: Notification center and toast alerts for active leaks, offline sensors, and low battery nodes.
- **Alert History**: Filterable history (`All`, `Active`, `Resolved`) showing sensor names, locations, timestamps, flow rates, and leakage status.

### Analytics, Dark Mode & Local Storage
- **Water Usage Analytics**: Interactive **Daily** (24-hour) and **Weekly** (7-day) consumption bar charts, sensor uptime/moisture/peak flow metrics, and per-floor flow breakdown.
- **Dark Mode**: Working Dark/Light theme toggle in Settings with saved theme preference.
- **Local Persistence & Responsive Design**: Saves sensor placements, valve state, and user settings locally, adapting cleanly across mobile, tablet, and desktop screen sizes.

---

## 4. Technology Stack / Technical Aspects

- **Framework & Language**: Flutter & Dart (`SDK ^3.14.4`, Material 3)
- **State Management**: Reactive `ChangeNotifier` & `ListenableBuilder` architecture (`LeakMonitorService`)
- **2D & 3D Visualization**:
  - `CustomPainter` for 2D architectural rooms, walls, pipe networks, and animated flow particles
  - `Matrix4` perspective transforms, `GestureDetector` rotation, `AnimatedContainer`, and `AnimationController` for 3D three-floor visualization
- **Local Storage**: JSON-based local persistence (`LocalStorageService` using `dart:io` and `dart:convert` with web-safe fallback)
- **Testing & CI/CD**: Flutter widget tests (`flutter_test`) and GitHub Actions workflow (`.github/workflows/build-apk.yml`) for automated analysis, testing, and Android APK release builds

---

## 5. End User Benefits

- **Early Leak Prevention**: Instant visual, banner, and notification alerts pinpoint the exact floor and room before minor drips become costly water damage.
- **Automated Damage Mitigation**: Smart main valve auto-shutoff immediately stops water intake during critical leak events.
- **Intuitive Spatial Awareness**: Switching between the 2D blueprint and 3D three-floor house view makes it effortless to locate sensors, pipes, and the roof water tank.
- **Actionable Usage Insights**: Daily and weekly water flow charts help households track consumption patterns and spot abnormal usage.
- **Comfortable Anytime Viewing**: Persistent Dark/Light mode and responsive layouts provide a smooth experience on phones, tablets, and larger screens.

---

## 6. Project Outcomes

- Delivered a complete, structured Flutter IoT water monitoring application (`LeakAlert`) preserving a modular `models / services / theme / widgets / screens` architecture.
- Implemented end-to-end interactive workflows covering 3-floor 2D/3D visualization, full sensor CRUD, smart valve automation, alert history, analytics, notifications, local persistence, and theme switching.
- Configured automated GitHub Actions CI/CD to run `flutter analyze`, `flutter test`, and publish downloadable Android `.apk` releases directly from the repository.
