# LocalSend SwiftUI app scaffold

This directory is the beginning of the native iPhone SwiftUI application. It is intentionally separate from `app/ios/Runner`, which belongs to the existing Flutter application.

## Current scope

- `App/LocalSendApp.swift`: SwiftUI app entry point.
- `App/RootTabView.swift`: three-tab root navigation (Send, Receive, Settings).
- `Features/*/*View.swift`: temporary page placeholders.

## Platform notes

- The `Tab` selection API used by `RootTabView` requires iOS 18 or later.
- The system-provided Liquid Glass tab bar appearance is provided by iOS 26 and later. No custom tab bar background is applied.
- Each tab owns its own `NavigationStack`.

## Not yet integrated

These source files are not yet part of an Xcode project/target. The next setup step is to create the native iOS app project and add this source directory to its app target. No existing Flutter files or Rust bridge files are changed by this scaffold.
