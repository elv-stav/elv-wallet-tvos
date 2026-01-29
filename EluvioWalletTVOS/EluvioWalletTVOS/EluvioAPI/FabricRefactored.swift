// //
// //  FabricRefactored.swift
// //  EluvioWalletTVOS
// //
// //  Refactored Fabric class that delegates to specialized services.
// //  This maintains backward compatibility while using clean architecture internally.
// //

// import Alamofire
// import Auth0
// import Base58Swift
// import CryptoKit
// import Foundation
// import JsonRPC
// import SwiftEventBus
// import SwiftyJSON
// import UUIDShortener

// /// Global configuration loaded from configuration.json
// var APP_CONFIG: AppConfiguration = loadJsonFileFatal("configuration.json")

// /// Check if running in demo mode
// func IsDemoMode() -> Bool {
//   return APP_CONFIG.app.network == .demo
// }

// /// Mint information for NFT minting operations
// struct MintInfo {
//   var tenantId: String = ""
//   var marketplaceId: String = ""
//   var sku: String = ""
//   var entitlement: String = ""
// }

// /// Fabric API errors
// enum FabricError: Error {
//   case invalidURL(String)
//   case configError(String)
//   case unexpectedResponse(String)
//   case noLogin(String)
//   case badInput(String)
//   case apiError(code: Int, response: JSON, error: Error)
// }

// /// Runtime error with description
// struct RuntimeError: LocalizedError {
//   let description: String

//   init(_ description: String) {
//     self.description = description
//   }

//   var errorDescription: String? {
//     description
//   }
// }

// /// Main Fabric class - now delegates to specialized services
// /// This class maintains the same public interface for backward compatibility
// class Fabric: ObservableObject {
//   // MARK: - Services (Clean Architecture)

//   private lazy var services: ServiceContainer = .init()

//   // MARK: - Legacy Properties (for backward compatibility)

//   static var CommonFabricParams =
//     "link_depth=10&resolve=true&resolve_include_source=true&resolve_ignore_errors=true"

//   var configUrl: String {
//     get { services.networkService.configUrl }
//     set { services.networkService.configUrl = newValue }
//   }

//   var network: String {
//     get { services.networkService.network }
//     set { services.networkService.network = newValue }
//   }

//   var createDemoProperties: Bool = true
//   var previousRefreshHash = SHA256.hash(data: Data())

//   @Published var configuration: FabricConfiguration? {
//     get { services.networkService.configuration }
//     set { services.networkService.configuration = newValue }
//   }

//   var devProperties: [String] = []
//   var environment: APIEnvironment = .prod

//   @Published var library: MediaLibrary {
//     get { services.nftService.library }
//     set { services.nftService.library = newValue }
//   }

//   @Published var properties: [PropertyModel] {
//     get { services.marketplaceService.properties }
//     set { services.marketplaceService.properties = newValue }
//   }

//   @Published var mediaProperties: MediaPropertiesResponse {
//     get { services.mediaPropertyService.mediaProperties }
//     set { services.mediaPropertyService.mediaProperties = newValue }
//   }

//   @Published var mediaPropertiesCache: [String: MediaProperty] {
//     get { services.mediaPropertyService.mediaPropertiesCache }
//     set { services.mediaPropertyService.mediaPropertiesCache = newValue }
//   }

//   @Published var mediaPropertiesPageCache: [String: MediaPropertyPage] {
//     get { services.mediaPropertyService.mediaPropertiesPageCache }
//     set { services.mediaPropertyService.mediaPropertiesPageCache = newValue }
//   }

//   @Published var mediaPropertiesSectionCache: [String: MediaPropertySection] {
//     get { services.mediaPropertyService.mediaPropertiesSectionCache }
//     set { services.mediaPropertyService.mediaPropertiesSectionCache = newValue }
//   }

//   @Published var mediaPropertiesMediaItemCache: [String: MediaPropertySectionMediaItem] {
//     get { services.mediaPropertyService.mediaPropertiesMediaItemCache }
//     set { services.mediaPropertyService.mediaPropertiesMediaItemCache = newValue }
//   }

