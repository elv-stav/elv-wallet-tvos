//
//  onWillDisappear+View.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2023-11-03.
//

import Foundation
import SwiftUI

struct WillDisappearHandler: UIViewControllerRepresentable {
  func makeCoordinator() -> WillDisappearHandler.Coordinator {
    Coordinator(onWillDisappear: onWillDisappear)
  }

  let onWillDisappear: () -> Void

  func makeUIViewController(context: UIViewControllerRepresentableContext<WillDisappearHandler>)
    -> UIViewController
  {
    context.coordinator
  }

  func updateUIViewController(
    _: UIViewController, context _: UIViewControllerRepresentableContext<WillDisappearHandler>
  ) {}

  typealias UIViewControllerType = UIViewController

  class Coordinator: UIViewController {
    let onWillDisappear: () -> Void

    init(onWillDisappear: @escaping () -> Void) {
      self.onWillDisappear = onWillDisappear
      super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
      fatalError("init(coder:) has not been implemented")
    }

    override func viewWillDisappear(_ animated: Bool) {
      super.viewWillDisappear(animated)
      onWillDisappear()
    }
  }
}

struct WillDisappearModifier: ViewModifier {
  let callback: () -> Void

  func body(content: Content) -> some View {
    content
      .background(WillDisappearHandler(onWillDisappear: callback))
  }
}

extension View {
  func onWillDisappear(_ perform: @escaping () -> Void) -> some View {
    modifier(WillDisappearModifier(callback: perform))
  }
}

extension View {
  func onWillAppear(_ perform: @escaping () -> Void) -> some View {
    modifier(WillAppearModifier(callback: perform))
  }
}

struct WillAppearModifier: ViewModifier {
  let callback: () -> Void

  func body(content: Content) -> some View {
    content.background(UIViewLifeCycleHandler(onWillAppear: callback))
  }
}

struct UIViewLifeCycleHandler: UIViewControllerRepresentable {
  typealias UIViewControllerType = UIViewController

  var onWillAppear: () -> Void = {}

  func makeUIViewController(context: UIViewControllerRepresentableContext<Self>)
    -> UIViewControllerType
  {
    context.coordinator
  }

  func updateUIViewController(
    _: UIViewControllerType,
    context _: UIViewControllerRepresentableContext<Self>
  ) {}

  func makeCoordinator() -> Self.Coordinator {
    Coordinator(onWillAppear: onWillAppear)
  }

  class Coordinator: UIViewControllerType {
    let onWillAppear: () -> Void

    init(onWillAppear: @escaping () -> Void) {
      self.onWillAppear = onWillAppear
      super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
      fatalError("init(coder:) has not been implemented")
    }

    override func viewWillAppear(_ animated: Bool) {
      super.viewWillAppear(animated)
      onWillAppear()
    }
  }
}
