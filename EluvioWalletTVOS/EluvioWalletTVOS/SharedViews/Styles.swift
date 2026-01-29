//
//  Styles.swift
//  EluvioWalletTVOS
//
//  Created by Wayne Tran on 2023-04-14.
//

import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
  let focused: Bool
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .background(focused ? Color.highlight : Color.tinted)
      .cornerRadius(20)
      .scaleEffect(focused ? 1.05 : 1, anchor: .center)
      .shadow(color: .black, radius: focused ? 20 : 5, x: 5, y: 5)
      .animation(.easeIn(duration: 0.2), value: focused)
  }
}

struct DetailButtonStyle: ButtonStyle {
  let focused: Bool
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .background(focused ? Color.highlight : Color.tinted)
      .cornerRadius(20)
      .scaleEffect(focused ? 1.04 : 1, anchor: .center)
      .shadow(color: focused ? .gray.opacity(0.5) : .black, radius: focused ? 8 : 0, x: 2, y: 2)
      .animation(
        focused ? .linear(duration: 0.5).repeatForever() : .easeIn(duration: 0.2), value: focused)
  }
}

struct IconButtonStyle: ButtonStyle {
  let focused: Bool
  var initialOpacity: CGFloat = 1.0
  var highlightColor: Color = .clear
  var buttonColor: Color = .clear
  var scale = 1.03
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .background(focused ? highlightColor : buttonColor)
      .cornerRadius(10)
      .scaleEffect(focused ? scale : 1.0, anchor: .center)
      .animation(focused ? .easeIn(duration: 0.1) : .easeOut(duration: 0.1), value: focused)
      .opacity(focused ? 1.0 : initialOpacity)
  }
}

struct NavButtonStyle: ButtonStyle {
  let focused: Bool
  var initialOpacity: CGFloat = 1.0
  var highlightColor: Color = .clear
  var buttonColor: Color = .clear
  var scale = 1.03
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .background(focused ? highlightColor : buttonColor)
      .cornerRadius(10)
      .scaleEffect(focused ? scale : 1.0, anchor: .center)
      .animation(focused ? .easeIn(duration: 0.1) : .easeOut(duration: 0.1), value: focused)
      .opacity(focused ? 1.0 : initialOpacity)
  }
}

struct NonSelectionButtonStyle: ButtonStyle {
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.clear)
      .background(.clear)
  }
}

struct BannerButtonStyle: ButtonStyle {
  let focused: Bool
  var scale = 1.04
  var bordered = false
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .background(.clear)
      .scaleEffect(focused ? scale : 1, anchor: .center)
      .animation(focused ? .easeIn(duration: 0.2) : .easeOut(duration: 0.2), value: focused)
      .background(
        RoundedRectangle(
          cornerRadius: 0,
          style: .continuous
        )
        .stroke(.tint, lineWidth: bordered && focused ? 4 : 0)
        .scaleEffect(focused ? scale : 1, anchor: .center)
        .animation(focused ? .easeIn(duration: 0.2) : .easeOut(duration: 0.2), value: focused)
      )
  }
}

struct TitleButtonStyle: ButtonStyle {
  let focused: Bool
  var scale = 1.00
  var bordered = false
  var borderRadius = 0.0
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .background(.clear)
      .scaleEffect(focused ? scale : 1, anchor: .center)
      .animation(focused ? .easeIn(duration: 0.2) : .easeOut(duration: 0.2), value: focused)
      .background(
        RoundedRectangle(
          cornerRadius: borderRadius,
          style: .continuous
        )
        .stroke(.tint, lineWidth: bordered && focused ? 4 : 0)
        .scaleEffect(focused ? scale : 1, anchor: .center)
        .animation(focused ? .easeIn(duration: 0.2) : .easeOut(duration: 0.2), value: focused)
      )
  }
}

struct GalleryButtonStyle: ButtonStyle {
  let focused: Bool
  var scale = 1.00
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .opacity(focused ? 1.0 : 0.5)
      .shadow(color: focused ? .gray : .black, radius: focused ? 15 : 2, x: 1, y: 1)
      .cornerRadius(20)
      .scaleEffect(focused ? scale : 1, anchor: .center)
      .animation(.easeIn(duration: 0.2), value: focused)
  }
}