//   @Published var mediaPropertiesSectionItemCache: [String: MediaPropertySectionItem] {
//     get { services.mediaPropertyService.mediaPropertiesSectionItemCache }
//     set { services.mediaPropertyService.mediaPropertiesSectionItemCache = newValue }
//   }

//   @Published var isRefreshing = false

//   @Published var fabricToken: String = "" {
//     didSet {
//       services.setFabricToken(fabricToken)
//     }
//   }

//   var signer: RemoteSigner?
//   var currentEnpointIndex: Int {
//     get { services.networkService.currentEndpointIndex }
//     set { services.networkService.currentEndpointIndex = newValue }
//   }

//   var profile = Profile()
//   var profileClient: ProfileClient?

//   var debugNode: String {
//     get { services.networkService.debugNode }
//     set { services.networkService.debugNode = newValue }
//   }

//   var isDebugNode: Bool {
//     get { services.networkService.isDebugNode }
//     set { services.networkService.isDebugNode = newValue }
//   }

//   // MARK: - Initialization

//   init(createDemoProperties: Bool = true) {
//     print("Fabric init config_url \(configUrl)")
//     self.createDemoProperties = createDemoProperties
//   }

//   // MARK: - Network Service Methods

//   func getEndpoint() throws -> String {
//     return try services.networkService.getEndpoint()
//   }

//   func getNetworkConfig(network: String? = nil) throws -> NetworkConfig {
//     return try services.networkService.getNetworkConfig(network: network)
//   }

//   @MainActor
//   func connect(network: String = "", token: String = "") async throws {
//     debugPrint("Fabric connect: ", network)
//     try await services.networkService.connect(network: network, token: token)

//     guard let ethereumApi = configuration?.getEthereumAPI() else {
//       throw FabricError.configError(
//         "Error getting ethereum apis from config: \(String(describing: configuration))")
//     }

//     guard let asApi = configuration?.getAuthServices() else {
//       throw FabricError.configError(
//         "Error getting authority apis from config: \(String(describing: configuration))")
//     }

//     debugPrint("Authority API: \(asApi)")

//     signer = RemoteSigner(
//       ethApi: ethereumApi, authorityApi: asApi, network: services.networkService.network)

//     profileClient = ProfileClient(fabric: self)

//     if fabricToken == "", token == "" {
//       fabricToken = createStaticToken()
//     } else if !token.isEmpty {
//       fabricToken = token
//     }

//     // Configure all services with signer and token
//     services.configure(signer: signer, fabricToken: fabricToken)

//     debugPrint("Connected network: ", self.network)
//   }

//   func getContentSpaceId() throws -> String {
//     return try services.networkService.getContentSpaceId()
//   }

//   func setConfiguration(configuration: FabricConfiguration) {
//     services.networkService.setConfiguration(configuration: configuration)
//   }

//   // MARK: - Authentication Methods

//   func login(idToken: String, address: String = "", external: Bool = false) async throws
//     -> LoginResponse
//   {
//     return try await services.authenticationService.login(
//       idToken: idToken, address: address, external: external)
//   }

//   func createFabricToken(
//     idToken: String, duration: Int64 = 1 * 24 * 60 * 60 * 1000, address: String = "",
//     external: Bool = false
//   ) async throws -> String {
//     return try await services.authenticationService.createFabricToken(
//       idToken: idToken, duration: duration, address: address, external: external)
//   }

//   func createFabricToken(
//     login: LoginResponse, duration: Int64 = 1 * 24 * 60 * 60 * 1000, external: Bool = false
//   ) async throws -> String {
//     return try await services.authenticationService.createFabricToken(
//       login: login, duration: duration, external: external)
//   }

//   func refreshFabricToken(fabricToken: String, refreshToken: String, nonce: String) async throws
//     -> JSON
//   {
//     return try await services.authenticationService.refreshFabricToken(
//       fabricToken: fabricToken, refreshToken: refreshToken, nonce: nonce)
//   }

//   func getFabricToken(authToken: String) async throws -> String {
//     return try await services.authenticationService.getFabricToken(authToken: authToken)
//   }

//   func startDeviceCodeFlow(
//     domain: String?, clientId: String?,
//     completion: @escaping ([String: AnyObject]?, String?) -> Void
//   ) {
//     services.authenticationService.startDeviceCodeFlow(
//       domain: domain, clientId: clientId, completion: completion)
//   }

