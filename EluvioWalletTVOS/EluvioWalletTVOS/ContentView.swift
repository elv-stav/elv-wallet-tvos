//
//  ContentView.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2023-03-23.
//

import AVKit
import Combine
import SDWebImageSwiftUI
import SwiftUI
import SwiftyJSON

struct ContentView: View {
  @Environment(\.scenePhase) var scenePhase
  @Environment(\.colorScheme) var colorScheme
  @EnvironmentObject var eluvio: EluvioAPI
  @EnvironmentObject var router: Router

  @Environment(\.openURL) private var openURL

  @State private var fabricCancellable: AnyCancellable? = nil

  @State var showNft: Bool = false
  @State var nft = NFTModel()

  @State var showPlayer: Bool = false
  @State var mediaItem: MediaItem?
  @State var playerItem: AVPlayerItem?
  @State var playerFinished = false
  @State var showActivity = true
  @State var backLink = ""
  @State var backLinkIcon = ""

  // Gallery View
  @State var showGallery: Bool = false
  @State var mediaList: [GalleryItem] = []

  @State var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
  @State var timerCancellable: Cancellable? = nil

  @State var showProperty: Bool = false
  @State var property: PropertyModel?

  @State var appeared: Double = 1.0

  @State var showError: Bool = false
  @State var errorMessage: String = ""

  @State private var selectedProperty: MediaPropertyViewModel = .init()

  @State var playerFinsished: Bool = false

  func reset() {
    showNft = false
    nft = NFTModel()
    showPlayer = false
    mediaItem = nil
    playerFinished = false
    showActivity = true
    showProperty = false
    property = nil
    backLink = ""
    backLinkIcon = ""
    mediaList = []
    withAnimation(.easeInOut(duration: 2)) {
      self.appeared = 1.0
    }
  }

