// Run from repository root on macOS. Pack four ForgeGUI tiles into RGB565 strings.
import Foundation
import CoreGraphics
import ImageIO
let file = URL(fileURLWithPath:"art/Charms.png")
let src = CGImageSourceCreateWithURL(file as CFURL, nil)!
let sheet = CGImageSourceCreateImageAtIndex(src,0,nil)!
precondition(sheet.width==1024 && sheet.height==1024)
let n = 73
var code = "return {\n"
for (index,key) in ["Bell","Sun","Prism"].enumerated() {
 let tile=sheet.cropping(to:CGRect(x:index%2*512+40,y:index/2*512+40,width:432,height:432))!
 let ctx=CGContext(data:nil,width:n,height:n,bitsPerComponent:8,bytesPerRow:n*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
 ctx.interpolationQuality = .high
 ctx.draw(tile,in:CGRect(x:0,y:0,width:n,height:n))
 let a=ctx.data!.assumingMemoryBound(to:UInt8.self)
 code += key+"=\""
 for i in 0..<(n*n) {
  let r=Int(a[i*4]),g=Int(a[i*4+1]),b=Int(a[i*4+2])
  let word=(r>>3)*2048+(g>>2)*32+(b>>3)
  code += String(format:"%04x",word)
 }
 code += "\",\n"
}
try (code+"}\n").write(toFile:"src/client/Sheet.luau",atomically:true,encoding:.utf8)
