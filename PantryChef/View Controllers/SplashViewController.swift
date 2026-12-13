//
//  SplashViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Splash screen that animates the logo in, plays a sound, then opens the main tab bar.
//

import UIKit

class SplashViewController: UIViewController {

    @IBOutlet var stackLogo : UIStackView!
    @IBOutlet var imgLogo : UIImageView!
    @IBOutlet var lblTitle : UILabel!
    @IBOutlet var lblTagline : UILabel!

    let soundPlayer = SoundPlayer()

    override func viewDidLoad() {
        super.viewDidLoad()

        imgLogo.image = UIImage(systemName: "frying.pan") ?? UIImage(systemName: "fork.knife")
        imgLogo.tintColor = UIColor(named: "AccentColor") ?? UIColor.systemGreen
        imgLogo.contentMode = .scaleAspectFit

        stackLogo.alpha = 0
        stackLogo.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        soundPlayer.playSound(named: "splash_pop", ext: "aiff")

        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.55, initialSpringVelocity: 0.6, options: [], animations: {
            self.stackLogo.alpha = 1
            self.stackLogo.transform = .identity
        }, completion: nil)

        Task {
            try? await Task.sleep(for: .seconds(1.5))
            self.showMainApp()
        }
    }

    func showMainApp()
    {
        let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)

        guard let mainVC = mainStoryboard.instantiateInitialViewController(), let window = view.window else {
            return
        }

        UIView.transition(with: window, duration: 0.5, options: .transitionCrossDissolve, animations: {
            window.rootViewController = mainVC
        }, completion: nil)
    }
}