//   func getUserInfo(
//     domain: String, accessCode: String,
//     completion: @escaping ([String: AnyObject]?, String?) -> Void
//   ) {
//     services.authenticationService.getUserInfo(
//       domain: domain, accessCode: accessCode, completion: completion)
//   }

//   func checkToken(completion: @escaping (Bool) -> Void) {
//     services.authenticationService.checkToken(completion: completion)
//   }

//   func createWalletAuthorization(
//     address: String = "", email: String = "", expiresAt: Int64 = 0,
//     walletType: String = "Custodial", walletName: String = "Eluvio", clusterToken: String = "",
//     fabricToken: String = "", provider: String = ""
//   ) throws -> String {
//     return try services.authenticationService.createWalletAuthorization(
//       address: address, email: email, expiresAt: expiresAt, walletType: walletType,
//       walletName: walletName, clusterToken: clusterToken, fabricToken: fabricToken,
//       provider: provider)
//   }

//   func createWalletPurchaseUrl(
//     id: String, propertyId: String, pageId: String, listingId: String = "", sectionId: String = "",
//     sectionItemId: String = "", actionId: String = "", permissionIds: [String] = [],
//     secondaryPurchaseOption: String = "", authorization: String = ""
//   ) throws -> String {
//     return try services.authenticationService.createWalletPurchaseUrl(
//       id: id, propertyId: propertyId, pageId: pageId, listingId: listingId, sectionId: sectionId,
//       sectionItemId: sectionItemId, actionId: actionId, permissionIds: permissionIds,
//       secondaryPurchaseOption: secondaryPurchaseOption, authorization: authorization,
//       environment: environment)
//   }

//   func createWalletPageLink(propertyId: String, pageId: String, authorization: String = "")
//     -> String
//   {
//     return services.authenticationService.createWalletPageLink(
//       propertyId: propertyId, pageId: pageId, authorization: authorization, environment: environment
//     )
//   }

//   // MARK: - Environment Methods

//   func getEnvironment() -> APIEnvironment {
//     if let env = UserDefaults.standard.object(forKey: "api_environment") as? String {
//       if env == "staging" {
//         return .staging
//       } else {
//         return .prod
//       }
//     } else {
//       print("Could not get api_environment from user defaults")
//       return environment
//     }
//   }

//   func setEnvironment(env: APIEnvironment) {
//     environment = env
//     services.setEnvironment(env)
//     if let signer = signer {
//       signer.setEnvironment(env: env)
//     }
//   }

//   func getWalletBaseUrl() -> String {
//     return services.networkService.getWalletBaseUrl(environment: getEnvironment())
//   }

//   func getStateStoreUrl() -> String? {
//     return services.networkService.getStateStoreUrl()
//   }

//   func getBadgerAddress() throws -> String {
//     return try services.networkService.getBadgerAddress()
//   }

//   // MARK: - NFT Methods

//   func parseNfts(_ nfts: [JSON], propertyId: String) async throws -> [NFTModel] {
//     return try await services.nftService.parseNfts(nfts, propertyId: propertyId)
//   }

//   func parseNftsToLibrary(_ nfts: [JSON]) async throws -> MediaLibrary {
//     return try await services.nftService.parseNftsToLibrary(nfts)
//   }

//   func parseNfts(_ nfts: [JSON]) async throws -> (
//     items: [NFTModel], featured: Features, albums: [NFTModel], videos: [MediaItem],
//     images: [MediaItem], galleries: [MediaItem], html: [MediaItem], books: [MediaItem],
//     liveStreams: [MediaItem]
//   ) {
//     return try await services.nftService.parseNfts(nfts)
//   }

//   func parseNft(_ _nftmodel: NFTModel) async throws -> (
//     nftModel: NFTModel?, featured: Features, videos: [MediaItem], images: [MediaItem],
//     galleries: [MediaItem], html: [MediaItem], books: [MediaItem], liveStreams: [MediaItem]
//   ) {
//     return try await services.nftService.parseNft(_nftmodel)
//   }

