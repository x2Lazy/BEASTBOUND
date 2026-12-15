// Pack original ForgeGUI textures into Rojo modules. Run from the repository root on macOS.
import Foundation
import CoreGraphics
import ImageIO
func texture(_ name:String, _ w:Int, _ h:Int) -> Data {
 let file = URL(fileURLWithPath:"art/"+name+".png")
 let src=CGImageSourceCreateWithURL(file as CFURL,nil)!
 let image=CGImageSourceCreateImageAtIndex(src,0,nil)!
 let ctx=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
 ctx.interpolationQuality = .high
 ctx.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
 let a=ctx.data!.assumingMemoryBound(to:UInt8.self)
 var bytes=Data()
 for i in 0..<(w*h) {
  let r=Int(a[i*4]),g=Int(a[i*4+1]),b=Int(a[i*4+2])
  let word=(r>>3)*2048+(g>>2)*32+(b>>3)
  bytes.append(UInt8(word&255));bytes.append(UInt8(word>>8))
 }
 return bytes
}
func write(_ data:Data, _ key:String) throws {
 let s="return \""+data.base64EncodedString()+"\"\n"
 try s.write(toFile:"src/client/"+key+".luau",atomically:true,encoding:.utf8)
}
let sky=texture("Valley",864,486)
for i in 0..<3 {
 let n=sky.count/3
 try write(sky.subdata(in:i*n..<(i+1)*n),"Valley"+String(i))
}
try write(texture("Icons",336,336),"Symbols")
try write(texture("Charms",320,320),"Trinkets")
