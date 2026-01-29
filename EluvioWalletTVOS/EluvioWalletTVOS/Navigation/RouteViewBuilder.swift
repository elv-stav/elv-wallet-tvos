import SwiftUI

extension Routes {
  @ViewBuilder var view: some View {
    switch self {
    case .property(let params):
      if let propertyId = params.property?.id {
        MediaPropertyDetailView(propertyId: propertyId, pageId: params.pageId)
      } else {
        Text("Could not load property.")
          .font(.title)
          .background(.black)
          .edgesIgnoringSafeArea(.all)
      }
    case .html(let params):
      QRView(url: params.url, backgroundImage: params.backgroundImage, title: params.title)

    case .purchaseQRView(let params):
      PurchaseView(backgroundImage: params.backgroundImage, propertyId: params.propertyId)
    //    case .video(let params):
    //    if let playerItem = params.playerItem {
    //    PlayerView(
    //    mediaId: params.mediaId,
    //    playerItem: playerItem,
    //    property: params.property,
    //    title: params.title,
    //    finished: $playerFinished
    //    )
    //    }
    //    case .videoError:
    //    if let params = eluvio.pathState.videoErrorParams {
    //    if let mediaItem = params.mediaItem {
    //    if params.type == .permission {
    //    PlayerErrorView(
    //    backgroundImageUrl: params.backgroundImage, title: "The media is not available")
    //    } else if params.type == .upcoming {
    //    CountDownView(
    //    backgroundImageUrl: params.backgroundImage,
    //    images: params.images,
    //    title: mediaItem.title ?? "",
    //    description: mediaItem.description ?? "",
    //    infoText: params.headerString,
    //    mediaItem: mediaItem,
    //    propertyId: params.propertyId)
    //    }
    //    }
    //    }
    case .video:
      // Video uses pathState.videoParams (AVPlayerItem not Hashable)
      // This route requires @EnvironmentObject access - see ContentView.swift
      EmptyView()
    case .videoError:
      // VideoError uses pathState.videoErrorParams (complex types)
      // This route requires @EnvironmentObject access - see ContentView.swift
      EmptyView()
    case .mediaGrid(let params):
      ScrollView {
        if !params.list.isEmpty {
          SectionItemListView(
            propertyId: params.propertyId ?? "", item: params.sectionItem, list: params.list
          )
          .edgesIgnoringSafeArea([.leading, .trailing])
        }
      }
      .scrollClipDisabled()
      .edgesIgnoringSafeArea([.leading, .trailing])
    case .gallery(let items):
      GalleryView(gallery: items)

    case .search:
      //     if let params = eluvio.pathState.searchParams {
      //     SearchView(
      //         searchString: params.searchTerm,
      //         propertyId: params.propertyId,
      //         primaryFilters: params.primaryFilters
      //     )

      // }
      // Search uses pathState.searchParams (filter ViewModels not Hashable)
      // This route requires @EnvironmentObject access - see ContentView.swift
      EmptyView()
    case .sectionViewAll(let params):
      ScrollView {
        SectionGridView(
          propertyId: params.propertyId, pageId: params.pageId,
          section: params.section, margin: 80, showBackground: false, topPadding: 40
        )

      }
      .scrollClipDisabled()
      .edgesIgnoringSafeArea(.all)
    case .nft(let nft):
      ItemDetailView(item: nft)
    case .errorView(let msg):
      Text(msg)
        .font(.title)
        .background(.black)
        .edgesIgnoringSafeArea(.all)
    case .imageView(let params):
      MediaItemView(url: params.url, title: params.title)
        .edgesIgnoringSafeArea(.all)
    case .login(let params):
      OryDeviceFlowView(property: params.property)
    case .progress:
      ProgressView()
        .edgesIgnoringSafeArea(.all)
    case .black:
      Color.black
        .edgesIgnoringSafeArea(.all)
    }
  }
}
