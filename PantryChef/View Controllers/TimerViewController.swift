//
//  TimerViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Cooking Timer tab with a minutes/seconds picker, presets, an animated ring, sound and a notification when done.
//

import UIKit
import UserNotifications

class TimerViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {

    // MARK: - Outlets

    /// Animated countdown ring.
    @IBOutlet var ringView : TimerRingView!

    /// Big time label inside the ring, e.g. "10:00".
    @IBOutlet var lblTime : UILabel!

    /// Small state label under the time: Ready, Remaining, Paused or Done.
    @IBOutlet var lblState : UILabel!

    /// Preset choice: Pasta, Eggs, Rice or Custom.
    @IBOutlet var segPreset : UISegmentedControl!

    /// Two-column picker for minutes and seconds.
    @IBOutlet var pkTime : UIPickerView!

    /// Start / Pause button.
    @IBOutlet var btnStart : UIButton!

    /// Reset button.
    @IBOutlet var btnReset : UIButton!

    // MARK: - Data

    /// Minute choices for the picker: 0 to 90.
    let minuteValues : NSArray = NSArray(array: Array(0...90))

    /// Second choices for the picker: 0 to 59.
    let secondValues : NSArray = NSArray(array: Array(0...59))

    /// Segment names, in the same order as the segmented control.
    let presetNames : NSArray = ["Pasta", "Eggs", "Rice", "Custom"]

    /// Cooking time in seconds for each preset. Custom has none, so the picker is used.
    let presetSeconds : NSDictionary = ["Pasta": 600, "Eggs": 420, "Rice": 1080]

    // MARK: - State

    /// Plays the "time's up" sound.
    let soundPlayer = SoundPlayer()

    /// Fires every second while running. nonisolated(unsafe) so deinit can stop it.
    nonisolated(unsafe) var countdownTimer : Timer?

    /// Full length of the current timer, used to work out ring progress.
    var totalSeconds : Int = 600

    /// Seconds still left on the timer.
    var remainingSeconds : Int = 600

    /// Exact time the timer will finish. Stays correct even if the app was in the background.
    var endDate : Date?

    /// True while the countdown is running.
    var isRunning : Bool = false

    // MARK: - View Lifecycle

    /// Runs once when the screen is created. Sets up the picker, notifications and the default preset.
    override func viewDidLoad() {
        super.viewDidLoad()

        pkTime.dataSource = self
        pkTime.delegate = self

        // Set here instead of AppDelegate, which belongs to a teammate.
        UNUserNotificationCenter.current().delegate = NotificationManager.shared
        NotificationManager.shared.requestPermission()

        // Monospaced digits stop the time from jiggling as numbers change.
        lblTime.font = UIFont.monospacedDigitSystemFont(ofSize: 56, weight: .light)

        // Start on Pasta so the screen never opens at 00:00.
        segPreset.selectedSegmentIndex = 0
        presetChanged(sender: segPreset)
        updateControls()
    }

    /// Stops the timer if the screen is ever destroyed.
    deinit {
        countdownTimer?.invalidate()
    }

    // MARK: - Display

