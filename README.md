# LoFo (Lost and Found) 🔍

**LoFo** is a dual-role iOS application developed during the **Apple Developer Academy**. It is designed to bridge the communication gap between finders and their lost items within the Academy community. By utilizing machine learning and cloud synchronization, LoFo makes the process of recovering lost items faster and more organized.

---

## 🌟 Overview

The app serves two distinct user groups:
* **Admins (Facility Managers):** Can log found items by taking a photo. The app uses an integrated **Core ML** model to automatically identify the object, reducing manual entry.
* **Users (Academy Members):** Can browse a real-time feed of found items to quickly locate and claim their belongings.

## 🚀 Features

* **Smart Item Identification:** Utilizes **Core ML** and the **Vision framework** to analyze camera frames and suggest item categories (e.g., "Electronics," "Keys," "Wallets").
* **Real-time Cloud Sync:** Powered by **CloudKit**, ensuring that as soon as an Admin logs an item, it is visible to the Users.
* **Custom Camera Interface:** Built with **UIKit** to provide a high-performance photography experience tailored for item documentation.
* **Collaborative Design:** The UI was built with **SwiftUI**, translated from high-fidelity prototypes provided by our dedicated design team.

## 🛠 Tech Stack

| Framework | Purpose |
| :--- | :--- |
| **SwiftUI** | Declarative UI for a responsive and modern user experience. |
| **CloudKit** | Centralized database for real-time synchronization and storage. |
| **Core ML / Vision** | Image classification to assist Admins in identifying lost items. |
| **UIKit** | Advanced camera integration and image handling. |

## 📸 How It Works

1.  **Capture:** Admin gets an item and opens the custom camera.
2.  **Identify:** The app suggests a name/category for the item using on-device ML.
3.  **Upload:** Data is saved to **CloudKit**.
4.  **Recover:** Users receive updates and browse the "Found" gallery to claim their item.
