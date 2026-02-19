//
//  MediaPropertyDetailView.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-14.
//

import AVFoundation
import Foundation
import SDWebImageSwiftUI
import SwiftUI
import SwiftyJSON

extension UIImage {
  /// - Description: returns tinted image
  /// - Parameters:
  ///   - qualityMultiplier: when treating SVG image we need to enlarge the image size in order to preserve quality. The smaller the original SVG is compared to desired UIImage frame, the bigger multiplier should be.
  /// - Returns: Tinted image
  func withTintColor(_ color: UIColor, qualityMultiplier: CGFloat = 15) -> UIImage? {
    UIGraphicsBeginImageContextWithOptions(
      CGSize(width: size.width * qualityMultiplier, height: size.height * qualityMultiplier), false,
      scale)
    // 1 We create a rectangle equal to the size of the image
    let drawRect = CGRect(
      x: 0, y: 0, width: size.width * qualityMultiplier, height: size.height * qualityMultiplier)
    // 2 We set a color and fill the whole space with that color
    color.setFill()
    UIRectFill(drawRect)
    // 3 We draw an image over the space with a blend mode of .destinationIn, which is a mode that treats the image as an image mask
    draw(in: drawRect, blendMode: .destinationIn, alpha: 1)

    let tintedImage = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()
    return tintedImage
  }
}

struct IconButton: View {
  @FocusState var focused
  var action: () -> Void
  var iconName: String

  var body: some View {
    Button(action: action) {
      HStack {
        Image(
          uiImage: UIImage(named: iconName)?.withTintColor(focused ? .black : .gray) ?? UIImage()
        )
        .resizable()
        .frame(width: 40, height: 40)
        .padding()
      }
      .background(focused ? .white : Color.black.opacity(0.5))
      .clipShape(Circle())
    }
    .buttonStyle(IconButtonStyle(focused: focused, initialOpacity: 0.7, scale: 1.2))
    .focused($focused)
  }
}

struct MediaPropertyDetailView: View {
  @Namespace var NamespaceProperty
  @Environment(\.colorScheme) var colorScheme
  @EnvironmentObject var eluvio: EluvioAPI

  private let propertyId: String

  private var propertyView: MediaPropertyViewModel?
  private var property: MediaProperty? {
    propertyView?.model
  }
  @State private var activePage: MediaPropertyPage?
  @State private var sections: [MediaPropertySection] = []
  @FocusState private var switcherFocused
  @State private var playerItem: AVPlayerItem? = nil
  @State private var backgroundImage: String = ""
  @State private var subProperties: [PropertySelector] = []
  @State private var currentSubproperty: MediaProperty?
  @State private var currentSubIndex: Int = 0

  init(propertyId: String) {
    self.propertyId = propertyId
    propertyView = PropertyStore.shared.getProperty(id: propertyId)
  }

  /// The property to use for page/section resolution (subproperty if active, otherwise main).
  private var activeProperty: MediaProperty? {
    currentSubproperty ?? property
  }

  var body: some View {
    ScrollView {
      ZStack(alignment: .topLeading) {
        if let item = playerItem {
          VStack {
            LoopingVideoPlayer([item], endAction: .loop)
              .frame(
                width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height
              )
              .edgesIgnoringSafeArea([.top, .leading, .trailing])
              .padding(0)
              .frame(alignment: .topLeading)
              .id("property video \(item.hashValue)")
            Spacer()
          }
          .frame(maxWidth: .infinity, maxHeight: UIScreen.main.bounds.size.height)
        } else if backgroundImage.hasPrefix("http") {
          WebImage(url: URL(string: backgroundImage))
            .resizable()
            .aspectRatio(contentMode: .fill)
            .edgesIgnoringSafeArea([.top, .leading, .trailing])
            .frame(
              width: UIScreen.main.bounds.size.width,
              height: UIScreen.main.bounds.size.height, alignment: .topLeading
            )
            .clipped()
            .id(backgroundImage)
        } else if backgroundImage != "" {
          Image(backgroundImage)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .edgesIgnoringSafeArea([.top, .leading, .trailing])
            .frame(alignment: .topLeading)
            .clipped()
            .id(backgroundImage)
        }

        VStack(spacing: 0) {
          if let activeProperty {
            ForEach(Array(sections.enumerated()), id: \.offset) { index, section in
              MediaPropertySectionView(
                propertyId: activeProperty.id, pageId: activePage?.id ?? "", section: section,
                isFirstSection: index == 0
              )
              .fixedSize(horizontal: false, vertical: true)
              .padding(0)
            }
          }
        }
        .prefersDefaultFocus(in: NamespaceProperty)

        HStack(alignment: .top) {
          Spacer()
          VStack {
            HStack(spacing: 20) {
              if !subProperties.isEmpty {
                Menu {
                  Picker(selection: $currentSubIndex, label: Text("")) {
                    ForEach(Array(subProperties.enumerated()), id: \.offset) { index, property in
                      Text(property.title)
                        .padding(40)
                        .tag(index)
                    }
                  }

                } label: {
                  HStack {
                    Image(
                      uiImage: UIImage(named: "switcher")?.withTintColor(
                        switcherFocused ? .black : .gray) ?? UIImage()
                    )
                    .resizable()
                    .frame(width: 40, height: 40)
                    .padding()
                  }
                  .background(switcherFocused ? .white : Color.black.opacity(0.5))
                  .clipShape(Circle())
                }
                .buttonStyle(
                  IconButtonStyle(focused: switcherFocused, initialOpacity: 0.7, scale: 1.2)
                )
                .focused($switcherFocused)
              }

              IconButton(
                action: {
                  let propId = activeProperty?.id ?? propertyId
                  eluvio.pathState.searchParams = SearchParams(propertyId: propId)
                  eluvio.pathState.path.append(.search)
                }, iconName: "search"
              )
              .padding(.trailing, 20)
              .padding(.top, 20)
            }

            Spacer()
          }
        }
        .zIndex(20)
        .focusSection()
        .padding(.trailing, 80)
        .padding(.top, 80)
        .frame(maxWidth: .infinity, maxHeight: 120)
      }
      .frame(maxWidth: .infinity, alignment: .topLeading)
    }
    .task {
      await loadProperty()
    }
    .scrollClipDisabled()
    .edgesIgnoringSafeArea(.all)
    .accessibilityIdentifier("property_detail_\(propertyId)")
    .onChange(of: currentSubIndex) {
      guard subProperties.count > currentSubIndex else { return }
      let sub = subProperties[currentSubIndex]
      guard sub.propertyId != currentSubproperty?.id else { return }

      Task {
        await PropertyStore.shared.fetchProperty(id: sub.propertyId)
        if let vm = PropertyStore.shared.getProperty(id: sub.propertyId) {
          currentSubproperty = vm.model
          await loadPageAndSections()
        }
      }
    }
    .background(
      Color.black.edgesIgnoringSafeArea(.all)
    )
  }

