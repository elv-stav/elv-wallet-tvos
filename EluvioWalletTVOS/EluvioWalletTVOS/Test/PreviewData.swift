//
//  PreviewData.swift
//  EluvioWalletTVOS
//
//  Provides sample data for SwiftUI Previews.
//  All components can use this data for isolated previews without external dependencies.
//

import Foundation
import SwiftyJSON

// MARK: - Preview Media Property Data

enum PreviewData {
  // MARK: - Sample Media Property

  static let sampleMediaProperty: MediaProperty = {
    var property = MediaProperty()
    property.id = "preview-property-001"
    property.title = "Preview Media Property"
    property.slug = "preview-property"
    return property
  }()

  // MARK: - Sample Media Property Page

  static let sampleMediaPropertyPage: MediaPropertyPage = {
    var page = MediaPropertyPage()
    page.id = "preview-page-001"
    page.slug = "main"
    page.label = "Main Page"
    return page
  }()

  // MARK: - Sample Media Property Section

  static let sampleMediaPropertySection: MediaPropertySection = try! JSONDecoder().decode(
    MediaPropertySection.self,
    from: """
      {"id": "preview-section-001", "type": "automatic", "label": "Featured Content"}
      """.data(using: .utf8)!
  )

  // MARK: - Sample Media Items

  static let sampleMediaItem: MediaPropertySectionMediaItem = {
    var item = MediaPropertySectionMediaItem()
    item.id = "preview-media-001"
    item.title = "Sample Video Title"
    item.description = "This is a sample video description for preview purposes."
    item.media_type = "Video"
    return item
  }()

  static let sampleMediaItems: [MediaPropertySectionMediaItem] = {
    var items: [MediaPropertySectionMediaItem] = []
    for i in 0..<10 {
      var item = MediaPropertySectionMediaItem()
      item.id = "preview-media-\(i)"
      item.title = "Video \(i + 1)"
      item.description = "Description for video \(i + 1)"
      item.media_type = "Video"
      items.append(item)
    }
    return items
  }()

  // MARK: - Sample Section Items

  static let sampleSectionItem: MediaPropertySectionItem = {
    var item = MediaPropertySectionItem()
    item.id = "preview-section-item-001"
    item.label = "Featured Item"
    item.media = sampleMediaItem
    return item
  }()

  static let sampleSectionItems: [MediaPropertySectionItem] = {
    var items: [MediaPropertySectionItem] = []
    for i in 0..<10 {
      var item = MediaPropertySectionItem()
      item.id = "preview-section-item-\(i)"
      item.label = "Item \(i + 1)"
      item.media = sampleMediaItems[i]
      items.append(item)
    }
    return items
  }()

  // MARK: - Sample NFT Model

  static let sampleNFT: NFTModel = {
    var nft = NFTModel()
    nft.id = "preview-nft-001"
    nft.contract_name = "Sample NFT Collection"
    nft.contract_addr = "0x1234567890abcdef"
    nft.token_id = 1
    nft.token_id_str = "1"
    var meta = NFTMetaResponse()
    meta.displayName = "Sample NFT #1"
    meta.description = "A sample NFT for preview purposes"
    nft.meta = meta
    return nft
  }()

  static let sampleNFTs: [NFTModel] = {
    var nfts: [NFTModel] = []
    for i in 0..<5 {
      var nft = NFTModel()
      nft.id = "preview-nft-\(i)"
      nft.contract_name = "Sample NFT Collection"
      nft.contract_addr = "0x1234567890abcdef"
      nft.token_id = i
      nft.token_id_str = "\(i)"
      var meta = NFTMetaResponse()
      meta.displayName = "Sample NFT #\(i)"
      meta.description = "A sample NFT for preview purposes"
      nft.meta = meta
      nfts.append(nft)
    }
    return nfts
  }()

  // MARK: - Sample Resolved Permission

  static let authorizedPermission = ResolvedPermission(
    authorized: true,
    behavior: .Hide
  )

  static let unauthorizedPermission: ResolvedPermission = {
    var perm = ResolvedPermission()
    perm.authorized = false
    perm.behavior = .showPurchase
    return perm
  }()

  // MARK: - Sample Image URLs (using placeholder images)

  static let sampleImageURLs: [String] = [
    "https://picsum.photos/400/225",
    "https://picsum.photos/300/300",
    "https://picsum.photos/248/372",
    "https://picsum.photos/330/470",
  ]

  static var randomImageURL: String {
    sampleImageURLs.randomElement() ?? sampleImageURLs[0]
  }

  // MARK: - Sample Media Card Data

  struct MediaCardPreviewData {
    let display: MediaDisplay
    let image: String
    let title: String
    let subtitle: String
    let isLive: Bool
    let isUpcoming: Bool
    let startTimeString: String