struct ThumbnailButtonStyle: ButtonStyle {
  let focused: Bool
  let selected: Bool
  var scale = 1.00
  private var opacity: CGFloat {
    if focused {
      return 1.0
    }

    if selected {
      return 0.7
    }

    return 0.6
  }

  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .foregroundColor(.white)
      .opacity(opacity)
      .shadow(
        color: focused || selected ? .gray : .black, radius: focused || selected ? 15 : 2, x: 1,
        y: 1
      )
      .cornerRadius(10)
      .scaleEffect(focused || selected ? scale : 1, anchor: .center)
      .animation(.easeIn(duration: 0.2), value: focused)
  }
}

struct TextButtonStyle: ButtonStyle {
  let focused: Bool
  var scale = 1.00
  var selected: Bool = false
  var bordered = false
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .padding([.leading, .trailing], 20)
      .padding([.top, .bottom], 10)
      .background(focused ? .white : .clear)
      .foregroundColor(focused ? .black : .white)
      .cornerRadius(10)
      .opacity(configuration.isPressed || focused || selected ? 1 : 0.6)
      .background(
        RoundedRectangle(
          cornerRadius: 10,
          style: .continuous
        )
        .stroke(.tint, lineWidth: bordered && !focused ? 1 : 0)
      )
  }
}

struct secondaryFilterButtonStyle: ButtonStyle {
  let focused: Bool
  let selected: Bool
  var scale = 1.08
  var isImage: Bool = true
  func makeBody(configuration: Self.Configuration) -> some View {
    if isImage {
      configuration.label
        .foregroundColor(selected ? .black : .white)
        .padding(10)
        .opacity(configuration.isPressed || focused || selected ? 1 : 0.3)
        .scaleEffect(focused ? scale : 1, anchor: .center)
        .scaleEffect(configuration.isPressed ? 0.95 : 1)
        .animation(.easeIn(duration: 0.2), value: focused)
    } else {
      configuration.label
        .padding([.leading, .trailing], 20)
        .padding([.top, .bottom], 10)
        .background(selected ? .white : focused ? Color(hex: 0x8B8B8B) : .clear)
        .foregroundColor(selected ? .black : .white)
        .cornerRadius(10)
        .opacity(configuration.isPressed || focused || selected ? 1 : 0.6)
        .scaleEffect(focused ? scale : 1, anchor: .center)
        .scaleEffect(configuration.isPressed ? 0.95 : 1)
        .animation(.easeIn(duration: 0.2), value: focused)
    }
  }
}

struct primaryFilterButtonStyle: ButtonStyle {
  let focused: Bool
  let selected: Bool
  var scale = 1.08
  func makeBody(configuration: Self.Configuration) -> some View {
    configuration.label
      .padding([.leading, .trailing], 20)
      .padding([.top, .bottom], 10)
      .background(selected ? .white : focused ? Color(hex: 0x8B8B8B) : Color(hex: 0x3B3B3B))
      .foregroundColor(selected ? .black : .white)
      .cornerRadius(10)
      .opacity(configuration.isPressed || focused || selected ? 1 : 0.6)
      .scaleEffect(focused ? scale : 1, anchor: .center)
      .scaleEffect(configuration.isPressed ? 0.95 : 1)
      .animation(.easeIn(duration: 0.2), value: focused)
  }
}

struct propertyFilterButtonStyle: ButtonStyle {
  let focused: Bool
  let selected: Bool
  var scale = 1.00
  func makeBody(configuration: Self.Configuration) -> some View {
    ZStack {
      RoundedRectangle(
        cornerRadius: 10,
        style: .continuous
      )
      .stroke(.tint, lineWidth: focused ? 4 : 1)
      .fill(selected || focused ? Color(hex: 0x3B3B3B) : .clear)
      // .fill(focused ? Color(hex:0x8b8b8b)  : .clear)

      configuration.label
        .padding([.leading, .trailing], 20)
        .foregroundColor(selected ? .white : .white)
        .cornerRadius(10)
    }
    .scaleEffect(configuration.isPressed ? 0.95 : 1)
    .animation(.easeIn(duration: 0.1), value: configuration.isPressed)
    .opacity(configuration.isPressed || selected || focused ? 1 : 0.6)
  }
}

