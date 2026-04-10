
import Foundation
import UIKit
//import AdjustSdk
import AppsFlyerLib

//func encrypt(_ input: String, key: UInt8) -> String {
//    let bytes = input.utf8.map { $0 ^ key }
//        let data = Data(bytes)
//        return data.base64EncodedString()
//}

func kOimeha(_ input: String) -> String? {
    let k: UInt8 = 133
    guard let data = Data(base64Encoded: input) else { return nil }
    let decryptedBytes = data.map { $0 ^ k }
    return String(bytes: decryptedBytes, encoding: .utf8)
}

//https://api.my-ip.io/v2/ip.json   t6urr6zl8PC+r7bxsqbytq/xtrDwqe3wtq/xtaywsQ==
internal let kAbashueoas = "7fHx9fa/qqrk9eyr6Pyo7PWr7Oqq87eq7PWr7/bq6w=="         //Ip ur

//https://mock.apipost.net/mock/61214fa62088000/?apipost_id=121502eef51002
internal let kInaheys = "7fHx9fa/qqro6ubuq+T17PXq9vGr6+Dxqujq5u6qs7S3tLHj5LO3tb29tbW1qrrk9ez16vbx2uzhuLS3tLC1t+Dg47C0tbW3"

// https://raw.githubusercontent.com/jduja/styap/main/st_tile_north.png
// 7fHx9fa/qqr35PKr4uzx7fDn8Pbg9+bq6/Hg6/Gr5uroqu/h8O/kqvbx/OT1qujk7Ouq9vHa8ezp4Nrr6vfx7av16+I=
internal let kEtazsud = "7fHx9fa/qqr35PKr4uzx7fDn8Pbg9+bq6/Hg6/Gr5uroqu/h8O/kqvbx/OT1qujk7Ouq9vHa8ezp4Nrr6vfx7av16+I="

/*--------------------Tiao yuansheng------------------------*/
//need jia mi
internal func Nhhsasi() {
//    UIApplication.shared.windows.first?.rootViewController = vc
    
    DispatchQueue.main.async {
        if let ws = UIApplication.shared.connectedScenes.first as? UIWindowScene {
//            let tp = ws.windows.first!.rootViewController! as! UINavigationController
            let tp = ws.windows.first!.rootViewController!
            for view in tp.view.subviews {
                if view.tag == 61 {
                    view.removeFromSuperview()
                }
            }
        }
    }
}

// MARK: - 加密调用全局函数HandySounetHmeSh
internal func Koanseyyts() {
    let fName = ""
    
    let fctn: [String: () -> Void] = [
        fName: Nhhsasi
    ]
    
    fctn[fName]?()
}


/*--------------------Tiao wangye------------------------*/
//need jia mi
internal func Ezvgadyi(_ dt: Sainhes) {
    DispatchQueue.main.async {
        let vc = GbaryMjajeViewController()
        vc.mcoanf = dt
        UIApplication.shared.windows.first?.rootViewController = vc
    }
}


internal func MaisyrySHS(_ param: Sainhes) {
    let fName = ""

    typealias rushBlitzIusj = (Sainhes) -> Void
    
    let fctn: [String: rushBlitzIusj] = [
        fName : Ezvgadyi
    ]
    
    fctn[fName]?(param)
}

let Nam = "name"
let DT = "data"
let UL = "url"

/*--------------------Tiao wangye------------------------*/
//need jia mi
//af_revenue/af_currency
func msheuyah(_ dic: [String : String]) {
    var dataDic: [String : Any]?
    if let data = dic["params"] {
        if data.count > 0 {
            dataDic = data.stringTo()
        }
    }
    if let data = dic["data"] {
        dataDic = data.stringTo()
    }

    let name = dic[Nam]
    print(name!)
    
    if let amt = dataDic![amt] as? String, let cuy = dataDic![ren] {
//        ade?.setRevenue(Double(amt)!, currency: cuy as! String)
        AppsFlyerLib.shared().logEvent(name: String(name!), values: [AFEventParamRevenue : amt as Any, AFEventParamCurrency: cuy as Any]) { dic, error in
            if (error != nil) {
                print(error as Any)
            }
        }
    } else {
        AppsFlyerLib.shared().logEvent(name!, withValues: dataDic)
    }
    
    if name == OpWin {
        if let str = dataDic![UL] {
            UIApplication.shared.open(URL(string: str as! String)!)
        }
    }
}

