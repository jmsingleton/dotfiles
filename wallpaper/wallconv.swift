// Re-encode a downloaded video for wallpaper use: HEVC, no audio, every other frame (60->30fps), ~12 Mbps.
// usage: ./convert.sh IN.mp4 ~/.wallpapers/day.mp4   (or night.mp4)
import AVFoundation

let args = CommandLine.arguments
let inURL = URL(fileURLWithPath: args[1]), outURL = URL(fileURLWithPath: args[2])
let mbps = args.count > 3 ? Double(args[3])! : 12
let every = args.count > 4 ? Int(args[4])! : 2
try? FileManager.default.removeItem(at: outURL)

let sem = DispatchSemaphore(value: 0)
Task {
  do {
    let asset = AVURLAsset(url: inURL)
    guard let track = try await asset.loadTracks(withMediaType: .video).first else { fatalError("no video") }
    let (size, fps, transform) = try await track.load(.naturalSize, .nominalFrameRate, .preferredTransform)

    let reader = try AVAssetReader(asset: asset)
    let rOut = AVAssetReaderTrackOutput(track: track, outputSettings: [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange])
    rOut.alwaysCopiesSampleData = false
    reader.add(rOut)

    let writer = try AVAssetWriter(outputURL: outURL, fileType: .mp4)
    let wIn = AVAssetWriterInput(mediaType: .video, outputSettings: [
      AVVideoCodecKey: AVVideoCodecType.hevc,
      AVVideoWidthKey: Int(size.width), AVVideoHeightKey: Int(size.height),
      AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: Int(mbps * 1_000_000),
        AVVideoExpectedSourceFrameRateKey: Int((fps / Float(every)).rounded()),
        AVVideoMaxKeyFrameIntervalKey: Int((fps / Float(every)).rounded()) * 2,
        AVVideoAllowFrameReorderingKey: true,
      ],
    ])
    wIn.transform = transform
    wIn.expectsMediaDataInRealTime = false
    writer.add(wIn)
    writer.shouldOptimizeForNetworkUse = true

    reader.startReading()
    writer.startWriting()
    writer.startSession(atSourceTime: .zero)

    var i = 0, kept = 0
    while let sb = rOut.copyNextSampleBuffer() {
      defer { i += 1 }
      guard i % every == 0 else { continue }
      while !wIn.isReadyForMoreMediaData { try await Task.sleep(nanoseconds: 2_000_000) }
      wIn.append(sb); kept += 1
    }
    wIn.markAsFinished()
    await writer.finishWriting()
    if writer.status != .completed { print("FAILED:", writer.error ?? "unknown") }
    else { print("\(inURL.lastPathComponent): \(i) frames -> \(kept) @ \(fps / Float(every))fps, \(mbps)Mbps HEVC, no audio") }
  } catch { print("ERROR:", error) }
  sem.signal()
}
sem.wait()
