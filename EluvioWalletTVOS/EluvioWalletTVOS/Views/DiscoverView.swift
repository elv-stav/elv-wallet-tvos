//
//  DiscoverView.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-13.

import Combine
import SDWebImageSwiftUI
import SwiftUI
import SwiftyJSON

// MARK: - Container (Data Fetching)

struct DiscoverView: View {
  @EnvironmentObject var eluvio: EluvioAPI

  @StateObject private var viewModel = MediaPropertiesReactiveViewModel()

  @State private var backgroundImageURL = ""
  @State private var selected: MediaPropertyViewModel = .init()

  var body: some View {
    DiscoverContent(
      isCustomApp: eluvio.isCustomApp(),
      properties: viewModel.propertyViewModels,
      backgroundImageURL: backgroundImageURL,
      selected: $selected,
      propertiesBinding: Binding(
        get: { viewModel.propertyViewModels },
        set: { viewModel.propertyViewModels = $0 }
      )
    )
    .onChange(of: selected) { _, new in
      updateBackgroundImage(for: new)
    }
    .onChange(of: viewModel.propertyViewModels) { _, new in
      if !new.isEmpty && backgroundImageURL.isEmpty {
        handleInitialProperties(new)
      }
    }
    .task(id: eluvio.refreshId) {
      debugPrint("DiscoverView onAppear()")

      // Configure viewModel with fabric reference if not already set
      if viewModel.fabric == nil {
        viewModel.fabric = eluvio.fabric
        viewModel.isCustomApp = eluvio.isCustomApp()
      }

      if viewModel.propertyViewModels.isEmpty {
        viewModel.refresh()
      }
    }
  }

  /// Set selected property and background image when properties first load
  private func handleInitialProperties(_ properties: [MediaPropertyViewModel]) {
    if eluvio.isCustomApp(), properties.count == 1 {
      selected = properties[0]
      withAnimation(.easeIn(duration: 1)) {
        backgroundImageURL = properties[0].startScreenBackground
        debugPrint("Setting backgroundImageURL ", backgroundImageURL)
      }
    } else if properties.count > 0 {
      selected = properties[0]
      withAnimation(.easeIn(duration: 1)) {
        backgroundImageURL = properties[0].backgroundImage
      }
    }
  }

  /// Update background image when selected property changes (view-specific UI logic)
  private func updateBackgroundImage(for property: MediaPropertyViewModel) {
    Task {
      do {
        if let mediaProperty = try await eluvio.fabric.getProperty(
          property: property.id ?? "", newFetch: true)
        {
          let viewItem = await MediaPropertyViewModel.create(
            mediaProperty: mediaProperty, fabric: eluvio.fabric)
          withAnimation(.easeIn(duration: 1)) {
            if eluvio.isCustomApp() {
              backgroundImageURL = viewItem.startScreenBackground
            } else {
              backgroundImageURL = viewItem.backgroundImage
            }
          }
        }
      } catch {
        debugPrint("Could not fetch property for background: ", error)
      }
    }
  }
}

// MARK: - Presentational (Pure Rendering)

/// Pure rendering component for the Discover screen.
/// Takes only resolved display data — no EluvioAPI dependency.
struct DiscoverContent: View {
  let isCustomApp: Bool
  let properties: [MediaPropertyViewModel]
  let backgroundImageURL: String
  @Binding var selected: MediaPropertyViewModel
  @Binding var propertiesBinding: [MediaPropertyViewModel]

  @Namespace private var DiscoverViewNamespace
  @FocusState var headerFocused
  var topId = "top"

  @State private var opacity: Double = 0.0

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      if isCustomApp {
        VStack(alignment: .center, spacing: 40) {
          Spacer()
          if properties.count == 1 {
            WebImage(url: URL(string: properties[0].startScreenImage))
              .resizable()
              .aspectRatio(contentMode: .fit)
              .frame(width: 900, height: 400, alignment: .leading)
              .id(topId)

            MediaPropertyView(property: properties[0], selected: $selected, isSimple: true)
              .prefersDefaultFocus(in: DiscoverViewNamespace)
          }
          Spacer()
        }
      } else {
        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            if !properties.isEmpty {
              HStack {
                Image("start-screen-logo")
                  .resizable()
                  .aspectRatio(contentMode: .fit)
                  .frame(width: 801, height: 240, alignment: .leading)
                  .id(topId)
                Spacer()
              }
              .frame(maxWidth: .infinity)
              .padding(.top, 60)
              .padding(.bottom, 40)

              MediaPropertiesView(
                properties: $propertiesBinding,
                selected: $selected
              )
              .transition(.opacity)
            }
          }
        }
      }
    }
    .opacity(opacity)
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
      .opacity(opacity)
    )
    .scrollClipDisabled()
    .onAppear {
      withAnimation(.easeInOut(duration: 1)) {
        opacity = 1.0
      }
    }
    .onDisappear {
      opacity = 0.0
    }
  }
}

// MARK: - SwiftUI Previews

#Preview("Discover - Multiple Properties") {
  DiscoverContent(
    isCustomApp: false,
    properties: PreviewData.samplePropertyViewModels,
    backgroundImageURL: "",
    selected: .constant(PreviewData.samplePropertyViewModel),
    propertiesBinding: .constant(PreviewData.samplePropertyViewModels)
  )
  .environmentObject(EluvioAPI())
  .preferredColorScheme(.dark)
}

#Preview("Discover - Custom App") {
  DiscoverContent(
    isCustomApp: true,
    properties: [PreviewData.sampleCustomAppPropertyViewModel],
    backgroundImageURL: PreviewData.sampleCustomAppPropertyViewModel.startScreenBackground,
    selected: .constant(PreviewData.sampleCustomAppPropertyViewModel),
    propertiesBinding: .constant([PreviewData.sampleCustomAppPropertyViewModel])
  )
  .environmentObject(EluvioAPI())
  .preferredColorScheme(.dark)
}

#Preview("Discover - Empty State") {
  DiscoverContent(
    isCustomApp: false,
    properties: [],
    backgroundImageURL: "",
    selected: .constant(MediaPropertyViewModel()),
    propertiesBinding: .constant([])
  )
  .environmentObject(EluvioAPI())
  .preferredColorScheme(.dark)
}
