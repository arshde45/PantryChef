//
//  SplashViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Splash screen that animates the logo in, plays a sound, then opens the main tab bar.
//

import UIKit

class SplashViewController: UIViewController {

    // MARK: - Fields

    /// Stack holding the logo, title and tagline, animated as one group.
    @IBOutlet var stackLogo : UIStackView!

    /// Green pan icon above the app name.
    @IBOutlet var imgLogo : UIImageView!

    /// "PantryChef" title.
    @IBOutlet var lblTitle : UILabel!

    /// "Cook with what you have" tagline.
    @IBOutlet var lblTagline : UILabel!

    /// Plays the short pop sound when the logo appears.
    let soundPlayer = SoundPlayer()

    // MARK: - View Lifecycle

    /// Sets up the logo and hides it, ready for the animation.
    override func viewDidLoad() {
        super.viewDidLoad()

        // Falls back to fork.knife in case frying.pan isn't available.
        imgLogo.image = UIImage(systemName: "frying.pan") ?? UIImage(systemName: "fork.knife")
        imgLogo.tintColor = UIColor(named: "AccentColor") ?? UIColor.systemGreen
        imgLogo.contentMode = .scaleAspectFit

        // Start small and invisible so it can grow and fade in.
        stackLogo.alpha = 0
        stackLogo.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
    }

    /// Runs once the screen is visible: animates the logo, plays the sound, then moves on.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        soundPlayer.playSound(named: "splash_pop", ext: "aiff")

        // Spring damping below 1 gives a small bounce as the logo lands.
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.55, initialSpringVelocity: 0.6, options: [], animations: {
            self.stackLogo.alpha = 1
            self.stackLogo.transform = .identity
        }, completion: nil)

        // Wait 1.5 seconds so the user sees the logo before the app opens.
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            self.showMainApp()
        }
    }

    // MARK: - Navigation

    /// Swaps the window's root to the Main storyboard's tab bar with a fade.
    func showMainApp()
    {
        let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)

        guard let mainVC = mainStoryboard.instantiateInitialViewController(), let window = view.window else {
            return
        }

        // Replacing the root (instead of presenting) means Back can't return to the splash.
        UIView.transition(with: window, duration: 0.5, options: .transitionCrossDissolve, animations: {
            window.rootViewController = mainVC
        }, completion: nil)
    }
}