//   func getNFTs(
//     address: String, propertyId: String = "", description: String = "", name: String = ""
//   ) async throws -> [NFTModel] {
//     return try await services.nftService.getNFTs(
//       address: address, propertyId: propertyId, description: description, name: name)
//   }

//   func getNFT(contract: String, token: String = "") -> NFTModel? {
//     return services.nftService.getNFT(contract: contract, token: token)
//   }

//   func getNFTData(tokenUri: String) async throws -> JSON {
//     return try await services.nftService.getNFTData(tokenUri: tokenUri)
//   }

//   func getNFTMeta(tokenUri: String) async throws -> NFTMetaResponse {
//     return try await services.nftService.getNFTMeta(tokenUri: tokenUri)
//   }

//   // MARK: - Media Property Methods

//   func getProperties(
//     includePublic: Bool, noCache: Bool = false, noAuth: Bool = false, newFetch: Bool = true,
//     devMode: Bool = false, properties: [String]? = nil
//   ) async throws -> [MediaProperty] {
//     return try await services.mediaPropertyService.getProperties(
//       includePublic: includePublic, noCache: noCache, noAuth: noAuth, newFetch: newFetch,
//       devMode: devMode, properties: properties)
//   }

//   func getProperty(property: String, noCache: Bool = false, newFetch: Bool = false) async throws
//     -> MediaProperty?
//   {
//     return try await services.mediaPropertyService.getProperty(
//       property: property, noCache: noCache, newFetch: newFetch)
//   }

//   func getPropertyPage(propertyId: String, pageId: String) async throws -> MediaPropertyPage? {
//     return try await services.mediaPropertyService.getPropertyPage(
//       propertyId: propertyId, pageId: pageId)
//   }

//   func getPropertySections(
//     property: String, sections: [String], noCache: Bool = false, newFetch: Bool = false
//   ) async throws -> [MediaPropertySection] {
//     return try await services.mediaPropertyService.getPropertySections(
//       property: property, sections: sections, noCache: noCache, newFetch: newFetch)
//   }

//   func getPropertyPageSections(
//     property: String, page: String, noCache: Bool = false, newFetch: Bool = false
//   ) async throws -> [MediaPropertySection] {
//     return try await services.mediaPropertyService.getPropertyPageSections(
//       property: property, page: page, noCache: noCache, newFetch: newFetch)
//   }

//   func getPropertyMediaItems(property: String, mediaItems: [String]) async throws
//     -> [MediaPropertySectionMediaItem]
//   {
//     return try await services.mediaPropertyService.getPropertyMediaItems(
//       property: property, mediaItems: mediaItems)
//   }

//   func searchProperty(
//     property: String, tags: [String] = [], attributes: [String: Any] = [:], searchTerm: String = "",
//     limit: Int = 30
//   ) async throws -> [MediaPropertySection] {
//     return try await services.mediaPropertyService.searchProperty(
//       property: property, tags: tags, attributes: attributes, searchTerm: searchTerm, limit: limit)
//   }

//   func getPropertyFilters(property: String, primaryFilter: String = "") async throws -> JSON {
//     return try await services.mediaPropertyService.getPropertyFilters(
//       property: property, primaryFilter: primaryFilter)
//   }

//   func getPropertyPermissions(propertyId: String, noCache: Bool = true) async throws -> JSON {
//     return try await services.mediaPropertyService.getPropertyPermissions(
//       propertyId: propertyId, noCache: noCache)
//   }

//   func getMediaItem(mediaId: String) -> MediaPropertySectionMediaItem? {
//     return services.mediaPropertyService.getMediaItem(mediaId: mediaId)
//   }

//   func getSectionItem(sectionId: String, sectionItemId: String) -> MediaPropertySectionItem? {
//     return services.mediaPropertyService.getSectionItem(
//       sectionId: sectionId, sectionItemId: sectionItemId)
//   }

//   func cacheMediaProperties(properties: MediaPropertiesResponse) throws {
//     try services.mediaPropertyService.cacheMediaProperties(properties: properties)
//   }

//   func cachePropertySections(property: String, sections: [MediaPropertySection]) async throws {
//     try await services.mediaPropertyService.cachePropertySections(
//       property: property, sections: sections)
//   }

