import Foundation

struct ImageParams: Hashable {
  var url: String = ""
  var title: String = ""
}

enum LoginType: String {
  case auth0, ory, external
}

struct MediaGridParams: Hashable {
  var propertyId: String?
  var pageId: String = "main"
  var list: [String] = []
  var sectionItem: MediaPropertySectionItem?
}

struct PropertyParam: Hashable {
  var property: MediaProperty
  var pageId: String = "main"
}

struct LoginParam: Hashable {
  var type: LoginType
  var property: MediaProperty
}

struct SearchParams: Hashable {
  var propertyId: String = ""
  var searchTerm: String = ""
  var primaryFilters: [PrimaryFilterViewModel] = []
  var secondaryFilters: [SecondaryFilterViewModel] = []
  var currentPrimaryFilter: PrimaryFilterViewModel?
  var currentSecondaryFilter: SecondaryFilterViewModel?
}

enum VideoErrorType: String, Hashable {
  case permission, upcoming
}

struct VideoParams: Hashable {
  struct PlayoutInfo: Hashable {
    var hlsPlaylistUrl: String
    var drmType: String
    var licenseServer: String = ""
  }

  var mediaId: String = ""
  var title: String = ""
  var description: String = ""
  var imageThumb: String = ""
  var playout: PlayoutInfo
  var property: MediaProperty?
}

struct VideoErrorParams: Hashable{
  var mediaItem: MediaPropertySectionMediaItem?
  var type: VideoErrorType = .permission
  var backgroundImage: String = ""
  var images: [String] = []
  var headerString: String = ""
  var propertyId: String = ""
}

struct HtmlParams: Hashable {
  var url: String = ""
  var backgroundImage: String = ""
  var title: String = ""
}

struct PurchaseParams: Hashable {
  var url: String = ""
  var backgroundImage: String = ""
  var propertyId: String = ""
  var pageId: String = ""
  var sectionId: String = ""
  var sectionItem: MediaPropertySectionItem?
  var mediaItem: MediaPropertySectionMediaItem?
}

struct SectionViewAllParams: Hashable {
  var propertyId: String
  var pageId: String
  var section: MediaPropertySection
}
