import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let args = CommandLine.arguments
let inURL = URL(fileURLWithPath: args[1])
let outURL = URL(fileURLWithPath: args[2])
guard let source = CGImageSourceCreateWithURL(inURL as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("No se pudo leer el original") }
let w = image.width, h = image.height, n = w*h
let ptr = UnsafeMutablePointer<UInt8>.allocate(capacity:n*4)
ptr.initialize(repeating:0,count:n*4)
defer { ptr.deallocate() }
let ctx = CGContext(data:ptr,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
// Marca exclusivamente los blancos unidos a una de las esquinas externas.
var exterior = [Bool](repeating:false,count:n)
var stack=[Int](); stack.reserveCapacity(n/16)
func blanco(_ p:Int)->Bool {
    let i=p*4
    let lo=min(ptr[i],ptr[i+1],ptr[i+2]), hi=max(ptr[i],ptr[i+1],ptr[i+2])
    return lo>=225 && Int(hi)-Int(lo)<=30
}
func push(_ p:Int) {
    if !exterior[p] && blanco(p) { exterior[p]=true;stack.append(p) }
}
for p in [0,w-1,n-w,n-1] { push(p) }
var count=0
while let p=stack.popLast() {
    count+=1
    let row=p/w,col=p%w
    if col>0 { push(p-1) }
    if col+1<w { push(p+1) }
    if row>0 { push(p-w) }
    if row+1<h { push(p+w) }
}
// Preserva el interior completo, incluidas las partes claras de la ilustración.
for p in 0..<n where exterior[p] { for c in 0..<4 { ptr[p*4+c]=0 } }
let dest = CGImageDestinationCreateWithURL(outURL as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dest,ctx.makeImage()!,nil)
guard CGImageDestinationFinalize(dest) else { fatalError("No se pudo escribir PNG") }
print("\(w)x\(h): \(count) píxeles exteriores transparentes, \(n-count) intactos")
