 <p align="center">
  <img src="assets/localsend-swiftui-logo.jpg" alt="LocalSend SwiftUI" width="180" />
</p>
<h1 align="center">LocalSend SwiftUI</h1>
<p align="center">A native iOS client rebuild for LocalSend.</p>
<p align="center"><strong>SwiftUI · Swift · Rust · FFI</strong></p>

[![Platform](https://img.shields.io/badge/platform-iOS-lightgrey?style=for-the-badge&logo=apple)](#requirements)

⸻

About

LocalSend SwiftUI is an independent, community-driven effort to rebuild the iOS client of LocalSend with Apple’s native technologies.

The project explores a different way to bring LocalSend to iPhone: replacing the Flutter-based iOS application layer with Swift and SwiftUI, while retaining the official LocalSend Rust Core for protocol and transfer functionality.

The goal is a clean, maintainable, and genuinely native iOS experience — without losing compatibility with the wider LocalSend ecosystem.

This repository is a work in progress. The native interface is being developed first; Rust Core integration and end-to-end file transfer are planned stages, not completed features.

Project Direction

* Native iOS experience — Build the interface with SwiftUI and use Apple frameworks where they make sense.
* Reuse the official core — Integrate the upstream Rust implementation instead of reimplementing established protocol logic.
* Clear separation of concerns — Keep presentation, application logic, and core functionality in distinct layers.
* Stay interoperable — Preserve compatibility with other LocalSend clients and the upstream protocol.
* Incremental migration — Develop and validate the native iOS app before removing Flutter-related parts that are no longer needed.

Technology

Layer	Technology
User interface	SwiftUI
Application logic	Swift
Core functionality	Official LocalSend Rust Core
Native bridge	C ABI / FFI
IDE and build environment	Xcode
Dependency management	Swift Package Manager / Cargo

Planned Architecture

LocalSend SwiftUI
│
├── SwiftUI
│   └── Native iOS interface
│
├── Swift application layer
│   ├── Send
│   ├── Receive
│   └── Settings
│
├── FFI bridge
│   └── C ABI interface
│
└── Official LocalSend Rust Core
    ├── Protocol
    ├── Device discovery
    └── File transfer

This is the intended architecture. The SwiftUI application foundation is under development, and the bridge to the Rust Core has not yet been completed.

Development Status

Early development — not ready for everyday use.

Area	Status
SwiftUI project foundation	In progress
Send interface	Initial implementation
Receive interface	In progress
Settings interface	In progress
Swift application layer	In progress
Rust Core integration	Planned
C ABI / FFI bridge	Planned
End-to-end file transfer	Not implemented
Cross-platform interoperability testing	Not started

Roadmap

* [x]	Establish the native SwiftUI rewrite direction.
* [x]	Set up the initial iOS project structure.
* [x]	Begin implementing the Send interface.
* [ ]	Complete the native Send, Receive, and Settings experiences.
* [ ]	Build the Swift application layer.
* [ ]	Design and implement the Rust FFI bridge.
* [ ]	Integrate the official LocalSend Rust Core.
* [ ]	Implement and test end-to-end file transfer.
* [ ]	Verify interoperability with other LocalSend platforms.
* [ ]	Remove obsolete Flutter-related components from the iOS development path.

Relationship to Upstream

This project is based on the official LocalSend project. It is an independent iOS-focused rewrite, not a replacement for or an official release of LocalSend.

The upstream project remains the source of the protocol and Rust Core. This repository focuses on building a native SwiftUI client around that foundation.

Contributing

The project is currently in an early, actively evolving stage. Feedback, ideas, and bug reports are welcome. Contribution guidelines may be added as the project structure stabilizes.

Disclaimer

LocalSend SwiftUI is an independent community project and is not affiliated with or endorsed by the official LocalSend maintainers.

LocalSend and its related trademarks, names, and original components belong to their respective owners.

⸻

<p align="center">
  <strong>Built with SwiftUI. Bridged to Rust. Made for iOS.</strong>
</p>