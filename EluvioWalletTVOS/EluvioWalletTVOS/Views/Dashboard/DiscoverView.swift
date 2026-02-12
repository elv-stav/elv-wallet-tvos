//
//  DiscoverView.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-13.

import Combine
import SDWebImageSwiftUI
import SwiftUI
import SwiftyJSON

struct DiscoverView: View {
  @EnvironmentObject var eluvio: EluvioAPI
  @Namespace private var DiscoverViewNamespace
  private var properties: [MediaPropertyViewModel] = PropertyStore.shared.properties

  @State var backgroundImageURL = ""

  @State private var selected: MediaPropertyViewModel? = nil

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if properties.isEmpty {
        ProgressView()
          .edgesIgnoringSafeArea(.all)
          .accessibilityIdentifier("loading_indicator")
      } else if eluvio.isCustomApp() {
        CustomAppDiscoverView(
          property: properties.first,
          selected: $selected,
          namespace: DiscoverViewNamespace
        )
      } else {
        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            HStack {
              Image("start-screen-logo")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 801, height: 240, alignment: .leading)
              Spacer()
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 60)
            .padding(.bottom, 40)

            MediaPropertiesView(properties: properties, selected: $selected)
              .environmentObject(self.eluvio.pathState)
              .transition(.opacity)
          }
        }
      }
    }
    .task {
      debugPrint("Fetching all properties")
      await PropertyStore.shared.fetchProperties()
    }
    .accessibilityIdentifier("discover_view")
    .onChange(of: selected) { old, new in
      guard let property = new else { return }
      withAnimation(.easeIn(duration: 1)) {
        if eluvio.isCustomApp() {
          backgroundImageURL = property.startScreenBackground
        } else {
          backgroundImageURL = property.backgroundImage
        }
      }
    }
    .background(
      Group {
        if !backgroundImageURL.isEmpty {
          WebImage(url: URL(string: backgroundImageURL))
            .resizable()
            .aspectRatio(contentMode: .fill)
            .edgesIgnoringSafeArea(.all)
            .frame(width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height)
        }
      }
    )
    .scrollClipDisabled()
  }
}

struct CustomAppDiscoverView: View {
  @EnvironmentObject private var eluvio: EluvioAPI

  var property: MediaPropertyViewModel?
  @Binding var selected: MediaPropertyViewModel?
  var namespace: Namespace.ID

  var body: some View {
    VStack(alignment: .center, spacing: 40) {
      Spacer()
      if let property = property {
        WebImage(url: URL(string: property.startScreenImage))
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 900, height: 400, alignment: .leading)

        MediaPropertyView(property: property, selected: $selected, isSimple: true)
          .environmentObject(eluvio.pathState)
          .prefersDefaultFocus(in: namespace)
      }
      Spacer()
    }
  }
}