    /// Turns seconds into "MM:SS" text.
    func formatTime(_ seconds: Int) -> String
    {
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    /// Updates the time label and the ring.
    func updateDisplay(animated: Bool)
    {
        lblTime.text = formatTime(remainingSeconds)
        // Avoid dividing by zero when no time is set.
        let progress : CGFloat = totalSeconds > 0 ? CGFloat(remainingSeconds) / CGFloat(totalSeconds) : 0
        ringView.setProgress(progress, animated: animated)
    }

    /// Switches Start/Pause text and locks the picker and presets while running.
    func updateControls()
    {
        btnStart.setTitle(isRunning ? "Pause" : "Start", for: .normal)
        // Changing the time mid-countdown would confuse the ring, so lock the inputs.
        segPreset.isEnabled = !isRunning
        pkTime.isUserInteractionEnabled = !isRunning
        UIView.animate(withDuration: 0.25) {
            self.pkTime.alpha = self.isRunning ? 0.3 : 1.0
        }
    }

    /// Sets a new timer length and moves the picker to match.
    func setTime(seconds: Int)
    {
        totalSeconds = seconds
        remainingSeconds = seconds
        pkTime.selectRow(seconds / 60, inComponent: 0, animated: true)
        pkTime.selectRow(seconds % 60, inComponent: 1, animated: true)
        lblState.text = "Ready"
        updateDisplay(animated: true)
    }

    /// Name used in the notification text, e.g. "Pasta", or "cooking" for Custom.
    func currentLabel() -> String
    {
        let name = presetNames[segPreset.selectedSegmentIndex] as! String
        return name == "Custom" ? "cooking" : name
    }

    // MARK: - Actions

    /// Segmented control: loads the preset's time from the NSDictionary.
    @IBAction func presetChanged(sender: Any)
    {
        let name = presetNames[segPreset.selectedSegmentIndex] as! String
        // Custom isn't in the dictionary, so the picker value is kept.
        if let seconds = presetSeconds[name] as? Int {
            setTime(seconds: seconds)
        }
    }

    /// Start/Pause button: one button that toggles between the two.
    @IBAction func startPause(sender: Any)
    {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    /// Reset button: stops the timer and refills the ring.
    @IBAction func resetTimer(sender: Any)
    {
        stopCountdown()
        NotificationManager.shared.cancelTimerDone()
        remainingSeconds = totalSeconds
        lblState.text = "Ready"
        updateControls()
        updateDisplay(animated: true)
    }

    // MARK: - Timer Logic

    /// Starts counting down and schedules the background notification.
    func startTimer()
    {
        if remainingSeconds <= 0 {
            let alert = UIAlertController(title: "No time set", message: "Pick a time or a preset first.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true)
            return
        }

        isRunning = true
        // Counting from an end time keeps the timer accurate if the app was in the background.
        endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(tick), userInfo: nil, repeats: true)

        // The notification fires even if the user leaves the app.
        NotificationManager.shared.scheduleTimerDone(seconds: remainingSeconds, label: currentLabel())

        lblState.text = "Remaining"
        updateControls()
    }

    /// Pauses the countdown and cancels the notification.
    func pauseTimer()
    {
        // Save exactly how much time was left so Start can continue from there.
        if let endDate = endDate {
            remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        }
        stopCountdown()
        NotificationManager.shared.cancelTimerDone()
        lblState.text = "Paused"
        updateControls()
        updateDisplay(animated: false)
    }

    /// Stops the Foundation timer and clears the running state.
    func stopCountdown()
    {
        countdownTimer?.invalidate()
        countdownTimer = nil
        endDate = nil
        isRunning = false
    }

    /// Runs every second: works out the time left and updates the screen.
    @objc func tick()
    {
        guard let endDate = endDate else {
            return
        }
        // ceil rounds up so the label never shows 00:00 while time is still left.
        remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        updateDisplay(animated: true)

        if remainingSeconds == 0 {
            timerFinished()
        }
    }

    /// Runs at 00:00: plays the sound, pulses the ring and shows the alert.
    func timerFinished()
    {
        stopCountdown()
        // The app shows its own alert, so the system banner would be a duplicate.
        NotificationManager.shared.cancelTimerDone()
        lblState.text = "Done"
        updateControls()

        soundPlayer.playSound(named: "timer_done", ext: "aiff")
        ringView.pulse()

        let alert = UIAlertController(title: "Time's up!", message: "Your \(currentLabel()) timer is done.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
            self.resetTimer(sender: self)
        }))
        present(alert, animated: true)
    }

    // MARK: - Picker Methods

    /// Two columns: minutes and seconds.
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2
    }

    /// Row count comes from the NSArray for that column.
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return component == 0 ? minuteValues.count : secondValues.count
    }

    /// Text for each picker row, e.g. "10 min" or "30 sec".
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if component == 0 {
            return "\(minuteValues[row]) min"
        }
        return "\(secondValues[row]) sec"
    }

    /// When the user spins the picker, switch to Custom and use the picked time.
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let minutes = minuteValues[pickerView.selectedRow(inComponent: 0)] as! Int
        let seconds = secondValues[pickerView.selectedRow(inComponent: 1)] as! Int
        totalSeconds = minutes * 60 + seconds
        remainingSeconds = totalSeconds
        // A hand-picked time no longer matches a preset.
        segPreset.selectedSegmentIndex = 3
        lblState.text = "Ready"
        updateDisplay(animated: true)
    }
}