    static let video = MediaCardPreviewData(
      display: .video,
      image: "https://picsum.photos/400/225",
      title: "Sample Video",
      subtitle: "Episode 1",
      isLive: false,
      isUpcoming: false,
      startTimeString: ""
    )

    static let liveVideo = MediaCardPreviewData(
      display: .video,
      image: "https://picsum.photos/400/225",
      title: "Live Stream",
      subtitle: "Now Playing",
      isLive: true,
      isUpcoming: false,
      startTimeString: ""
    )

    static let upcomingVideo = MediaCardPreviewData(
      display: .video,
      image: "https://picsum.photos/400/225",
      title: "Upcoming Event",
      subtitle: "Coming Soon",
      isLive: false,
      isUpcoming: true,
      startTimeString: "Jan 30, 8:00 PM"
    )

    static let squareCard = MediaCardPreviewData(
      display: .square,
      image: "https://picsum.photos/300/300",
      title: "Square Content",
      subtitle: "",
      isLive: false,
      isUpcoming: false,
      startTimeString: ""
    )

    static let featureCard = MediaCardPreviewData(
      display: .feature,
      image: "https://picsum.photos/248/372",
      title: "Feature Film",
      subtitle: "2h 15min",
      isLive: false,
      isUpcoming: false,
      startTimeString: ""
    )

    static let propertyCard = MediaCardPreviewData(
      display: .property,
      image: "https://picsum.photos/330/470",
      title: "Property Name",
      subtitle: "",
      isLive: false,
      isUpcoming: false,
      startTimeString: ""
    )
  }

  // MARK: - Sample Property Model

  static let samplePropertyModel: PropertyModel = .init(
    id: "preview-property-model-001",
    title: "Sample Property",
    logo: "https://picsum.photos/100/100",
    image: "https://picsum.photos/400/600",
    heroImage: "https://picsum.photos/1920/1080",
    featured: Features(),
    media: [],
    albums: [],
    live_streams: [],
    sections: [],
    contents: []
  )

  // MARK: - Sample Marketplace ViewModel

  static let sampleMarketplaceViewModel = MarketplaceViewModel(
    id: "preview-marketplace-001",
    title: "Sample Marketplace",
    image: "https://picsum.photos/400/400",
    logo: "https://picsum.photos/100/100",
    header: "https://picsum.photos/1920/400"
  )

  // MARK: - Sample Search Params

  static let sampleSearchParams = SearchParams(
    propertyId: "preview-property-001"
  )

  // MARK: - Sample Media Property ViewModels (Display-Ready)

  static let samplePropertyViewModel: MediaPropertyViewModel = {
    var vm = MediaPropertyViewModel(model: MediaProperty())
    vm.id = "preview-prop-1"
    vm.title = "UFC"
    vm.name = "UFC"
    vm.image = "https://picsum.photos/330/470"
    vm.backgroundImage = "https://picsum.photos/1920/1080"
    vm.startScreenImage = "https://picsum.photos/900/400"
    vm.startScreenBackground = "https://picsum.photos/1920/1080"
    return vm
  }()

  static let samplePropertyViewModels: [MediaPropertyViewModel] = {
    let titles = ["UFC", "Fox Sports", "Warner Bros"]
    return titles.enumerated().map { index, title in
      var vm = MediaPropertyViewModel(model: MediaProperty())
      vm.id = "preview-prop-\(index)"
      vm.title = title
      vm.name = title
      vm.image = "https://picsum.photos/330/470?random=\(index)"
      vm.backgroundImage = "https://picsum.photos/1920/1080?random=\(index)"
      return vm
    }
  }()

  static let sampleCustomAppPropertyViewModel: MediaPropertyViewModel = {
    var vm = MediaPropertyViewModel(model: MediaProperty())
    vm.id = "preview-custom-1"
    vm.title = "Custom App"
    vm.name = "Custom App"
    vm.image = "https://picsum.photos/330/470"
    vm.backgroundImage = "https://picsum.photos/1920/1080"
    vm.startScreenImage = "https://picsum.photos/900/400"
    vm.startScreenBackground = "https://picsum.photos/1920/1080"
    return vm
  }()
}

// MARK: - Preview Environment Object Provider

/// A mock EluvioAPI for previews that doesn't make any network calls
class PreviewEluvioAPI: ObservableObject {
  @Published var accountManager: AccountManager
  @Published var fabric: Fabric
  @Published var pathState: PathState
  @Published var viewState: ViewState
  @Published var refreshId = UUID().uuidString
  @Published var devMode: Bool = false

  init() {
    accountManager = AccountManager()
    fabric = Fabric()
    pathState = PathState()
    viewState = ViewState()
  }
}
