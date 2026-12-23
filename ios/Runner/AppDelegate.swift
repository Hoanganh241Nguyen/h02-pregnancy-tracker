import Flutter
import UIKit
import PhotosUI
import Photos
import ImageIO

@main
@objc class AppDelegate: FlutterAppDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
  private var photoResult: FlutterResult?
  private func photoDirectory() throws -> URL {
    var dir = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("mama_photos",isDirectory:true)
    try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
    var values=URLResourceValues()
    values.isExcludedFromBackup=true
    try dir.setResourceValues(values)
    return dir
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel=FlutterMethodChannel(name:"com.mitora.mama_journey/photos",binaryMessenger:controller.binaryMessenger)
      channel.setMethodCallHandler { [weak self, weak controller] call,result in
        guard let self=self else {result(FlutterError(code:"PHOTO_UNAVAILABLE",message:nil,details:nil));return}
        if call.method=="directory" {
          do { result(try self.photoDirectory().path) }
          catch { result(FlutterError(code:"PHOTO_DIRECTORY",message:"Storage unavailable",details:nil)) }
        } else if call.method=="pick" {
          guard self.photoResult==nil,let controller=controller else {
            result(FlutterError(code:"PHOTO_BUSY",message:"Picker unavailable",details:nil));return
          }
          self.photoResult=result
          if #available(iOS 14, *) {
            var config=PHPickerConfiguration(photoLibrary:.shared())
            config.filter = .images
            config.selectionLimit=1
            let picker=PHPickerViewController(configuration:config)
            picker.delegate=self
            controller.present(picker,animated:true)
          } else {
            guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
              self.completePhoto(FlutterError(code:"PHOTO_PICK",message:"Picker unavailable",details:nil));return
            }
            let picker=UIImagePickerController()
            picker.sourceType = .photoLibrary
            picker.delegate=self
            controller.present(picker,animated:true)
          }
        } else {result(FlutterMethodNotImplemented)}
      }
    }
    return super.application(application,didFinishLaunchingWithOptions:launchOptions)
  }

  private func completePhoto(_ value: Any?) {
    DispatchQueue.main.async { [weak self] in
      guard let self=self else{return}
      let result=self.photoResult
      self.photoResult=nil
      result?(value)
    }
  }

  private func writeJPEG(_ data: Data) throws -> String {
    let name=UUID().uuidString+".jpg"
    let url=try photoDirectory().appendingPathComponent(name)
    try data.write(to:url,options:[.atomic,.completeFileProtectionUntilFirstUserAuthentication])
    return name
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    picker.dismiss(animated:true)
    completePhoto(nil)
  }

  func imagePickerController(_ picker: UIImagePickerController,didFinishPickingMediaWithInfo info:[UIImagePickerController.InfoKey:Any]) {
    picker.dismiss(animated:true)
    guard let image=info[.originalImage] as? UIImage else {completePhoto(nil);return}
    DispatchQueue.global(qos:.userInitiated).async { [weak self] in
      guard let self=self else{return}
      let scale=min(1.0,1800.0/max(image.size.width,image.size.height))
      let size=CGSize(width:max(1,image.size.width*scale),height:max(1,image.size.height*scale))
      let format=UIGraphicsImageRendererFormat()
      format.scale=1
      let rendered=UIGraphicsImageRenderer(size:size,format:format).image {_ in image.draw(in:CGRect(origin:.zero,size:size))}
      do {
        guard let data=rendered.jpegData(compressionQuality:0.88) else {throw NSError(domain:"MamaPhoto",code:1,userInfo:nil)}
        self.completePhoto(try self.writeJPEG(data))
      } catch {self.completePhoto(FlutterError(code:"PHOTO_IMPORT",message:"Unable to save photo",details:nil))}
    }
  }
}

@available(iOS 14, *)
extension AppDelegate: PHPickerViewControllerDelegate {
  func picker(_ picker: PHPickerViewController,didFinishPicking results:[PHPickerResult]) {
    picker.dismiss(animated:true)
    guard let provider=results.first?.itemProvider else {completePhoto(nil);return}
    provider.loadFileRepresentation(forTypeIdentifier:"public.image") { [weak self] url,error in
      guard let self=self else{return}
      do {
        guard let url=url, error==nil,
              let source=CGImageSourceCreateWithURL(url as CFURL,nil),
              let properties=CGImageSourceCopyPropertiesAtIndex(source,0,nil) as? [CFString:Any],
              let w=properties[kCGImagePropertyPixelWidth] as? Int,
              let h=properties[kCGImagePropertyPixelHeight] as? Int,
              w>0,h>0,w<=30000,h<=30000,
              (try url.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0)<=25*1024*1024,
              let cg=CGImageSourceCreateThumbnailAtIndex(source,0,[
                kCGImageSourceCreateThumbnailFromImageAlways:true,
                kCGImageSourceCreateThumbnailWithTransform:true,
                kCGImageSourceThumbnailMaxPixelSize:1800
              ] as CFDictionary),
              let data=UIImage(cgImage:cg).jpegData(compressionQuality:0.88)
        else {throw NSError(domain:"MamaPhoto",code:2,userInfo:nil)}
        self.completePhoto(try self.writeJPEG(data))
      } catch {self.completePhoto(FlutterError(code:"PHOTO_IMPORT",message:"Unable to save photo",details:nil))}
    }
  }
}
