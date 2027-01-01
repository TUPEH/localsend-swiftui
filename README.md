LocalSend SwiftUI

<p align="center">
  <img src="assets/localsend-swiftui-logo.png" alt="LocalSend SwiftUI" width="160" />
</p>
<h1 align="center">LocalSend SwiftUI</h1>
<p align="center">
  A native iOS client rewrite of LocalSend, built with SwiftUI.
</p>
<p align="center">
  <strong>SwiftUI · Swift · Rust · FFI</strong>
</p>
<p align="center">
  <img src="https://img.shields.io/badge/platform-iOS-007AFF?style=flat-square&logo=apple" />
  <img src="https://img.shields.io/badge/interface-SwiftUI-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/status-Early%20Development-orange?style=flat-square" />
</p>

⸻

Overview

LocalSend SwiftUI is an independent project that aims to rebuild the iOS client of LocalSend using Apple’s native technologies.

The goal is to create a fully native iPhone experience with SwiftUI, moving away from the original Flutter-based iOS interface while retaining compatibility with the official LocalSend ecosystem.

Rather than simply wrapping the existing application, this project develops a dedicated Swift application layer, with the intention of integrating the official LocalSend Rust Core through a native FFI bridge.

The project is under active development. The native application foundation and initial file-selection workflow are being implemented before core networking and file-transfer integration.

Project Goals

* Native by design — Build the iOS experience with SwiftUI and Apple’s native frameworks.
* iPhone-focused — Concentrate on the iOS application rather than maintaining unnecessary platform-specific components.
* Official Rust Core — Reuse LocalSend’s established protocol and transfer implementation instead of reinventing it.
* Modular architecture — Separate UI, application logic, storage, and core communication.
* Cross-platform compatibility — Preserve interoperability with existing LocalSend clients.
* Open development — Maintain a transparent development process and publish the project on GitHub.

Current Features

The following components have been implemented or started:

Component	Status
Native SwiftUI application foundation	Implemented
Three-tab navigation	Implemented
Send interface	Initial implementation
Receive interface	Initial implementation
Settings interface	Initial implementation
File selection through iOS Files	Implemented
Multiple file selection	Implemented
Selected file list and removal	Implemented
File count and total size	Implemented
JSON-based file persistence	Implemented
Security-Scoped Bookmark handling	Implemented
File permission restoration	Implemented
Duplicate file detection	Implemented
Device selection interface	Initial implementation
Transfer preparation state	Initial implementation
Actual network device discovery	Not integrated
Actual file transmission	Not implemented
Rust Core integration	Planned
Native FFI bridge	Planned

Important: The current Send Files action only enters the preparation state. Actual device discovery, network communication, and file transmission have not yet been integrated.

Interface

The application is organized around three primary tabs:

* Send — Select files, review selected items, and prepare transfers.
* Receive — The native receiving interface.
* Settings — Application preferences and configuration.

The Send workflow is designed to support multiple content types in the future:

* Files
* Folders
* Images
* Text
* Clipboard content

The long-term UI direction includes a dedicated floating Send Files action above the native tab bar, keeping the primary transfer action accessible without overcrowding the interface.

Technology Stack

Layer	Technology
UI	SwiftUI
Application logic	Swift
State management	Swift Observation
Local persistence	JSON / FileManager
File permissions	Security-Scoped Bookmarks
Core functionality	Official LocalSend Rust Core
Native integration	C ABI / FFI
IDE	Xcode
Rust dependency management	Cargo

Architecture

The intended architecture separates the native interface from the underlying transfer implementation.

LocalSend SwiftUI
│
├── App
│   ├── LocalSendApp
│   └── RootTabView
│
├── Features
│   ├── Send
│   │   ├── Models
│   │   ├── ViewModels
│   │   ├── Views
│   │   └── Storage
│   │
│   ├── Receive
│   │
│   └── Settings
│
├── Native Bridge (Planned)
│   └── C ABI / FFI
│
└── Official LocalSend Rust Core (Planned)
    ├── Protocol
    ├── Device Discovery
    └── File Transfer

The SwiftUI application layer is being developed independently first. Rust integration will be introduced as the native application becomes ready for end-to-end communication.

Getting Started

Requirements

* macOS
* Xcode
* Swift
* An iPhone or iOS Simulator

Clone the Repository

git clone https://github.com/TUPEH/localsend-swiftui.git
cd localsend-swiftui

Open the Xcode Project

open ios/LocalSend/LocalSend.xcodeproj

Select the LocalSend target, choose an available iOS Simulator or connected iPhone, and build the project.

Development signing may be required when installing the application on a physical device.

Roadmap

This project is being developed incrementally.

Phase 1 — Native Application Foundation

* [x]	Establish the SwiftUI rewrite direction.
* [x]	Create the native iOS application project.
* [x]	Implement the three-tab navigation structure.
* [x]	Create initial Send, Receive, and Settings interfaces.
* [x]	Introduce the Send feature’s Model / ViewModel / View structure.

Phase 2 — Native Send Experience

* [x]	Implement file importing.
* [x]	Support multiple file selection.
* [x]	Display selected file information.
* [x]	Implement file removal.
* [x]	Persist selected files locally.
* [x]	Implement Security-Scoped Bookmark storage and restoration.
* [x]	Improve duplicate detection and unavailable-file handling.
* [ ]	Complete the floating Send Files action.
* [ ]	Add image and text sending.
* [ ]	Add clipboard integration.
* [ ]	Add folder selection and sending.
* [ ]	Polish the native interface.

Phase 3 — Receive Experience

* [ ]	Complete the native receiving workflow.
* [ ]	Implement incoming transfer handling.
* [ ]	Add file-saving and permission management.

Phase 4 — Rust Core Integration

* [ ]	Review and prepare the official LocalSend Rust Core.
* [ ]	Design the native C ABI interface.
* [ ]	Implement the Swift-to-Rust FFI bridge.
* [ ]	Integrate device discovery.
* [ ]	Integrate the transfer protocol.

Phase 5 — Testing and Distribution

* [ ]	Complete end-to-end file transfers.
* [ ]	Test interoperability with other LocalSend platforms.
* [ ]	Improve reliability and error handling.
* [ ]	Configure reproducible iOS builds.
* [ ]	Produce distributable IPA artifacts.
* [ ]	Publish GitHub Releases.

Relationship to LocalSend

This project is built around the ideas and open-source ecosystem of the official LocalSend project.

The intention is to reuse its official Rust Core and preserve compatibility with the existing LocalSend protocol.

This repository is an independent native iOS rewrite. It is not an official LocalSend release.

Contributing

Contributions, suggestions, and technical discussions are welcome.

Since the project is still in an early development stage, its architecture and implementation details may change as development progresses.

Feel free to open an issue to discuss bugs, improvements, or ideas.

License and Disclaimer

LocalSend SwiftUI is an independent community project and is not affiliated with, endorsed by, or officially maintained by the LocalSend project.

LocalSend’s original code, protocol, trademarks, and related assets remain subject to their respective licenses and ownership.

Please refer to the upstream LocalSend repository for its licensing information. Licensing for original contributions in this repository should be documented separately as the project develops.

⸻

<p align="center">
  <strong>Built with SwiftUI. Powered by the LocalSend ecosystem.</strong>
</p>
<p align="center">
  Made for iPhone.
</p>