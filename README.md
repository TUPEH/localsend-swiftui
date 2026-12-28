<p align="center">
  <img
    src="assets/localsend-swiftui-logo.jpg"
    alt="LocalSend SwiftUI"
    width="180"
  />
</p>

<h1 align="center">LocalSend SwiftUI</h1>

<p align="center">
  A native iOS reimplementation of LocalSend.
</p>
# LocalSend

[![CI status][ci-badge]][ci-workflow]
[![Packaging status][packaging-badge]][packaging-link]

[ci-badge]: https://github.com/localsend/localsend/actions/workflows/ci.yml/badge.svg
[ci-workflow]: https://github.com/localsend/localsend/actions/workflows/ci.yml
[packaging-badge]: https://repology.org/badge/tiny-repos/localsend.svg
[packaging-link]: https://repology.org/project/localsend/versions

LocalSend SwiftUI

A native iOS reimplementation of LocalSend, built with SwiftUI and powered by the official Rust Core.

LocalSend SwiftUI is a personal open-source project focused on rebuilding the iOS experience of LocalSend using modern Apple technologies.

The goal is simple: bring a truly native SwiftUI experience to LocalSend on iOS, while preserving its existing cross-platform compatibility and core functionality.

This project is not intended to reinvent LocalSend. Instead, it aims to rethink how its iOS client is built.

⸻

Vision

The original LocalSend iOS application is built with Flutter. This project explores an alternative approach: replacing the Flutter-based iOS interface and application layer with native Swift and SwiftUI, while retaining the official Rust Core for underlying functionality.

The long-term direction is to build a clean, modular architecture that takes advantage of Apple’s native frameworks without sacrificing compatibility with the existing LocalSend ecosystem.

Core Principles

* Native First — Build the iOS experience with SwiftUI and native Apple frameworks.
* Reuse, Don’t Reinvent — Retain the official Rust Core instead of duplicating existing core functionality.
* Cross-Platform Compatibility — Maintain interoperability with other LocalSend clients.
* Modular Architecture — Keep the UI, application logic, and core functionality clearly separated.
* Upstream Alignment — Continue following the official LocalSend project and its protocol development.

⸻

Technology Stack

Component	Technology
User Interface	SwiftUI
Application Layer	Swift
Core Engine	Rust (Official LocalSend Core)
Native Bridge	C-ABI / FFI
Development Environment	Xcode
Dependency Management	Swift Package Manager / Cargo

⸻

Architecture

The project follows a layered architecture designed to separate presentation, application logic, and core functionality.

LocalSend SwiftUI
│
├── SwiftUI
│   └── Native iOS Interface
│
├── Swift Application Layer
│   ├── Send
│   ├── Receive
│   └── Settings
│
├── FFI Bridge
│   └── C-ABI Interface
│
└── Official Rust Core
    ├── Protocol
    ├── Device Discovery
    └── File Transfer

The Swift application layer communicates with the Rust Core through a dedicated FFI interface. This keeps the native interface independent of the underlying core implementation.

The architecture above represents the intended direction; integration is still under development.

⸻

Development Status

Early Development · Work in Progress

This project is actively being developed. Features and architecture may change as development progresses.

Area	Status
Repository Structure	In Progress
SwiftUI Application Foundation	In Progress
Send Interface	Initial Implementation
Receive Interface	Initial Implementation
Settings Interface	Initial Implementation
Swift Application Layer	In Progress
Rust Core Integration	Planned
C-ABI / FFI Bridge	Planned
File Transfer	Not Yet Implemented
Cross-Platform Testing	Not Yet Implemented

Important: This project is not yet ready for everyday use.

⸻

Project Goals

The development roadmap is organized around several milestones:

* [x]	Establish the SwiftUI rewrite direction.
* [x]	Create the initial SwiftUI application structure.
* [ ]	Complete the native Send, Receive, and Settings interfaces.
* [ ]	Implement the Swift application layer.
* [ ]	Establish the Rust FFI bridge.
* [ ]	Integrate the official LocalSend Rust Core.
* [ ]	Implement and validate file transfer.
* [ ]	Verify interoperability with other LocalSend platforms.
* [ ]	Gradually remove unnecessary Flutter-related components from the iOS project.

⸻

Relationship with LocalSend

LocalSend SwiftUI is a personal fork of the official LocalSend project.

It follows the upstream project’s development direction and aims to maintain compatibility with its ecosystem.

The original project remains the foundation for the protocol and core functionality. This repository focuses specifically on the native iOS implementation.

⸻

Contributing

This project is currently under active personal development.

Issues, suggestions, and discussions are welcome. Contributions may become available as the project matures.

⸻

Disclaimer

This is an independent community project and is not an official LocalSend release.

LocalSend is an open-source project maintained by its original developers. All respective trademarks and original components belong to their respective owners.

⸻

Built with SwiftUI. Powered by Rust. Inspired by LocalSend.
