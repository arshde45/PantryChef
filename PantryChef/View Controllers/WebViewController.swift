//
//  WebViewController.swift
//  PantryChef
//
//  Author: Abhishek Chauhan
//  Description: WKWebView screen that opens a recipe's original source page with a loading spinner.
//

import UIKit
import WebKit

class WebViewController: UIViewController, WKNavigationDelegate {

    // MARK: - Fields

    /// The web page shown on screen.
    @IBOutlet var myWebView : WKWebView!

    /// Spinner shown while the page loads.
    @IBOutlet var activity : UIActivityIndicatorView!

    /// Address to open. The screen that opens this one sets it first.
    var urlString : String = "https://www.allrecipes.com"

    // MARK: - View Lifecycle

    /// Loads the page when the screen opens.
    override func viewDidLoad() {
        super.viewDidLoad()

        // A big title would push the page down, so keep the bar small here.
        navigationItem.largeTitleDisplayMode = .never

        // Lets this class hear when loading starts and stops, for the spinner.
        myWebView.navigationDelegate = self

        if let url = URL(string: urlString) {
            myWebView.load(URLRequest(url: url))
        }
    }

    // MARK: - Web View Delegate

    /// Page started loading: show the spinner.
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        activity.isHidden = false
        activity.startAnimating()
    }

    /// Page finished loading: hide the spinner.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        activity.stopAnimating()
        activity.isHidden = true
    }

    /// Page failed (for example, no internet): stop the spinner and say why.
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        activity.stopAnimating()
        activity.isHidden = true

        let alertController = UIAlertController(title: "Page didn't load", message: "Check your internet connection and try again.", preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
        present(alertController, animated: true)
    }
}