  var body: some View {
    NavigationStack(path: $router.routes) {
      Group {
        if eluvio.accountManager.isLoggedOut {
          DiscoverView()
            .environmentObject(self.eluvio)
            .preferredColorScheme(colorScheme)
            .background(Color.mainBackground)
        } else {
          // Don't use NavigationView, pops back to root on ObservableObject update

          ZStack {
            if showActivity {
              ProgressView()
                .edgesIgnoringSafeArea(.all)
            } else {
              MainView()
                .environmentObject(self.eluvio)
                .edgesIgnoringSafeArea(.all)
                .preferredColorScheme(colorScheme)
                .background(Color.mainBackground)
                .navigationBarHidden(true)
            }
          }
        }
      }
      .navigationDestination(for: NavDestination.self) { destination in
        switch destination {
        case .property(let params):
          if let propertyId = params.property?.id {
            MediaPropertyDetailView(propertyId: propertyId, pageId: params.pageId)
              .environmentObject(self.eluvio)
          } else {
            Text("Could not load property.")
              .font(.title)
              .background(.black)
              .edgesIgnoringSafeArea(.all)
          }
        case .html(let params):
          QRView(url: params.url, backgroundImage: params.backgroundImage, title: params.title)
            .environmentObject(self.eluvio)
        case .purchaseQRView(let params):
          PurchaseView(backgroundImage: params.backgroundImage, propertyId: params.propertyId)
            .environmentObject(self.eluvio)
        case .video:
          if let params = eluvio.pathState.videoParams {
            if let playerItem = params.playerItem {
              PlayerView(
                mediaId: params.mediaId,
                playerItem: playerItem,
                property: params.property,
                title: params.title,
                finished: $playerFinished
              )
              .environmentObject(self.eluvio)
            }
          }
        case .videoError:
          if let params = eluvio.pathState.videoErrorParams {
            if let mediaItem = params.mediaItem {
              if params.type == .permission {
                PlayerErrorView(
                  backgroundImageUrl: params.backgroundImage, title: "The media is not available")
              } else if params.type == .upcoming {
                CountDownView(
                  backgroundImageUrl: params.backgroundImage,
                  images: params.images,
                  title: mediaItem.title ?? "",
                  description: mediaItem.description ?? "",
                  infoText: params.headerString,
                  mediaItem: mediaItem,
                  propertyId: params.propertyId)
              }
            }
          }
        case .mediaGrid(let params):
          ScrollView {
            if !params.list.isEmpty {
              SectionItemListView(
                propertyId: params.propertyId ?? "", item: params.sectionItem, list: params.list
              )
              .environmentObject(self.eluvio)
              .edgesIgnoringSafeArea([.leading, .trailing])
            } else if let item = eluvio.pathState.sectionItem {
              if !eluvio.pathState.propertyId.isEmpty {
                SectionItemListView(propertyId: eluvio.pathState.propertyId, item: item)
                  .environmentObject(self.eluvio)
                  .edgesIgnoringSafeArea([.leading, .trailing])
              }
            }
          }
          .scrollClipDisabled()
          .edgesIgnoringSafeArea([.leading, .trailing])
        case let .gallery(items):
          GalleryView(gallery: items)
            .environmentObject(self.eluvio)
        case .search:
          if let params = eluvio.pathState.searchParams {
            SearchView(
              searchString: params.searchTerm,
              propertyId: params.propertyId,
              primaryFilters: params.primaryFilters
            )
            .environmentObject(self.eluvio)
          }
        case let .sectionViewAll(params):
          ScrollView {
            SectionGridView(
              propertyId: params.propertyId, pageId: params.pageId,
              section: params.section, margin: 80, showBackground: false, topPadding: 40
            )
            .environmentObject(self.eluvio)
          }
          .scrollClipDisabled()
          .edgesIgnoringSafeArea(.all)
        case let .nft(nft):
          ItemDetailView(item: nft)
            .environmentObject(self.eluvio)
        case .errorView(let msg):
          Text(msg)
            .font(.title)
            .background(.black)
            .edgesIgnoringSafeArea(.all)
        case .imageView(let params):
          MediaItemView(url: params.url, title: params.title)
            .edgesIgnoringSafeArea(.all)
        case .login(let params):
          /* if params.type == .auth0 {
               DeviceFlowView(property: params.property)
           }else if params.type == .ory { */
          OryDeviceFlowView(property: params.property)
        // }
        case .progress:
          ProgressView()
            .edgesIgnoringSafeArea(.all)
        case .black:
          Color.black
            .edgesIgnoringSafeArea(.all)
        }
      }
    }
    .navigationDestination(for: Routes.self) { route in
      route.view.environmentObject(eluvio)
    }
    .onChange(of: showActivity) {
      debugPrint("ShowActivity ", self.showActivity)
    }
    .fullScreenCover(isPresented: $showPlayer, onDismiss: didFullScreenCoverDismiss) {
      [playerItem, backLink, backLinkIcon] in
      PlayerView(
        playerItem: playerItem, seekTimeS: 0, finished: $playerFinished,
        backLink: backLink, backLinkIcon: backLinkIcon)
    }
    .fullScreenCover(isPresented: $showGallery, onDismiss: didFullScreenCoverDismiss) {
      [mediaList] in
      GalleryView(gallery: mediaList)
    }
    .fullScreenCover(isPresented: $showError, onDismiss: didFullScreenCoverDismiss) {
      HStack {
        Text(errorMessage).font(.description)
          .foregroundColor(.white)
          .multilineTextAlignment(.center)
          .padding()
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
      .background(.black)
    }
    .edgesIgnoringSafeArea(.all)
    .onChange(of: scenePhase) { _, newPhase in
      if newPhase == .inactive {
        print("Inactive")
      } else if newPhase == .active {
        print("Active ")
      } else if newPhase == .background {
        print("Content View Going to the Background")
        Task {
          _ = try await eluvio.fabric.getProperties(includePublic: true, noCache: true)
          await MainActor.run {
            eluvio.needsRefresh()
          }
        }
      }
    }
  }

  func didFullScreenCoverDismiss() {
    if backLink != "" {
      if let url = URL(string: backLink) {
        openURL(url) { accepted in
          debugPrint(
            accepted
              ? "Successfully launched backlink \(backLink)"
              : "Failure launching backlink \(backLink)")
        }
      }
    }
    reset()
    Task {
      try? await Task.sleep(nanoseconds: 1_500_000_000)
      await MainActor.run {
        showActivity = false
      }
    }
  }
}

struct ContentView_Previews: PreviewProvider {
  static var previews: some View {
    ContentView()
      .environmentObject(Fabric())
      .preferredColorScheme(.dark)
  }
}
