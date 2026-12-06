# 🌌 Epilogue (독자의 에필로그)

<p align="center">
  <img src="assets/images/orvlogo.png" alt="Epilogue Logo" width="140" />
</p>

<p align="center">
  <strong>An open-source, distraction-free EPUB & web novel reader and authoring studio for Android, Linux, and Windows.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Linux%20%7C%20Windows-brightgreen.svg" alt="Platform" />
  <img src="https://img.shields.io/badge/Flutter-%3E%3D3.10.0-02569B.svg?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%3E%3D3.0.0-0175C2.svg?logo=dart" alt="Dart" />
  <a href="https://discord.gg/dBSRDDrNUV"><img src="https://img.shields.io/badge/Discord-Join%20Chat-5865F2?logo=discord&logoColor=white" alt="Discord" /></a>
  <img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License" />
</p>

<p align="center">
  <a href="https://etherealinsanity.github.io/Epilogue/"><strong>🌐 Website</strong></a> •
  <a href="https://discord.gg/dBSRDDrNUV"><strong>💬 Discord</strong></a> •
  <a href="https://github.com/EtherealInsanity/Epilogue/releases"><strong>📦 Releases</strong></a>
</p>

---

Built for 500+ chapter epics, light novels, and long-running web fiction (like *Omniscient Reader's Viewpoint*, *Lord of the Mysteries*, and *Shadow Slave*), **Epilogue** (`com.epilogue.read`) pairs a fast, paper-pure Flutter reader with *Star Stream* reading progression.

## ✨ Key Features

- **Distraction-Free Reading**: Zero ads, no trackers, no login walls. Supports **Continuous Scroll** and **Page-Turn** modes, dynamic viewport text budgeting, embedded EPUB CSS styling, pinch-to-zoom images, and an optional CRT scanline shader.
- **Themes**: Switch between **Paper Light**, **Sepia Warm**, **Slate Gray**, **OLED Dark**, and **The Fourth Wall** mode.
- **Epilogue Studio** *(optional)*: Built-in EPUB 3.3 / 2 authoring suite with Visual/Markdown/XHTML editing, genre templates, drag-and-drop chapter ordering, pre-flight linter with 1-click auto-repair, and EPUB export.
- **Star Stream Progression**: Earn Coins, clear 150+ Scenarios, and unlock 234 Constellation Modifiers & 45 Fables as you read. Includes **Retrocognition** to scan existing EPUBs and back-credit your lifetime reading stats.
- **Quotes & Highlights**: Color-code passages with 5 constellation palettes, attach notes, and search them in the Archives.
- **Library & Sync**: 2:3 poster grid, custom shelves, in-app file explorer, WebDAV & Google Drive cloud backup, and an in-app GitHub Releases updater.

---

## 📦 Download & Installation

Pre-built binaries are available on the [**GitHub Releases Page**](https://github.com/EtherealInsanity/Epilogue/releases):

- **Android**: `arm64-v8a` (recommended for most modern phones), `universal`, `armeabi-v7a`, and `x86_64` APKs.
- **Linux (x86_64)**: `.tar.gz` / `.zip` native GTK3 bundle.
- **Windows (x64)**: `.zip` native Win32 bundle.

---

## 🛠️ Building from Source

**Prerequisites:** Flutter SDK (`>= 3.10.0`), Android SDK (API 35) + OpenJDK 17 for Android, CMake/Ninja/GTK3 headers for Linux, or Visual Studio 2022 (C++ desktop) for Windows.

```bash
git clone https://github.com/EtherealInsanity/Epilogue.git
cd Epilogue
flutter pub get
flutter analyze
flutter test
flutter run
```

To build release packages:
```bash
flutter build apk --release --split-per-abi
flutter build linux --release
flutter build windows --release
```

---

## 💬 Community & Support

- **Discord**: [Join Epilogue on Discord](https://discord.gg/dBSRDDrNUV)
- **Issues & Feature Requests**: [GitHub Issues](https://github.com/EtherealInsanity/Epilogue/issues)
- **Website**: [etherealinsanity.github.io/Epilogue](https://etherealinsanity.github.io/Epilogue/)

---

## 📜 Disclaimer & License

*Omniscient Reader's Viewpoint* (전지적 독자 시점) is created by **Sing Shong** (싱숑) and published by **Munpia**. Epilogue is a non-commercial, open-source fan project.

Licensed under the [MIT License](LICENSE).
