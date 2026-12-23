import Foundation
import AVFoundation
import ImageIO
import UniformTypeIdentifiers

// Fotogramas de la animación ficticia aportada en pantalla, sin síntesis.
let asset=AVURLAsset(url:URL(fileURLWithPath:CommandLine.arguments[1]))
let dir=URL(fileURLWithPath:CommandLine.arguments[2])
let gen=AVAssetImageGenerator(asset:asset)
gen.appliesPreferredTrackTransform=true
gen.requestedTimeToleranceBefore=CMTime(value:1,timescale:60)
gen.requestedTimeToleranceAfter=CMTime(value:1,timescale:60)
try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
for arg in CommandLine.arguments.dropFirst(3) {
 let i=Int(arg)!
 let t=CMTime(seconds:Double(i)/25,preferredTimescale:600)
 let cg=try gen.copyCGImage(at:t,actualTime:nil)
 let path=dir.appendingPathComponent(String(format:"%04d.png",i))
 guard let wr=CGImageDestinationCreateWithURL(path as CFURL,UTType.png.identifier as CFString,1,nil) else {
  fatalError("PNG unavailable")
 }
 CGImageDestinationAddImage(wr,cg,nil)
 guard CGImageDestinationFinalize(wr) else {fatalError("PNG export failed")}
}
