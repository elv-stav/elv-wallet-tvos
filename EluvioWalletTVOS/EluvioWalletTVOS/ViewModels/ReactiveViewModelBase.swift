//
//  ReactiveViewModelBase.swift
//  EluvioWalletTVOS
//
//  Base class for ViewModels that observe reactive stores.
//  ViewModels should NOT make network calls directly - they observe stores.
//  Stores handle network operations and cache updates, triggering ViewModel updates.
//

import Combine
import Foundation

// MARK: - Reactive ViewModel Base

/// Base class for all ViewModels implementing the reactive pattern
/// ViewModels observe stores, not network calls directly
class ReactiveViewModelBase: ObservableObject {
  /// Cancellables for Combine subscriptions
  var cancellables = Set<AnyCancellable>()

  /// Reference to the store container
//  var stores: StoreContainer {
//    return StoreContainer.shared
//  }

  /// Loading state - set by subclasses
  @Published var isLoading: Bool = false

  /// Error state - set by subclasses
  @Published var error: Error?

  init() {
    // Subclasses should call setupSubscriptions() in their init
  }

  /// Override in subclasses to set up store subscriptions
  func setupSubscriptions() {
    // Subclasses implement this to subscribe to relevant stores
  }

  /// Call when view appears to start/refresh subscriptions
  func onAppear() {
    // Default implementation - subclasses can override
  }

  /// Call when view disappears to clean up if needed
  func onDisappear() {
    // Default implementation - can cancel non-essential subscriptions
  }

  deinit {
    cancellables.removeAll()
  }
}

// MARK: - Media Properties ViewModel

/// ViewModel for observing media properties.
/// Set `fabric` and `isCustomApp` before calling `refresh()` or `setupSubscriptions()`.
class MediaPropertiesReactiveViewModel: ReactiveViewModelBase {
  /// Observable list of media properties
  @Published var properties: [MediaProperty] = []

  /// Currently selected property
  @Published var selectedProperty: MediaProperty?

  /// Property view models (transformed from MediaProperty)
  @Published var propertyViewModels: [MediaPropertyViewModel] = []

  /// Fabric reference needed for creating MediaPropertyViewModels
  var fabric: Fabric? {
    didSet {
      if fabric != nil, !hasSubscribed {
        setupSubscriptions()
      }
    }
  }

  /// Whether the app is in custom (white-label) mode
  var isCustomApp: Bool = false

  private var hasSubscribed = false

  init(fabric: Fabric? = nil, isCustomApp: Bool = false) {
    self.fabric = fabric
    self.isCustomApp = isCustomApp
    super.init()
    if fabric != nil {
      setupSubscriptions()
    }
  }

  override func setupSubscriptions() {
//    guard fabric != nil else { return }
//    hasSubscribed = true
//    cancellables.removeAll()
//
//    // Observe media properties from store
//    stores.mediaPropertyStore
//      .observeProperties(forceRefresh: false)
//      .receive(on: DispatchQueue.main)
//      .sink { [weak self] properties in
//        self?.properties = properties
//        self?.transformToViewModels(properties)
//      }
//      .store(in: &cancellables)
//
//    // Observe loading state
//    stores.mediaPropertyStore.$loadingStates
//      .map { $0["fetchProperties"] ?? false }
//      .receive(on: DispatchQueue.main)
//      .assign(to: &$isLoading)
  }

  private func transformToViewModels(_ properties: [MediaProperty]) {
    guard let fabric = fabric else { return }

    Task { @MainActor in
      var viewModels: [MediaPropertyViewModel] = []
      for property in properties {
        let vm = await MediaPropertyViewModel.create(mediaProperty: property, fabric: fabric)
        // Filter out properties with empty images (unless custom app)
        if vm.image.isEmpty && !isCustomApp {
          debugPrint("MediaPropertiesReactiveViewModel: Skipping property with empty image")
          continue
        }
        viewModels.append(vm)
      }
      self.propertyViewModels = viewModels
    }
  }

  /// Refresh properties from network
  func refresh() {
//    guard fabric != nil else { return }
//    if !hasSubscribed {
//      setupSubscriptions()
//      return  // setupSubscriptions already observes, don't add another subscription
//    }
//    // Just trigger a fetch - the existing subscription will receive the update
//    Task {
//      try? await stores.mediaPropertyStore.fetchPropertiesIfNeeded(forceRefresh: true)
//    }
  }
}

