
import UIKit
import NeonSDK

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Font.configureFonts(font: .Inter)
        let splash = NeonSplashVC(appIcon: UIImage(named: "images")!, appName: "dfa_dna", progressBarColors: [.white, .green])
        splash.view.backgroundColor = .blue
        
        Neon.configure(window: &self.window,
                       onboardingVC: ViewController(),
                       paywallVC: ViewController(),
                       homeVC: ViewController(),
                       splashVC: splash)
        self.window?.overrideUserInterfaceStyle = .dark
     
        return true
    }
 
    
 
    
}


