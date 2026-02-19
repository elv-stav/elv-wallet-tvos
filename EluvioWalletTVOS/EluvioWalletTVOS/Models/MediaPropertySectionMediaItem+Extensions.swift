import Foundation

extension MediaPropertySectionMediaItem {
  func thumbnail() -> String {
    let url =
      thumbnail_image_square?.url
      ?? thumbnail_image_portrait?.url
      ?? thumbnail_image_landscape?.url
      ?? ""
    if !url.isEmpty {
      return url + "&width=400"
    }

    return ""
  }

  var startDate: Date? {
    if debugTimeStatus {
      return debugStartDate
    }

    if let startTime = start_time {
      return parseDateString(startTime)
    }

    if let startTime = stream_start_time {
      return parseDateString(startTime)
    }

    return nil
  }

  var streamStartDate: Date? {
    if debugTimeStatus {
      return debugStreamStartDate
    }

    if let startTime = stream_start_time {
      return parseDateString(startTime)
    }
    return startDate
  }

  var endDate: Date? {
    if debugTimeStatus {
      return debugEndDate
    }

    return parseDateString(end_time ?? "")
  }

  var startDateTimeString: String {
    let df = DateFormatter()
    df.dateFormat = "MM.d 'at' hh:mm a"
    df.amSymbol = "AM"
    df.pmSymbol = "PM"

    return df.string(from: startDate ?? Date())
  }

  var streamStartDateTimeString: String {
    let df = DateFormatter()
    df.dateFormat = "MMM d 'at' hh:mm a"
    df.amSymbol = "AM"
    df.pmSymbol = "PM"

    return df.string(from: streamStartDate ?? Date())
  }

  var timeUntilStart: String {
    if isUpcoming {
      let formatter = DateComponentsFormatter()
      formatter.unitsStyle = .positional
      formatter.allowedUnits = [.hour, .minute, .second]
      formatter.zeroFormattingBehavior = .pad

      if let date = startDate {
        let remainingTime: TimeInterval = date.timeIntervalSince(Date())
        return formatter.string(from: remainingTime) ?? ""
      }
    }

    return ""
  }

  var timeUntilStartLong: String {
    if isUpcoming {
      if let date = startDate {
        let remainingTime: TimeInterval = date.timeIntervalSince(Date())

        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full

        if remainingTime >= 60 * 60 * 24 {
          formatter.allowedUnits = [.day, .hour, .minute, .second]
        } else if remainingTime >= 60 * 60 {
          formatter.allowedUnits = [.hour, .minute, .second]
        } else if remainingTime >= 60 {
          formatter.allowedUnits = [.second, .minute]
        } else {
          formatter.allowedUnits = [.second]
        }

        formatter.zeroFormattingBehavior = .pad

        return formatter.string(from: remainingTime) ?? " "
      }
    }

    return ""
  }

  var hasStarted: Bool {
    return !isUpcoming
  }

  var hasEnded: Bool {
    if let endDate = endDate {
      return endDate < Date()
    }
    return false
  }

  var isUpcoming: Bool {
    if hasEnded {
      return false
    }

    if let date = streamStartDate {
      return date > Date()
    }

    if let date = startDate {
      return date > Date()
    }

    return false
  }

  var currentlyLive: Bool {
    if let live = live_video {
      if !isUpcoming && live && hasStarted && !hasEnded {
        return true
      }
    }

    return false
  }

  static func == (lhs: MediaPropertySectionMediaItem, rhs: MediaPropertySectionMediaItem) -> Bool {
    return lhs.id == rhs.id
  }

  func hash(into hasher: inout Hasher) {
    hasher.combine(id)
  }
}
