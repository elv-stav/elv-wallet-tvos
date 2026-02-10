extension String {
  func ensuringSuffix(_ suffix: String) -> String {
    hasSuffix(suffix) ? self : self + suffix
  }
}