  private func loadProperty() async {
    await PropertyStore.shared.fetchProperty(id: propertyId)
    await loadSubproperties()
    await loadPageAndSections()
  }

  private func loadPageAndSections() async {
    guard let mediaProperty = activeProperty else { return }

    do {
      let page = try await PropertyStore.shared.getFirstAuthorizedPage(property: mediaProperty)
      await PropertyStore.shared.fetchSections(property: mediaProperty, page: page)
      activePage = page
      sections = PropertyStore.shared.sections(for: page)

      // Populate Fabric's legacy caches so existing section views can look up items
      try? await eluvio.fabric.cachePropertySections(
        property: mediaProperty.id, sections: sections)

      await loadHeroBackground()
    } catch PageRedirectError.purchaseRequired {
      // TODO: Show purchase UI
    } catch {
      print("Error loading page: \(error)")
    }
  }

  private func loadHeroBackground() async {
    guard let section = sections.first,
      let hero = section.hero_items?.array?.first
    else { return }

    let video = hero["display"]["background_video"]
    let background = hero["display"]["background_image"]

    if !video.isEmpty && playerItem == nil {
      do {
        playerItem = try await MakePlayerItemFromLink(fabric: eluvio.fabric, link: video)
      } catch {
        debugPrint("Error making video item: ", error)
      }
    }

    if playerItem == nil, !background.isEmpty {
      do {
        backgroundImage = try eluvio.fabric.getUrlFromLink(link: background)
      } catch {
        debugPrint("Error getting background image url: ", error)
      }
    }
  }

  private func loadSubproperties() async {
    guard let mediaProperty = property, currentSubproperty == nil else { return }

    var parentProperty = mediaProperty
    if let parentId = mediaProperty.parent_id, !parentId.isEmpty {
      if let prop = try? await eluvio.fabric.getProperty(property: parentId) {
        parentProperty = prop
      }
    }

    guard let selections = parentProperty.property_selection?.arrayValue else { return }

    var subs: [PropertySelector] = []
    for subpropSelection in selections {
      do {
        let selectorId = subpropSelection["property_id"].stringValue
        let perms = subpropSelection["permission_item_ids"].arrayValue.map { $0.stringValue }
        let authState = try await eluvio.fabric.getPropertyPermissions(propertyId: selectorId)
        let authorized = eluvio.fabric.checkPermissionIds(
          permissionIds: perms, authState: authState)

        guard authorized else { continue }

        let logoUrl = (try? eluvio.fabric.getUrlFromLink(link: subpropSelection["tile"])) ?? ""
        let iconUrl = (try? eluvio.fabric.getUrlFromLink(link: subpropSelection["icon"])) ?? ""

        let selector = PropertySelector(
          logoUrl: logoUrl,
          iconUrl: iconUrl,
          propertyId: selectorId,
          title: subpropSelection["title"].stringValue)
        if !selector.isEmpty {
          subs.append(selector)
        }
      } catch {
        print("Couldn't process sub property ", subpropSelection)
      }
    }

    if subs.count > 1 {
      subProperties = subs
    }

    if let firstSub = subProperties.first {
      await PropertyStore.shared.fetchProperty(id: firstSub.propertyId)
      if let vm = PropertyStore.shared.getProperty(id: firstSub.propertyId) {
        currentSubproperty = vm.model
      }
    }
  }
}

// MARK: - SwiftUI Previews

#Preview("Icon Button") {
  IconButton(action: {}, iconName: "search")
    .padding()
    .background(Color.black)
}

#Preview("Media Property Detail View") {
  MediaPropertyDetailView(propertyId: "sample-property")
    .environmentObject(EluvioAPI())
    .preferredColorScheme(.dark)
}
