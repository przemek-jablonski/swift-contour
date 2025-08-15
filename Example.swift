// Package.swift
// This file demonstrates how to use typed-swift-package-manager in a Package.swift file

import PackageDescription

enum ProjectPackage: ProjectPackageProtocol {
  // external dependencies
  case firebase
  case lottie
  case asyncAlgorithms

  // core modules
  case common
  case network
  case designSystem
  case analytics
  case persistence

  // feature modules
  case login
  case dashboard
  case store
  case storeItemDetails

  var structure: PackageProperties<Self> {
    switch self {

    // external dependencies
    case .firebase:
      .remote(
        source: .package(url: "https://github.com/firebase/firebase-ios-sdk", exact: "12.1.0"),
        product: .product(name: "Firebase", package: "firebase-ios-sdk")
      )
    case .lottie:
      .remote(
        source: .package(url: "https://github.com/airbnb/lottie-ios", exact: "4.3.0"),
        product: .product(name: "Lottie", package: "lottie-ios")
      )
    case .asyncAlgorithms:
      .remote(
        source: .package(url: "https://github.com/apple/swift-async-algorithms.git", exact: "1.0.0"),
        product: .product(name: "AsyncAlgorithms", package: "swift-async-algorithms")
      )

    // core modules
    case .common:
      .core(
        name: "Common",
        contents: [
          .implementation(dependencies: [.asyncAlgorithms]),
          .tests(dependencies: [])
        ]
      )
    case .network:
      .core(
        name: "Network",
        contents: [
          .interface(dependencies: [.common]),
          .implementation(dependencies: []),
          .tests(dependencies: [])
        ]
      )
    case .designSystem:
      .core(
        name: "DesignSystem",
        contents: [
          .implementation(dependencies: [.common]),
          .tests(dependencies: [])
        ]
      )
    case .analytics:
      .core(
        name: "Analytics",
        contents: [
          .interface(dependencies: []),
          .implementation(dependencies: [.firebase]),
          .tests(dependencies: [])
        ]
      )
    case .persistence:
      .core(
        name: "Persistence",
        contents: [
          .implementation(dependencies: [.common]),
          .tests(dependencies: [])
        ]
      )

    // feature modules
    case .login:
      .feature(
        name: "Login",
        contents: [
          .implementation(dependencies: [.common, .network, .designSystem]),
          .tests(dependencies: [])
        ]
      )
    case .dashboard:
      .feature(
        name: "Dashboard",
        contents: [
          .implementation(dependencies: [.common, .network, .analytics]),
          .tests(dependencies: [])
        ]
      )
    case .store:
      .feature(
        name: "Store",
        contents: [
          .implementation(dependencies: [.network, .analytics]),
          .tests(dependencies: [])
        ]
      )
    case .storeItemDetails:
      .feature(
        name: "StoreItemDetails",
        contents: [
          .implementation(dependencies: [.store]),
          .tests(dependencies: [])
        ]
      )
    }
  }
}

//
//  TYPED SWIFT PACKAGE MANAGER
//
//  MIT License
//
//  Copyright (c) 2024 przemek-jablonski
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy of this software
//  and associated documentation files (the "Software"), to deal in the Software without restriction,
//  including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense,
//  and/or sell copies of the Software, and to permit persons
//  to whom the Software is furnished to do so, subject to the following conditions:
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
//  INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS
//  OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
//  WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
//
// ░░░░░▀█▀░▀▄▀▒█▀▄▒██▀░█▀▄░░░▄▀▀░█ ░▒█░█▒█▀░▀█▀░░▒█▀▄▒▄▀▄░▄▀▀ █▄▀▒▄▀▄ ▄▀▒▒██▀░░░█▄▒▄█▒▄▀▄░█▄ █▒▄▀▄ ▄▀▒▒██▀▒█▀▄░░░░░░░
// ░░░░░▒█▒░▒█▒░█▀▒░█▄▄▒█▄▀▒░▒▄██░▀▄▀▄▀░█░█▀ ▒█▒▒░░█▀▒░█▀█░▀▄▄░█▒█░█▀█░▀▄█░█▄▄▒░░█▒▀▒█░█▀█░█▒▀█░█▀█░▀▄█░█▄▄░█▀▄░░░░░░░

// swiftlint:disable closure_body_length
// swiftlint:disable switch_case_alignment
// swiftlint:disable file_length