// MARK: - NFTs ViewModel

/// ViewModel for observing user's NFTs
class NFTsReactiveViewModel: ReactiveViewModelBase {
  /// Observable list of user NFTs
  @Published var nfts: [NFTModel] = []

  /// Grouped NFTs by collection
  @Published var nftsByCollection: [String: [NFTModel]] = [:]

  override func setupSubscriptions() {
    // Observe user NFTs from store
//    stores.contentStore
//      .observeUserNfts(forceRefresh: false)
//      .receive(on: DispatchQueue.main)
//      .sink { [weak self] nfts in
//        self?.nfts = nfts
//        self?.groupByCollection(nfts)
//      }
//      .store(in: &cancellables)
//
//    // Observe loading state
//    stores.contentStore.$loadingStates
//      .map { $0["fetchUserNfts"] ?? false }
//      .receive(on: DispatchQueue.main)
//      .assign(to: &$isLoading)
  }

  private func groupByCollection(_ nfts: [NFTModel]) {
    var grouped: [String: [NFTModel]] = [:]
    for nft in nfts {
      let collection = nft.contract_name ?? "Unknown"
      if grouped[collection] == nil {
        grouped[collection] = []
      }
      grouped[collection]?.append(nft)
    }
    nftsByCollection = grouped
  }

  /// Refresh NFTs from network
  func refresh() {
//    stores.contentStore
//      .observeUserNfts(forceRefresh: true)
//      .receive(on: DispatchQueue.main)
//      .sink { [weak self] nfts in
//        self?.nfts = nfts
//        self?.groupByCollection(nfts)
//      }
//      .store(in: &cancellables)
  }
}

// MARK: - Auth ViewModel

/// ViewModel for observing authentication state
class AuthReactiveViewModel: ReactiveViewModelBase {
  /// Current auth state
  @Published var authState = false

  /// User profile
  @Published var userProfile: ProfileModel?

  /// Convenience property
  var isAuthenticated: Bool {
    authState
  }

  override func setupSubscriptions() {
    // Observe auth state
//    stores.authStore
//      .observeAuthState()
//      .receive(on: DispatchQueue.main)
//      .assign(to: &$authState)
//
//    // Observe user profile
//    stores.authStore
//      .observeUserProfile()
//      .receive(on: DispatchQueue.main)
//      .assign(to: &$userProfile)
  }

  /// Start logout
  func logout() {
//    stores.authStore.logout()
  }
}

// MARK: - Property Detail ViewModel

/// ViewModel for a specific property's detail page
class PropertyDetailReactiveViewModel: ReactiveViewModelBase {
  /// The property ID being observed
  let propertyId: String

  /// The observed property
  @Published var property: MediaProperty?

  /// Property sections
  @Published var sections: [MediaPropertySection] = []

  /// Main page
  @Published var mainPage: MediaPropertyPage?

  init(propertyId: String) {
    self.propertyId = propertyId
    super.init()
    setupSubscriptions()
  }

  override func setupSubscriptions() {
    // Observe the specific property
//    stores.mediaPropertyStore
//      .observeProperty(propertyId: propertyId, forceRefresh: false)
//      .receive(on: DispatchQueue.main)
//      .sink { [weak self] property in
//        self?.property = property
//        self?.mainPage = property?.main_page
//
//        // If we have section IDs, observe them
//        if let sectionIds = property?.main_page?.sections, !sectionIds.isEmpty {
//          self?.observeSections(sectionIds: sectionIds)
//        }
//      }
//      .store(in: &cancellables)
  }

  private func observeSections(sectionIds: [String]) {
//    stores.mediaPropertyStore
//      .observeSections(propertyId: propertyId, sectionIds: sectionIds, forceRefresh: false)
//      .receive(on: DispatchQueue.main)
//      .sink { [weak self] sections in
//        self?.sections = sections
//      }
//      .store(in: &cancellables)
  }

  /// Refresh property data
  func refresh() {
    // Clear cancellables and re-subscribe with forceRefresh
    cancellables.removeAll()

//    stores.mediaPropertyStore
//      .observeProperty(propertyId: propertyId, forceRefresh: true)
//      .receive(on: DispatchQueue.main)
//      .sink { [weak self] property in
//        self?.property = property
//        self?.mainPage = property?.main_page
//      }
//      .store(in: &cancellables)
  }
}
