//
//  States.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-08-23.
//

import AVKit
import Combine
import Foundation

enum NavDestination: Hashable {
  case property(PropertyParam)
  case video  // Uses pathState.videoParams (AVPlayerItem not Hashable)
  case gallery([GalleryItem])
  case mediaGrid(MediaGridParams)
  case html(HtmlParams)
  case search  // Uses pathState.searchParams (filter ViewModels not Hashable)
  case sectionViewAll(SectionViewAllParams)
  case nft(NFTModel)
  case videoError  // Uses pathState.videoErrorParams (complex types)
  case login(LoginParam)
  case errorView(String)
  case progress, black
  case purchaseQRView(PurchaseParams)
  case imageView(ImageParams)
}

class PathState: ObservableObject {
  @Published var path: [NavDestination] = []

  var property: MediaProperty?
  var propertyPage: MediaPropertyPage?
  var url: String = ""
  var backgroundImage: String = ""
  var mediaItem: MediaPropertySectionMediaItem?
  var propertyId: String = ""
  var pageId: String = ""
  var section: MediaPropertySection?
  var sectionItem: MediaPropertySectionItem?

  var gallery: [GalleryItem] = []
  var searchParams: SearchParams?
  var videoErrorParams: VideoErrorParams?
  var videoParams: VideoParams?

  var nft: NFTModel?

  func reset() {
    property = nil
    propertyId = ""
    pageId = "main"
    propertyPage = nil
    url = ""
    backgroundImage = ""
    videoParams = nil
    mediaItem = nil
    gallery = []
    searchParams = nil
    section = nil
    sectionItem = nil
    nft = nil
    videoErrorParams = nil
  }
}
