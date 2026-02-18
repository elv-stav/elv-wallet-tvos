//
//  MetaMaskFlowView.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2023-07-12.
//

import Combine
import CoreImage.CIFilterBuiltins
import SwiftUI
import SwiftyJSON

struct MetaMaskFlowView: View {
  @Environment(\.presentationMode) var presentationMode
  @Environment(\.colorScheme) var colorScheme
  @EnvironmentObject var eluvio: EluvioAPI

  @State var url = ""
  @State var code = ""
  @State var deviceCode = ""
  @State var timer = Timer.publish(every: 1, on: .main, in: .common)
  @State var timerCancellable: Cancellable? = nil
  @State var showError = false
  @FocusState private var metaMaskFocus: Bool
  @State var showMetaMaskFlow = false

  var Domain = ""

  @State private var response = JSON()
  var property: MediaProperty?

  init(property: MediaProperty? = nil, show _: Binding<Bool>) {
    Domain = "prod-elv.us.auth0.com"
    self.property = property
  }

  var body: some View {
    ZStack {
      Color.mainBackground.edgesIgnoringSafeArea(.all)
      VStack {
        HeaderView()
          .padding(.top, 50)
          .padding(.leading, 80)
          .padding(.bottom, 80)
        Spacer()
      }
      .edgesIgnoringSafeArea(.all)
      VStack(alignment: .center, spacing: 30) {
        VStack(alignment: .center, spacing: 20) {
          Text("Sign On with MetaMask")
            .font(.custom("Helvetica Neue", size: 50))
            .fontWeight(.semibold)

          Image("metamask_logo")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 150)

          Text(code)
            .font(.custom("Helvetica Neue", size: 50))
            .fontWeight(.semibold)

          if url != "" {
            Image(uiImage: GenerateQRCode(from: url))
              .interpolation(.none)
              .resizable()
              .scaledToFit()
              .frame(width: 400, height: 400)
          } else {
            Rectangle()
              .fill(.clear)
              .frame(width: 400, height: 450)
          }
        }
        .frame(width: 700)

        Spacer()
          .frame(height: 10.0)

        Button(action: {
          Task {
            await self.regenerateCode()
          }
        }) {
          Text("Request New Code")
          // .frame(width:400)
        }
      }
    }
    .onAppear(perform: {
      Task {
        await self.regenerateCode()
      }
    })
    .onReceive(timer) { _ in
      Task {
        await checkDeviceVerification()
      }
    }
    .fullScreenCover(isPresented: $showError) {
      VStack {
        Spacer()
        Text("Error connecting to the Network. Please try again later.")
        Spacer()
      }
      .background(Color.black.opacity(0.8))
      .background(.thickMaterial)
    }
  }

  func regenerateCode() async {
    do {
      guard let signer = eluvio.fabric.signer else {
        print("MetaMaskFlowView regenerateCode() called without a signer.")
        return
      }

      let json = try await signer.createMetaMaskLogin()

      response = json

      print("createMetaMaskLogin completed")

      debugPrint("MetaMask create response: ", json)
      // self.url = json?["verification_uri"] as! String
      url = json["metamask_url"].stringValue
      if !url.hasPrefix("https"), !url.hasPrefix("http") {
        url = "https://".appending(url)
      }

      // This doesn't work with tiny
      // self.url = try await signer.shortenUrl(url: self.url)
      debugPrint("Shortened URL: ", url)

      // Tried the metamask:// prefix but doesn't work either
      // self.url = self.url.replacingOccurrences(of: "metamask.app.link", with: "metamask:/")

      debugPrint("METAMASK URL: ", url)

      code = json["id"].stringValue
      deviceCode = json["passcode"].stringValue

      let interval = 5.0
      timer = Timer.publish(every: interval, on: .main, in: .common)
      timerCancellable = timer.connect()
    } catch {
      print("Could not get code for MetaMask login", error)
    }
  }

  func checkDeviceVerification() async {
    print("Metamask checkDeviceVerification \(code)")
    var newProperty: MediaProperty? = property

    do {
      guard
        let result = try await eluvio.fabric.signer?.checkMetaMaskLogin(createResponse: response)
      else {
        print("MetaMaskFlowView checkDeviceVerification() checkMetaMaskLogin returned nil")
        return
      }

      let status = result["status"].intValue

      if status != 200 {
        print("Check value \(result)")
        return
      }

      debugPrint("Result ", result)

      let json = JSON(parseJSON: result["payload"].stringValue)

      if json.isEmpty {
        print("MetaMaskFlowView checkDeviceVerification() json payload is empty.")
        showError = true
        return
      }

      let token = json["token"].stringValue
      let addr = json["addr"].stringValue
      let eth = json["eth"].stringValue
      let expiresAt = json["expiresAt"].int64Value
      let clusterToken = json["clusterToken"].stringValue

      let login = LoginResponse(addr: addr, eth: eth, token: token)

      let account = Account()
      account.type = .Metamask
      account.fabricToken = token
      account.expiresAt = expiresAt
      account.clusterToken = clusterToken
      account.login = login
      try await eluvio.signIn(account: account, property: property?.id ?? "")
      try await eluvio.fabric.getProperties(includePublic: true, newFetch: true)
      newProperty = try await eluvio.fabric.getProperty(property: property?.id ?? "")

    } catch {
      print("checkDeviceVerification error", error)
    }

    await MainActor.run {
      debugPrint("Sign in finished.")
      let last = eluvio.pathState.path.popLast()
      debugPrint("Popped the path state.")
      let params = PropertyParam(property: newProperty!)
      eluvio.pathState.path.append(.property(params))
    }

    timerCancellable!.cancel()
  }
}

// MARK: - SwiftUI Previews

#Preview("MetaMask Flow View") {
  MetaMaskFlowView(property: nil, show: .constant(false))
    .environmentObject(EluvioAPI())
    .preferredColorScheme(.dark)
}