//   // MARK: - Media Playback Methods

//   func getMediaPlayoutOptions(propertyId: String, mediaId: String) async throws -> JSON {
//     return try await services.mediaPlaybackService.getMediaPlayoutOptions(
//       propertyId: propertyId, mediaId: mediaId)
//   }

//   func getOptions(versionHash: String, params: [JSON]? = [], offering: String = "default")
//     async throws -> JSON
//   {
//     return try await services.mediaPlaybackService.getOptions(
//       versionHash: versionHash, params: params, offering: offering)
//   }

//   func getOptionsFromLink(
//     link: JSON?, params: [JSON]? = [], offering: String = "default", hash: String = ""
//   ) async throws -> (optionsJson: JSON, versionHash: String) {
//     return try await services.mediaPlaybackService.getOptionsFromLink(
//       link: link, params: params, offering: offering, hash: hash)
//   }

//   func getHlsPlaylistFromOptions(
//     optionsJson: JSON?, hash: String, drm: String = "hls-clear", offering: String = "default"
//   ) throws -> String {
//     return try services.mediaPlaybackService.getHlsPlaylistFromOptions(
//       optionsJson: optionsJson, hash: hash, drm: drm, offering: offering)
//   }

//   func getHlsPlaylistFromMediaOptions(
//     optionsJson: JSON?, drm: String = "hls-clear", offering: String = "default"
//   ) throws -> String {
//     return try services.mediaPlaybackService.getHlsPlaylistFromMediaOptions(
//       optionsJson: optionsJson, drm: drm, offering: offering)
//   }

//   func getMediaHTML(link: JSON?, params: [JSON] = []) throws -> String {
//     return try services.mediaPlaybackService.getMediaHTML(link: link, params: params)
//   }

//   func getVersionHashFromLink(link: JSON?) -> String {
//     return services.mediaPlaybackService.getVersionHashFromLink(link: link)
//   }

//   func getUrlFromLink(
//     link: JSON?, baseUrl: String? = nil, params: [JSON]? = [], includeAuth: Bool? = true,
//     resolveHeaders: Bool? = false, staticUrl: Bool = false, hash: String = ""
//   ) throws -> String {
//     return try services.mediaPlaybackService.getUrlFromLink(
//       link: link, baseUrl: baseUrl, params: params, includeAuth: includeAuth,
//       resolveHeaders: resolveHeaders, staticUrl: staticUrl, hash: hash)
//   }

//   func getOptionsJsonFromHash(versionHash: String) async throws -> JSON {
//     return try await services.mediaPlaybackService.getOptionsJsonFromHash(versionHash: versionHash)
//   }

//   // MARK: - HTTP Methods

//   func getJsonRequest(
//     url: String, accessToken: String? = nil, parameters: [String: String] = [:],
//     noAuth: Bool = false
//   ) async throws -> JSON {
//     return try await services.mediaPlaybackService.getJsonRequest(
//       url: url, accessToken: accessToken, parameters: parameters, noAuth: noAuth)
//   }

//   func httpJsonRequest(
//     url: String, method: HTTPMethod, accessToken: String? = nil, parameters: [String: String] = [:],
//     noAuth: Bool = false, body: String = ""
//   ) async throws -> JSON {
//     return try await services.mediaPlaybackService.httpJsonRequest(
//       url: url, method: method, accessToken: accessToken, parameters: parameters, noAuth: noAuth,
//       body: body)
//   }

//   func httpDataRequest(
//     url: String, method: HTTPMethod, accessToken: String? = nil, parameters: [String: String] = [:],
//     noAuth: Bool = false, body: String = ""
//   ) async throws -> Data {
//     return try await services.mediaPlaybackService.httpDataRequest(
//       url: url, method: method, accessToken: accessToken, parameters: parameters, noAuth: noAuth,
//       body: body)
//   }

//   // MARK: - Minting Methods

//   func isOfferActive(offerId: String, nft: NFTModel) async throws -> (
//     isActive: Bool, isRedeemed: Bool, offerStats: JSON
//   ) {
//     return try await services.mintingService.isOfferActive(offerId: offerId, nft: nft)
//   }