extension Font {
  /// Create a font with the large title text style.
  public static var itemTitle: Font {
    return Font.system(size: 36)
  }

  /// Create a font with the title text style.
  public static var itemSubtitle: Font {
    return Font.system(size: 20)
  }

  public static var description: Font {
    return Font.system(size: 40)
  }

  public static var fine: Font {
    return Font.system(size: 20)
  }

  public static var fineBold: Font {
    return Font.system(size: 20)
  }

  public static var small: Font {
    return Font.system(size: 28)
  }

  public static var smallBold: Font {
    return Font.system(size: 28).bold()
  }

  public static var rowTitle: Font {
    return Font.system(size: 34, weight: .medium)
  }

  public static var rowSubtitle: Font {
    return Font.system(size: 28)
  }

  public static var sectionLogoText: Font {
    return Font.system(size: 24)
  }

  public static var propertyDescription: Font {
    return Font.system(size: 26)
  }

  public static var sectionContainerTitle: Font {
    return Font.system(size: 46, weight: .semibold)
  }

  public static var sectionContainerSubtitle: Font {
    return Font.system(size: 30)
  }
}

// MARK: - SwiftUI Previews

#Preview("Primary Button Style") {
  VStack(spacing: 20) {
    Button("Unfocused") {}
      .buttonStyle(PrimaryButtonStyle(focused: false))
      .frame(width: 200, height: 50)

    Button("Focused") {}
      .buttonStyle(PrimaryButtonStyle(focused: true))
      .frame(width: 200, height: 50)
  }
  .padding()
  .background(Color.black)
}

#Preview("Detail Button Style") {
  VStack(spacing: 20) {
    Button("Unfocused") {}
      .buttonStyle(DetailButtonStyle(focused: false))
      .frame(width: 200, height: 50)

    Button("Focused") {}
      .buttonStyle(DetailButtonStyle(focused: true))
      .frame(width: 200, height: 50)
  }
  .padding()
  .background(Color.black)
}

#Preview("Text Button Style") {
  VStack(spacing: 20) {
    Button("Normal") {}
      .buttonStyle(TextButtonStyle(focused: false))

    Button("Focused") {}
      .buttonStyle(TextButtonStyle(focused: true))

    Button("Selected") {}
      .buttonStyle(TextButtonStyle(focused: false, selected: true))

    Button("Bordered") {}
      .buttonStyle(TextButtonStyle(focused: false, bordered: true))
  }
  .padding()
  .background(Color.black)
}

#Preview("Filter Button Styles") {
  VStack(spacing: 20) {
    Text("Primary Filter").foregroundColor(.white)
    HStack(spacing: 10) {
      Button("Option 1") {}
        .buttonStyle(primaryFilterButtonStyle(focused: false, selected: false))
      Button("Option 2") {}
        .buttonStyle(primaryFilterButtonStyle(focused: true, selected: false))
      Button("Option 3") {}
        .buttonStyle(primaryFilterButtonStyle(focused: false, selected: true))
    }

    Text("Secondary Filter").foregroundColor(.white)
    HStack(spacing: 10) {
      Button("Option 1") {}
        .buttonStyle(secondaryFilterButtonStyle(focused: false, selected: false, isImage: false))
      Button("Option 2") {}
        .buttonStyle(secondaryFilterButtonStyle(focused: true, selected: false, isImage: false))
      Button("Option 3") {}
        .buttonStyle(secondaryFilterButtonStyle(focused: false, selected: true, isImage: false))
    }
  }
  .padding()
  .background(Color.black)
}

#Preview("Font Styles") {
  VStack(alignment: .leading, spacing: 15) {
    Text("Item Title").font(.itemTitle)
    Text("Item Subtitle").font(.itemSubtitle)
    Text("Description").font(.description)
    Text("Fine").font(.fine)
    Text("Fine Bold").font(.fineBold)
    Text("Small").font(.small)
    Text("Small Bold").font(.smallBold)
    Text("Row Title").font(.rowTitle)
    Text("Row Subtitle").font(.rowSubtitle)
    Text("Section Container Title").font(.sectionContainerTitle)
    Text("Section Container Subtitle").font(.sectionContainerSubtitle)
  }
  .foregroundColor(.white)
  .padding()
  .background(Color.black)
}