// MARK: - Package initializer

let package = ProjectPackage.asSwiftPackage(
  platforms: ProjectPackage.platforms
)

// MARK: - Project Logical Structure

/// Lists properties / metadata of given dependency / module of the Project.
/// Every element of your project, whether it's remote package used as dependency (`Remote`)
/// or standalone Package used as a local module (`Local`), is described using this logical structure.
enum PackageProperties<ProjectPackage: ProjectPackageProtocol> {
  case remote(Remote)
  case local(Local)

  enum Tag {
    case excludeFromUmbrellaProduct
  }

  /// Object representing the remote dependency of the project.
  struct Remote {
    let source: PackageDescription.Package.Dependency
    let product: PackageDescription.Target.Dependency
    let tags: [PackageProperties.Tag]
  }

  /// Object representing the local module of the project.
  struct Local {
    /// Defines whether the `Local` Package is a `core` Package (with baseline functionalities of the app,
    /// such as Analytics, Networking, Logging, Database etc.) or `feature` Package
    /// (eg. screens like `Login`, `Settings`, `Dashboard`),
    /// presumably using `core` Packages to compose functionality.
    enum PackageType: String {
      case core, feature
    }

    /// Defines what the content of given `Local` Package is.
    /// By default the `content`s of given `Local` Package are `[interface, implementation, tests]`.
    /// If the Package is unable to be tested then `[interface, implementation]`
    /// or if Package has no `interface` then `[implementation, tests]`.
    ///
    /// - Note: The interdependencies matrix between contents
    /// (eg. `implementation` obviously depending on `interface` or `implementation`
    /// included as the dependency of the the `tests`) are defined by the logic elsewhere in the package.
    /// - Parameters:
    /// - dependencies: Dependencies of given `Content` class, excluding interdependencies matrix
    ///   between the `Content`s itself (eg. no need to declare `interface` as dependency to `implementation`).
    enum Content {
      case interface(dependencies: [ProjectPackage])
      case implementation(dependencies: [ProjectPackage])
      case tests(dependencies: [ProjectPackage])
    }

    let type: PackageType
    let name: String
    let contents: [Content]
    let tags: [PackageProperties.Tag]
  }
}

protocol ProjectPackageProtocol: CaseIterable {
  static var defaultLocalization: LanguageTag? { get }
  static var platforms: [SupportedPlatform] { get }
  static var pkgConfig: String? { get }
  static var providers: [SystemPackageProvider]? { get }
  static var swiftSettings: [SwiftSetting] { get }
  static var linkerSettings: [LinkerSetting]? { get }
  var structure: PackageProperties<Self> { get }
}

// Default implementations
extension ProjectPackageProtocol {
  static var defaultLocalization: LanguageTag? { nil }
  static var pkgConfig: String? { nil }
  static var providers: [SystemPackageProvider]? { nil }
  static var linkerSettings: [LinkerSetting]? { nil }
}

// MARK: - Core Logic

extension PackageProperties {
  /// Defines a remote dependency of the project (i.e. the one the SPM will integrate by download from given Github repository).
  /// - Parameters:
  ///   - source: URL and version of the dependency. Eg. `.package(url: "https://github.com/apple/swift-async-algorithms.git", exact: "1.0.0")`
  ///   - product: Name of package product (actual package inside repository) to use. Eg. `.product(name: "AsyncAlgorithms", package: "swift-async-algorithms")`
  /// - Returns: Configured Properties for this Package.
  static func remote(
    source: PackageDescription.Package.Dependency,
    product: PackageDescription.Target.Dependency,
    tags: [PackageProperties.Tag] = []
  ) -> Self {
    .remote(Remote(source: source, product: product, tags: tags))
  }

  /// Defines a "Core" (lower level) local Module of the project. Used for defining products that other Packages will depend upon.
  /// Eg. Network Service / Analytics Service.
  /// - Parameters:
  ///   - name: Name of the Core package, eg. `"Network", `"Analytics"` etc.
  ///   - contents: List of contents inside the Module.
  /// - Returns: Configured Properties for this Package.
  static func core(
    name: String,
    contents: [PackageProperties.Local.Content],
    tags: [PackageProperties.Tag] = []
  ) -> Self {
    .local(Local(type: .core, name: name, contents: contents, tags: tags))
  }

