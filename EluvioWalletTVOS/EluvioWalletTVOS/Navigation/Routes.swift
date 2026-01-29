enum Routes: Hashable {
  case property(PropertyParam)
  case video(VideoParams)
  case gallery([GalleryItem])
  case mediaGrid(MediaGridParams)
  case html(HtmlParams)
  case search  // Uses pathState.searchParams (filter ViewModels not Hashable)
  case sectionViewAll(SectionViewAllParams)
  case nft(NFTModel)
  case videoError(VideoErrorParams)  // Uses pathState.videoErrorParams (complex types)
  case login(LoginParam)
  case errorView(String)
  case progress, black
  case purchaseQRView(PurchaseParams)
  case imageView(ImageParams)
}