//   func redeemOffer(offerId: String, nft: NFTModel, pollSeconds: Int = POLLSECONDS) async throws -> (
//     isRedeemed: Bool, transactionId: String, transactionHash: String
//   ) {
//     return try await services.mintingService.redeemOffer(
//       offerId: offerId, nft: nft, pollSeconds: pollSeconds)
//   }

//   func packOpen(nft: NFTModel, pollSeconds: Int = POLLSECONDS) async throws -> (
//     isComplete: Bool, status: String, transactionId: String, contractAddress: String,
//     tokenId: String
//   ) {
//     return try await services.mintingService.packOpen(nft: nft, pollSeconds: pollSeconds)
//   }

//   func mintItem(
//     tenantId: String, marketplaceId: String, sku: String, contract: String = "",
//     pollSeconds: Int = POLLSECONDS
//   ) async throws -> (isRedeemed: Bool, contractAddress: String, tokenId: String) {
//     return try await services.mintingService.mintItem(
//       tenantId: tenantId, marketplaceId: marketplaceId, sku: sku, contract: contract,
//       pollSeconds: pollSeconds)
//   }

//   func mintEntitlement(tenantId: String, entitlement: String, pollSeconds: Int = POLLSECONDS)
//     async throws -> (isRedeemed: Bool, contractAddress: String, tokenId: String)
//   {
//     return try await services.mintingService.mintEntitlement(
//       tenantId: tenantId, entitlement: entitlement, pollSeconds: pollSeconds)
//   }

//   func findItem(marketplaceId: String, sku: String) async throws -> (item: JSON?, tenantId: String)
//   {
//     return try await services.mintingService.findItem(marketplaceId: marketplaceId, sku: sku)
//   }

//   func findItemAddress(marketplaceId: String, sku: String) async throws -> String {
//     return try await services.mintingService.findItemAddress(marketplaceId: marketplaceId, sku: sku)
//   }

//   func redeemFulfillment(transactionHash: String) async throws -> JSON {
//     return try await services.mintingService.redeemFulfillment(transactionHash: transactionHash)
//   }

//   // MARK: - Marketplace Methods

//   func getMarketplace(marketplaceId: String) async throws -> MarketplaceViewModel {
//     return try await services.marketplaceService.getMarketplace(marketplaceId: marketplaceId)
//   }

//   func findProperty(marketplaceId: String) throws -> PropertyModel? {
//     return try services.marketplaceService.findProperty(marketplaceId: marketplaceId)
//   }

//   // MARK: - Content Object Methods

//   func contentObjectMetadata(id: String, metadataSubtree: String? = "") async throws -> JSON {
//     return try await services.contentService.contentObjectMetadata(
//       id: id, metadataSubtree: metadataSubtree)
//   }

//   func contentObjectLibraryId(_objectId _: String?) async throws -> String {
//     return ""
//   }

//   func getTenants() async throws -> JSON {
//     return try await services.contentService.getTenants()
//   }

//   func getTenantId(objectId: String) async throws -> String {
//     return try await services.contentService.getTenantId(objectId: objectId)
//   }

//   func getMediaCatalogJSON(mediaId: String) async throws -> JSON? {
//     return try await services.contentService.getMediaCatalogJSON(mediaId: mediaId)
//   }

//   // MARK: - Permission Methods

//   func resolvePagePermission(propertyId: String, pageId: String = "") async throws
//     -> ResolvedPermission
//   {
//     return try await services.permissionService.resolvePagePermission(
//       propertyId: propertyId, pageId: pageId)
//   }

//   func resolveContentPermission(
//     propertyId: String, pageId: String = "", sectionId: String = "", sectionItemId: String = "",
//     mediaCollectionId: String = "", mediaListId: String = "", mediaItemId: String = "",
//     permissionAuthState: JSON = JSON(), isSearch: Bool = false
//   ) async throws -> ResolvedPermission {
//     return try await services.permissionService.resolveContentPermission(
//       propertyId: propertyId, pageId: pageId, sectionId: sectionId, sectionItemId: sectionItemId,
//       mediaCollectionId: mediaCollectionId, mediaListId: mediaListId, mediaItemId: mediaItemId,
//       permissionAuthState: permissionAuthState, isSearch: isSearch)
//   }

