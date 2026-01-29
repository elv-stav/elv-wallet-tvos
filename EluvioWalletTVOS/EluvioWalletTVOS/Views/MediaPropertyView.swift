//
//  MediaPropertyView.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2024-06-13.
//

import Foundation
import SDWebImageSwiftUI
import SwiftUI

struct MediaPropertyView: View {
  @Environment(\.colorScheme) var colorScheme
  @EnvironmentObject var eluvio: EluvioAPI
  @EnvironmentObject var router: Router
  var property: MediaPropertyViewModel
  @FocusState private var focused: Bool
  @Binding var selected: MediaPropertyViewModel
  static var factor = 1.0
  var isSimple = false
  var simpleText: String {
    return eluvio.accountManager.isLoggedOut ? "Sign In" : "Welcome Back"
  }

  var width: CGFloat {
    if landscape {
      return 417 * MediaPropertyView.factor
    } else {
      return 330 * MediaPropertyView.factor
    }
  }

  var height: CGFloat {
    if landscape {
      return 235 * MediaPropertyView.factor
    } else {
      return 470 * MediaPropertyView.factor
    }
  }

  var cornerRadius: CGFloat {
    if landscape {
      return 16
    } else {
      return 3
    }
  }

  @State var disabled = true
  var landscape: Bool = false

  /// Returns true if we can load the page
  func login(_ _property: MediaProperty? = nil) {
    var prop = _property

    if prop == nil {
      prop = self.property.model
    }

    guard let property = prop else {
      return
    }

    if let login = property.login {
      // debugPrint("login: ", login)

      // let provider = login["settings"]["provider"].stringValue

      var provider = "ory"

      var useAuth0 = login["settings"]["use_auth0"].boolValue
      var disableThirdParty = login["settings"]["disable_third_party_login"].boolValue
      var domain = ""

      if useAuth0 {
        provider = "auth0"
        if disableThirdParty == false {
          domain = login["settings"]["auth0_domain"].stringValue ?? ""
          provider = "external"
        }
      }

      if !provider.isEmpty {
        if provider == "auth0" {
          debugPrint("Auth0 login.")
          if eluvio.accountManager.currentAccount?.type != .Auth0 {
            router.push(to: .login(LoginParam(type: .auth0, property: property)))
            return
          }
        } else if provider == "external" {
          debugPrint("3rdparty login.")
          if eluvio.accountManager.currentAccount?.type != .SSO
            || domain != eluvio.accountManager.currentAccount?.domain
          {
            router.push(to: .login(LoginParam(type: .external, property: property)))
            return
          }
        } else if provider == "ory" {
          debugPrint("Ory login.")
          if eluvio.accountManager.currentAccount?.type != .Ory {
            router.push(to: .login(LoginParam(type: .ory, property: property)))
            return
          }
        } else {
          // Default to Ory:
          if eluvio.accountManager.currentAccount?.type != .Ory {
            router.push(to: .login(LoginParam(type: .ory, property: property)))
            return
          }
        }

        if let currentAccount = eluvio.accountManager.currentAccount {
          debugPrint("Setting current account and going to page.")
          eluvio.fabric.fabricToken = currentAccount.fabricToken
          eluvio.pathState.propertyPage = property.main_page
          let param = PropertyParam(property: property)
          router.push(to: .property(param))
        }
      }
    }
  }

  func buttonPressed() {
    Task {
      do {
        let propertyId = property.id
        if let property = try await eluvio.fabric.getProperty(property: propertyId) {
          debugPrint("propertyID clicked: ", propertyId)

          await MainActor.run {
            eluvio.pathState.property = property
          }

          var skipLogin = false

          if let disableLogin = property.login?["settings"]["disable_login"].boolValue {
            if disableLogin {
              skipLogin = true
              debugPrint("disableLogin ", disableLogin)
            }
          }

          if let currentAccount = eluvio.accountManager.currentAccount {
            if currentAccount.type == .DEBUG {
              skipLogin = true
              eluvio.fabric.fabricToken = currentAccount.fabricToken
            }
          }

          if !skipLogin {
            login()
          } else {
            debugPrint("Going to property page ", property.id)
            eluvio.pathState.propertyPage = property.main_page
            let param = PropertyParam(property: property)
            // router.push(to: .property(param))
            router.push(to: .property(param))
          }
        } else {
          // router.push(to: .errorView("Error finding property."))
        }

      } catch let FabricError.apiError(code, response, error) {
        eluvio.handleApiError(code: code, response: response, error: error)
        login()
      } catch {
        debugPrint("Error finding property ", error.localizedDescription)
        eluvio.signOut()
      }
    }
  }

