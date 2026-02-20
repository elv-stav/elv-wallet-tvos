//
//  EluvioWalletTVOSApp.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2023-03-23.
//

import SwiftUI

@main
struct EluvioWalletTVOSApp: App {
  @StateObject var eluvio = EluvioAPI()
  @StateObject var router: Router = .init()

  init() {
    print("App Init")
  }

  var body: some Scene {
    WindowGroup {
      ZStack {
        Color.black.edgesIgnoringSafeArea(.all)
        ContentView()
          .preferredColorScheme(.dark)
          .environmentObject(eluvio)
          .environmentObject(router)
      }
      .edgesIgnoringSafeArea(.all)
      .task {
        eluvio.router = router
        try? await eluvio.fabric.connect()
      }
    }
  }
}
