
# typed-swift-package-manager

  
A type-safe, structured DSL for defining Swift Package Manager projects.
  
## Overview

`typed-swift-package-manager` is a **compile-time safe** way to define complex Swift Package Manager (SPM) setups.

It replaces the usual "String"-based structure of `Package.swift`  with a **strongly typed, declarative DSL**.
  

-  **Typed safety** — eliminates “stringly-typed” product and target names. 
-  **Separation of concerns** — `core` and `feature` modules with explicit dependencies.
-  **Package-as-interface**  — `interface` and `implementation` variants for hot-swapping and conditional loading.
-  **Scalable structure** — works for both small and large multi-module projects.

With typed-swift-package-manager, your package definition is **as structured as your codebase**.

## Getting started
1. Install the `typed-swift-package-manager`

2. At the top of `Package.swift`, create new `ProjectPackage` enum defining your project structure

```swift
enum ProjectPackage: ProjectPackageProtocol {
  ...
}
```

3. In the `ProjectPackage` describe your projects external dependencies, core and feature modules

```swift
// External 3rd-party Dependencies
case firebase
case lottie
case asyncAlgorithms

// Core Modules
//  - Used as low-level building blocks for features
//  - Can depend on one another
//  - Can depend on 3rd-party dependencies
//  - Cannot depend on Feature Modules
case common
case network
case designSystem
case analytics
case persistence

// Feature modules
//  - Used as a high-level storage for all feature-related code
//  - Can depend on one another
//  - Can depend on Core modules
//  - Can depend on 3rd-party dependencies
using core modules and optionally external dependencies
case login
case dashboard
case store
case storeItemDetails
```

4. Fill the `structure` property with details of your modules

```swift
var structure: PackageProperties<Self> {
  switch self {
    // Provide sources to 3rd party dependencies
    case firebase: 
      .remote(url: "https://github.com/firebase/firebase-ios-sdk", exact: "12.1.0"),

    // Common - small utils and common models package used throughout the project
    // - Example of Core module with no interface, only implementation and tests
    case .common:
      .core(
        name: "Common",
        contents: [
          .implementation(dependencies: [.asyncAlgorithms]),
          .tests(dependencies: [])
        ]
      )

    // Network - networking models and lightweight request execution layer
    // - Example of Core module with all components: interface, implementation and tests
    case network
      .core(
          name: "Network",
          contents: [
            .interface(dependencies: [.common]), // dependency on another core module
            .implementation(dependencies: [.concurrencyExtras]),  // implementation-only external dependency
            .tests(dependencies: [])
        ]
      )
    
    // Analytics - lightweight facade on top of very heavy analytics libraries
    // - Example of module that wraps expensive `implementation` dependencies  
    // - The `interface` is lightweight and dependency-less
    // - so even though full implementation adds 10 mins to build, interface builds in 5 seconds
    case analytics
      .core(
        name: "analytics",
        contents: [
          .interface(dependencies: []),
          .implementation(dependencies: [.firebase, .adobeAnalytics]), 
          .tests(dependencies: [])
        ]
      )
    
    // Login - feature for login housing it's UI, logic and tests
    case login
      .feature(
          name: "Login",
          contents: [
            .implementation(dependencies: [.common, .network, .design]),
            .tests(dependencies: [.testingExtras])
          ]
      )
    
    // Store – feature containing catalog browsing, search, and cart UI
    case store:
      .feature(
        name: "Store",
        contents: [
          .implementation(dependencies: [.network, .analytics]),
          .tests(dependencies: [])
        ]
      )

    // Store Item Details – feature that displays details of any store item
    // - Depends on `.store` so it can reuse models, routing, and shared UI elements
    case storeItemDetails:
      .feature(
        name: "StoreItemDetails",
        contents: [
          .implementation(dependencies: [.store]),
          .tests(dependencies: [])
        ]
      )
  }
}
```

##  Example structure

```text
MyApp/
├─ Package.swift
├─ Sources/
│  ├─ Common/                      # Core (implementation only)
│  │  └─ ...
│  ├─ Network/                     # Core (interface + implementation)
│  │  ├─ Interface/
│  │  └─ Implementation/
│  ├─ DesignSystem/                # Core (implementation only)
│  │  └─ ...
│  ├─ Analytics/
│  │  ├─ Interface/                # Lightweight, no heavy deps
│  │  └─ Implementation/           # Wraps Firebase/Adobe, etc.
│  ├─ Login/                       # Feature
│  │  └─ Implementation/
│  ├─ Store/                       # Feature
│  │  └─ Implementation/
│  └─ StoreItemDetails/            # Feature depending on Store
│     └─ Implementation/
└─ Tests/
   ├─ CommonTests/
   ├─ NetworkTests/
   ├─ LoginTests/
   ├─ StoreTests/
   └─ StoreItemDetailsTests/
```

## Installation
  
Because `typed-swift-package-manager` needs to "run" before SPM is able to load any dependencies from remote, the only reasonable way to install this is to paste contents of the `typed-swift-package-manager.swift` into your project's root `Package.swift` file. 
That way you'll be able to enjoy structures introduced in TSPM in your `Package.swift` file.