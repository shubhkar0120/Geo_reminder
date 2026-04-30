# GeoRemind: Location-Based Reminder Application
## Final Year Project Overview

---

### 1. Introduction
**GeoRemind** is a cross-platform mobile application built using Flutter. Its primary purpose is to help users remember tasks based on their physical location rather than time. When a user creates a reminder, they select a specific location on the map and set a radius. If the user enters that defined area, the app automatically triggers a local push notification on their phone, reminding them of the task.

### 2. Core Features
* **Location-Based Triggers:** Alerts users when they arrive at or leave a specific geographical boundary (geofence).
* **Interactive Map:** Uses Google Maps to let users drop a pin, search for places, and visually adjust the geofence radius.
* **Background Monitoring:** The app continuously tracks the user's location in the background, ensuring reminders are triggered even when the app is closed.
* **Offline Storage:** All reminders are saved locally on the device, allowing the app to work quickly and securely without needing a constant internet connection for database access.
* **Map Overview:** A dedicated map screen showing all active reminders as colour-coded pins so the user can see their tasks geographically.

### 3. How It Works (User Flow)
1. **Granting Permissions:** On the first launch, the app asks the user for Location and Notification permissions. Location is required "Always" (background access) so it can trigger alerts while the phone is in the pocket.
2. **Adding a Reminder:** The user taps "Add Reminder". They enter a title and description, then open the map to select a place (e.g., "Grocery Store").
3. **Setting the Radius:** The user uses a slider to set a radius (e.g., 500 meters). A visual circle updates on the Google Map to show the exact trigger zone.
4. **Monitoring (Geofencing):** Once saved, the app registers a "Geofence" with the mobile operating system. 
5. **Notification:** When the phone's GPS detects that the user has crossed into that 500-meter circle, the system wakes up the app, which then sends a "You have a task here!" notification.

### 4. Technologies Used
* **Frontend Framework:** Flutter (Dart) — Allows a single codebase to run smoothly on both Android and iOS devices.
* **Maps & Location Services:** 
  * **Google Maps:** Used for displaying the interactive map, dropping pins, and showing geofence circles.
  * **Places API / Geocoding:** Used to search for specific locations and convert GPS coordinates into readable street addresses.
  * **Geofencing API:** Used to monitor the user's location efficiently without draining the battery.
* **Database:** Hive — A lightweight, lightning-fast NoSQL local database used to store reminder details offline.
* **State Management:** BLoC (Business Logic Component) Pattern — Ensures the app's user interface is cleanly separated from its background logic.
* **Architecture:** Clean Architecture — The code is divided into standard layers (Core, Data, Domain, Presentation) to make it professional, readable, and easy to maintain.

### 5. Why This Project Matters
Traditional to-do list apps rely on time (e.g., "Remind me at 5 PM"). However, many tasks are location-dependent rather than time-dependent (e.g., "Remind me to buy milk when I am near the supermarket"). GeoRemind bridges this gap by leveraging modern GPS and geofencing technologies, providing a smarter, context-aware utility tool.