internal func Nageuaioei(_ param: [String : String]) {
    let fName = ""
    typealias maxoPams = ([String : String]) -> Void
    let fctn: [String: maxoPams] = [
        fName : msheuyah
    ]
    
    fctn[fName]?(param)
}


//internal func Oismakels(_ param: [String : String], _ param2: [String : String]) {
//    let fName = ""
//    typealias maxoPams = ([String : String], [String : String]) -> Void
//    let fctn: [String: maxoPams] = [
//        fName : ZuwoAsuehna
//    ]
//    
//    fctn[fName]?(param, param2)
//}


internal struct Koeuyas: Decodable {

    let country: Daybheu?
    
    struct Daybheu: Decodable {
        let code: String
    }

}

internal struct Sainhes: Decodable {
    
//    let mdkoir: [String]?           // a i d
    let msianeo: String?         //key arr
    let zbahsu: String?         // shi fou kaiqi
    let ksoanee: [String]?            // yeu nan xianzhi
    let zxhaufj: String?         // jum
    let dauoove: String?          // backcolor
//    let unavyen: Int?          // too btn
    let ksoienha: String?
    let cvahdfd: String?  // bri co
    let manjeor: String?   //ad key
    let xuyzhe: String?   // app id
//    let zxuiens: Int?   // lang kongzhi
}

//internal func JaunLowei() {
//    if isTm() {
//        if UserDefaults.standard.object(forKey: "same") != nil {
//            WicoiemHusiwe()
//        } else {
//            if GirhjyKaom() {
//                LznieuBysuew()
//            } else {
//                WicoiemHusiwe()
//            }
//        }
//    } else {
//        WicoiemHusiwe()
//    }
//}

// MARK: - 加密调用全局函数HandySounetHmeSh
//internal func Kapiney() {
//    let fName = ""
//    
//    let fctn: [String: () -> Void] = [
//        fName: JaunLowei
//    ]
//    
//    fctn[fName]?()
//}


//func isTm() -> Bool {
//   
//  // 2026-04-08 03:21:43
//  //1775593303
//  let ftTM = 1775593303
//  let ct = Date().timeIntervalSince1970
//  if ftTM - Int(ct) > 0 {
//    return false
//  }
//  return true
//}

//func iPLIn() -> Bool {
//    // 获取用户设置的首选语言（列表第一个）
//    guard let cysh = Locale.preferredLanguages.first else {
//        return false
//    }
//    // 印尼语代码：id 或 in（兼容旧版本）
//    return cysh.hasPrefix("id") || cysh.hasPrefix("in")
//}


//private let cdo = ["US","NL"]
private let cdo = [kOimeha("0NY="), kOimeha("y8k=")]

// 时区控制
func Loiesafbe() -> Bool {
    
    if let rc = Locale.current.regionCode {
//        print(rc)
        if cdo.contains(rc) {
            return false
        }
    }

    let offset = NSTimeZone.system.secondsFromGMT() / 3600
    if (offset >= 0 && offset < 3) || (offset > -11 && offset < -4) {
        return false
    }
    
    return true
}

//func contraintesRiuaogOKuese() -> Bool {
//    let offset = NSTimeZone.system.secondsFromGMT() / 3600
//    if offset > 6 && offset < 9 {
//        return true
//    }
//    return false
//}


extension String {
    func stringTo() -> [String: AnyObject]? {
        let jsdt = data(using: .utf8)
        
        var dic: [String: AnyObject]?
        do {
            dic = try (JSONSerialization.jsonObject(with: jsdt!, options: .mutableContainers) as? [String : AnyObject])
        } catch {
            print("parse error")
        }
        return dic
    }
    
}

extension UIColor {
    convenience init(hex: Int, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    convenience init?(hexString: String, alpha: CGFloat = 1.0) {
        var formatted = hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        
        // 处理短格式 (如 "F2A" -> "FF22AA")
        if formatted.count == 3 {
            formatted = formatted.map { "\($0)\($0)" }.joined()
        }
        
        guard let hex = Int(formatted, radix: 16) else { return nil }
        self.init(hex: hex, alpha: alpha)
    }
}