  var body: some View {
    VStack(spacing: 10) {
      if isSimple {
        Button(action: buttonPressed) {
          Text(simpleText)
        }
        .focused($focused)
        .onAppear {
          focused = true
        }
      } else {
        Button(action: buttonPressed) {
          if property.image != "" {
            VStack {
              WebImage(url: URL(string: property.image))
                .resizable()
                .onSuccess { _, _, _ in
                  self.disabled = false
                }
                .aspectRatio(contentMode: .fill)
                .frame(width: width, height: height)
                .cornerRadius(cornerRadius)
            }
          } else {
            ZStack {
              if property.backgroundImage != "" {
                WebImage(url: URL(string: property.backgroundImage))
                  .resizable()
                  .onSuccess { _, _, _ in
                    self.disabled = false
                  }
                  .aspectRatio(contentMode: .fill)
                  .frame(width: width, height: height)
                  .cornerRadius(3)

                Rectangle()
                  .fill(Color.black)
                  .opacity(focused ? 0.7 : 0.5)
                  .frame(width: width, height: height)
                  .cornerRadius(3)
              } else {
                Rectangle()
                  .fill(Color.secondaryBackground)
                  .frame(width: width, height: height)
                  .cornerRadius(3)
              }
              if property.title.isEmpty {
                // Text("Untitled").font(.largeTitle)
              } else {
                Text(property.title).font(.largeTitle.bold())
              }
            }
          }
        }
        .opacity(self.disabled ? 0 : 1)
        .buttonStyle(TitleButtonStyle(focused: focused, bordered: true, borderRadius: cornerRadius))
        .focused($focused)
      }
    }
    .onChange(of: focused) { _, new in
      if new {
        selected = property
      }
    }
  }
}

struct MediaPropertiesView: View {
  @Environment(\.colorScheme) var colorScheme
  @EnvironmentObject var eluvio: EluvioAPI

  var numColumns = 5
  @Binding var properties: [MediaPropertyViewModel]
  var propertiesGroups: [[MediaPropertyViewModel]] {
    properties.dividedIntoGroups(of: numColumns)
  }

  @Binding var selected: MediaPropertyViewModel

  var isSimple = false

  let columns = [
    GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()),
    GridItem(.flexible()),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      ForEach(propertiesGroups, id: \.self) { groups in
        HStack(alignment: .center, spacing: 20) {
          ForEach(groups, id: \.self) { property in
            MediaPropertyView(property: property, selected: $selected)
              .environmentObject(self.eluvio)
              .fixedSize()
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .task {
      debugPrint("Properties number: ", properties.count)

      var count = 0
      for group in propertiesGroups {
        for property in group {
          count += 1
        }
      }

      debugPrint("PropertyGroups number: ", count)
    }
  }
}

// MARK: - SwiftUI Previews

private struct MediaPropertyViewPreview: View {
  @State private var selected = MediaPropertyViewModel(
    id: "1",
    title: "Sample Property",
    image: "https://picsum.photos/330/470"
  )

  var body: some View {
    MediaPropertyView(
      property: MediaPropertyViewModel(
        id: "1",
        title: "Sample Property",
        image: "https://picsum.photos/330/470"
      ),
      selected: $selected
    )
    .environmentObject(EluvioAPI())
  }
}

#Preview("Media Property View") {
  MediaPropertyViewPreview()
    .padding()
    .background(Color.black)
}

#Preview("Media Property View - With Background") {
  MediaPropertyView(
    property: MediaPropertyViewModel(
      id: "2",
      title: "Property Title",
      backgroundImage: "https://picsum.photos/330/470"
    ),
    selected: .constant(MediaPropertyViewModel(id: "2", title: "Property Title"))
  )
  .environmentObject(EluvioAPI())
  .padding()
  .background(Color.black)
}

#Preview("Media Property View - Landscape") {
  MediaPropertyView(
    property: MediaPropertyViewModel(
      id: "3",
      title: "Landscape Property",
      image: "https://picsum.photos/417/235"
    ),
    selected: .constant(MediaPropertyViewModel(id: "3", title: "Landscape Property")),
    landscape: true
  )
  .environmentObject(EluvioAPI())
  .padding()
  .background(Color.black)
}