  /// Defines a "Feature" (higher level) local Module of the project. Used for defining products that use other Packages to define business features..
  /// Eg. TransactionsScreen, UserSettingsModal etc..
  /// - Parameters:
  ///   - name: Name of the Core package, eg. `"TransactionsScreen", `"UserSettingsModal"` etc.
  ///   - contents: List of contents inside the Module.
  /// - Returns: Configured Properties for this Package.
  static func feature(
    name: String,
    contents: [PackageProperties.Local.Content],
    tags: [PackageProperties.Tag] = []
  ) -> Self {
    .local(Local(type: .feature, name: name, contents: contents, tags: tags))
  }
}

extension Array<PackageProperties<ProjectPackage>.Local> where ProjectPackage: ProjectPackageProtocol {
  /// Construct a list of SPM `Product`s (possible build artifacts).
  /// - Parameter localPackages: Description of local packages, containing your app code.
  /// - Returns: List of `Product`s, consumable by the SPM.
  var products: [PackageDescription.Product] {
    self.excludingTests.flatMap { localPackage in
      localPackage.contents.map {
        .library(
          name: localPackage.name + $0.pathName,
          targets: [localPackage.name + $0.pathName]
        )
      }
    }
    .sorted(by: { $0.name.lexicographicallyPrecedes($1.name) })
  }

  /// Construct a single SPM `Product` that encapsulates all of the non-testing `Target`s of your apps configuration.
  /// - Parameter localPackages: Description of local packages, containing your app code.
  /// - Returns: Single umbrella `Product`, consumable by the SPM.
  var umbrellaProduct: PackageDescription.Product {
    .library(
      name: "Modules",
      targets: self
        .excludingTests
        .excludeTagged
        .productNames
    )
  }

  /// Constructs a list of SPM `Target`s from given `localPackages`, depending on the contents of each.
  /// Targets will be selectable to run / build / test (depending on the type) from the XCode select dropdown.
  /// - Parameter localPackages: Description of local packages, containing your app code.
  /// - Returns: List of `Target`s, consumable by the SPM.
  var targets: [PackageDescription.Target] {
    self.flatMap { localPackage -> [PackageDescription.Target] in
      localPackage.contents.map { content -> PackageDescription.Target in
        var deps: [PackageDescription.Target.Dependency] = []

        switch content {
        case .interface(let dependencies):
          deps.append(contentsOf: dependencies.compactMap(\.structure.remote?.product))
          deps.append(
            contentsOf: dependencies.compactMap(\.structure.local).compactMap {
              if $0.contents.contains(where: \.isInterface) {
                return .byName(name: $0.name + "Interface")
              }
              if $0.contents.contains(where: \.isImplementation) {
                return .byName(name: $0.name + "Implementation")
              }
              return nil
            }
          )
          return .target(
            name: localPackage.name + content.pathName,
            dependencies: deps,
            path: localPackage.type.pathName + "/" + localPackage.name + "/" + content.pathName,
            swiftSettings: ProjectPackage.swiftSettings,
            linkerSettings: ProjectPackage.linkerSettings
          )
        case .implementation(let dependencies):
          deps.append(contentsOf: dependencies.compactMap(\.structure.remote?.product))
          deps.append(
            contentsOf: dependencies.compactMap(\.structure.local).compactMap {
              if $0.contents.contains(where: \.isInterface) {
                return .byName(name: $0.name + "Interface")
              }
              if $0.contents.contains(where: \.isImplementation) {
                return .byName(name: $0.name + "Implementation")
              }
              return nil
            }
          )

          if localPackage.contents.contains(where: \.isInterface) {
            deps.append(.byName(name: localPackage.name + "Interface"))
          }
          return .target(
            name: localPackage.name + content.pathName,
            dependencies: deps,
            path: localPackage.type.pathName + "/" + localPackage.name + "/" + content.pathName,
            swiftSettings: ProjectPackage.swiftSettings,
            linkerSettings: ProjectPackage.linkerSettings
          )
        case .tests(let dependencies):
          deps.append(contentsOf: dependencies.compactMap(\.structure.remote?.product))

          if localPackage.contents.contains(where: \.isImplementation)
              && localPackage.contents.contains(where: \.isInterface) {
            deps.append(.byName(name: localPackage.name + "Implementation"))
          } else {
            if localPackage.contents.contains(where: \.isInterface) {
              deps.append(.byName(name: localPackage.name + "Interface"))
            }

            if localPackage.contents.contains(where: \.isImplementation) {
              deps.append(.byName(name: localPackage.name + "Implementation"))
            }
          }

          // FIXME: !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
          deps.append(.byName(name: "TestingExtrasImplementation"))

          return .testTarget(
            name: localPackage.name + content.pathName,
            dependencies: deps,
            path: localPackage.type.pathName + "/" + localPackage.name + "/" + content.pathName,
            swiftSettings: ProjectPackage.swiftSettings,
            linkerSettings: ProjectPackage.linkerSettings
          )
        }
      }
      .sorted(by: { $0.name.lexicographicallyPrecedes($1.name) })
    }
  }