//   func getBehavior(json: JSON?) throws -> PermisionBehavior {
//     return try services.permissionService.getBehavior(json: json)
//   }

//   func isMediaAuthorized(permission: JSON?, authState: JSON) -> Bool {
//     return services.permissionService.isMediaAuthorized(
//       permission: permission, authState: authState)
//   }

//   func isAuthorized(permission: JSON?, authState: JSON) -> Bool {
//     return services.permissionService.isAuthorized(permission: permission, authState: authState)
//   }

//   func checkPermissionIds(permissionIds: [JSON], authState: JSON) -> Bool {
//     return services.permissionService.checkPermissionIds(
//       permissionIds: permissionIds, authState: authState)
//   }

//   func checkPropertyAuthState(property: MediaProperty?) -> Bool {
//     return services.permissionService.checkPropertyAuthState(property: property)
//   }

//   // MARK: - User Progress Methods

//   func getUserViewedProgressContainer(address: String) throws -> MediaProgressContainer {
//     return try services.userProgressService.getUserViewedProgressContainer(address: address)
//   }

//   func getUserViewedProgress(address: String, mediaId: String) throws -> MediaProgress {
//     return try services.userProgressService.getUserViewedProgress(
//       address: address, mediaId: mediaId)
//   }

//   func setUserViewedProgress(address: String, mediaId: String, progress: MediaProgress) throws {
//     try services.userProgressService.setUserViewedProgress(
//       address: address, mediaId: mediaId, progress: progress)
//   }

//   // MARK: - Utility Methods

//   func createStaticToken() -> String {
//     return services.networkService.createStaticToken()
//   }

//   func createUrl(path: String, token: String = "") -> String {
//     return services.networkService.createUrl(path: path, token: token)
//   }

//   @MainActor
//   func refresh() async {
//     debugPrint("Fabric refresh")

//     if isRefreshing {
//       return
//     }

//     guard let signer = signer else {
//       print("Signer was not initialized!")
//       return
//     }

//     isRefreshing = true
//     defer {
//       isRefreshing = false
//     }

//     do {
//       try await profile.refresh()

//       do {
//         let mediaProperties = try await signer.getProperties(accessCode: fabricToken)
//         try cacheMediaProperties(properties: mediaProperties)
//         self.mediaProperties = mediaProperties
//       } catch {
//         print("error getting mediaProperties: \(error)")
//       }

//       isRefreshing = false
//     } catch {
//       print("Refresh Error: \(error)")
//     }
//   }

//   func resetWalletData() {
//     services.nftService.clearLibrary()
//     services.marketplaceService.clearProperties()
//     services.mediaPropertyService.clearCache()
//   }

//   func reset() {
//     signer = nil
//     fabricToken = ""
//     resetWalletData()

//     UserDefaults.standard.removeObject(forKey: "fabric_network")
//     UserDefaults.standard.removeObject(forKey: "is_external")
//   }

//   /// Legacy method stubs for getPropertyItems and getPropertySectionsJSON
//   func getPropertyItems(property: String, sections: [String]) async throws -> JSON {
//     guard let signer = signer else {
//       throw FabricError.configError("Could not get signer.")
//     }
//     return try await signer.getPropertySectionsJSON(
//       property: property, sections: sections, accessCode: fabricToken)
//   }

//   func getPropertySectionsJSON(property: String, sections: [String]) async throws -> JSON {
//     guard let signer = signer else {
//       throw FabricError.configError("Could not get signer.")
//     }
//     return try await signer.getPropertySectionsJSON(
//       property: property, sections: sections, accessCode: fabricToken)
//   }

//   /// Legacy method stubs for internal caching
//   func getAndCachePropertySections(
//     property: String, sections: [String], noCache: Bool = false, clearCache: Bool = true
//   ) async throws {
//     _ = try await services.mediaPropertyService.getPropertySections(
//       property: property, sections: sections, noCache: noCache, newFetch: clearCache)
//   }

//   func cacheMediaItems(property: String, mediaItems: [String]) async throws {
//     _ = try await services.mediaPropertyService.getPropertyMediaItems(
//       property: property, mediaItems: mediaItems)
//   }
// }