  var productNames: [String] {
    self.flatMap { package in package.contents.map { package.name + $0.pathName } }
  }

  var excludingTests: Self {
    self.map { local in
      var contents = local.contents
      contents.removeAll { $0.isTests }
      return .init(
        type: local.type,
        name: local.name,
        contents: contents,
        tags: local.tags
      )
    }
  }

  var excludeTagged: Self {
    //    self.filter { $0.contents.contains(where: \.isInterface) && $0.name != "TestingExtras" }
    self.filter {
      !$0.tags.contains(where: \.isExcludeFromUmbrellaProduct)
    }
  }
}

extension ProjectPackageProtocol {
  /// Constructs a `Package` object consumable by the Swift Package Manager.
  /// - Parameter projectPackage: Object describing the project structure
  /// - Returns: `Package` object to inside SPM `Package.swift`
  static func asSwiftPackage(
    name: String = "Modules",
    defaultLocalization: LanguageTag? = nil,
    platforms: [SupportedPlatform],
    pkgConfig: String? = nil,
    providers: [SystemPackageProvider]? = nil
  ) -> PackageDescription.Package {
    PackageDescription.Package(
      name: name,
      defaultLocalization: defaultLocalization,
      platforms: platforms,
      pkgConfig: pkgConfig,
      providers: providers,
      products: ProjectPackage.allLocal.products + [ProjectPackage.allLocal.umbrellaProduct],
      dependencies: ProjectPackage.allRemote.dependencies,
      targets: ProjectPackage.allLocal.targets
    )
  }
}

// MARK: - Convenience DSL extensions

extension Array where Element: ProjectPackageProtocol {
  var localPackages: [PackageProperties<Element>.Local] { self.compactMap(\.structure.local) }
}

extension Array<PackageProperties<ProjectPackage>.Remote> where ProjectPackage: ProjectPackageProtocol {
  var dependencies: [PackageDescription.Package.Dependency] {
    self.map(\.source)
  }
}

extension ProjectPackageProtocol {
  static var allLocal: [PackageProperties<Self>.Local] {
    Self.allCases.compactMap(\.structure.local)
  }

  static var allRemote: [PackageProperties<Self>.Remote] {
    Self.allCases.compactMap(\.structure.remote)
  }
}

extension PackageProperties.Local.Content {
  var pathName: String { "\(self)".components(separatedBy: "(")[0].capitalized }
}

extension PackageProperties.Local.PackageType {
  var pathName: String { rawValue.capitalized }
}

extension PackageProperties.Local.Content {
  var dependencies: [ProjectPackage] {
    switch self {
    case .interface(let dependencies), .implementation(let dependencies), .tests(let dependencies):
      return dependencies
    }
  }
}

extension PackageProperties {
  var remote: Remote? { switch self { case .remote(let remote): return remote; default: return nil }}
  var local: Local? { switch self { case .local(let local): return local; default: return nil }}
}

extension PackageProperties.Local.Content {
  var isInterface: Bool { self.interface != nil }
  var isImplementation: Bool { self.implementation != nil }
  var isTests: Bool { self.tests != nil }

  var interface: [ProjectPackage]? { switch self { case .interface(let dependencies): return dependencies; default: return nil }}
  var implementation: [ProjectPackage]? { switch self { case .implementation(let dependencies): return dependencies; default: return nil }}
  var tests: [ProjectPackage]? { switch self { case .tests(let dependencies): return dependencies; default: return nil }}
}

extension PackageProperties.Tag {
  var isExcludeFromUmbrellaProduct: Bool { switch self { case .excludeFromUmbrellaProduct: true }}
}