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

    @IBOutlet var ringView : TimerRingView!
    @IBOutlet var lblTime : UILabel!
    @IBOutlet var lblState : UILabel!
    @IBOutlet var segPreset : UISegmentedControl!
    @IBOutlet var pkTime : UIPickerView!
    @IBOutlet var btnStart : UIButton!
    @IBOutlet var btnReset : UIButton!

    let minuteValues : NSArray = NSArray(array: Array(0...90))
    let secondValues : NSArray = NSArray(array: Array(0...59))
    let presetNames : NSArray = ["Pasta", "Eggs", "Rice", "Custom"]
    let presetSeconds : NSDictionary = ["Pasta": 600, "Eggs": 420, "Rice": 1080]

    let soundPlayer = SoundPlayer()
    nonisolated(unsafe) var countdownTimer : Timer?
    var totalSeconds : Int = 600
    var remainingSeconds : Int = 600
    var endDate : Date?
    var isRunning : Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()

        pkTime.dataSource = self
        pkTime.delegate = self

        UNUserNotificationCenter.current().delegate = NotificationManager.shared
        NotificationManager.shared.requestPermission()

        lblTime.font = UIFont.monospacedDigitSystemFont(ofSize: 56, weight: .light)

        segPreset.selectedSegmentIndex = 0
        presetChanged(sender: segPreset)
        updateControls()
    }

    deinit {
        countdownTimer?.invalidate()
    }

    func formatTime(_ seconds: Int) -> String
    {
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    func updateDisplay(animated: Bool)
    {
        lblTime.text = formatTime(remainingSeconds)
        let progress : CGFloat = totalSeconds > 0 ? CGFloat(remainingSeconds) / CGFloat(totalSeconds) : 0
        ringView.setProgress(progress, animated: animated)
    }

    func updateControls()
    {
        btnStart.setTitle(isRunning ? "Pause" : "Start", for: .normal)
        segPreset.isEnabled = !isRunning
        pkTime.isUserInteractionEnabled = !isRunning
        UIView.animate(withDuration: 0.25) {
            self.pkTime.alpha = self.isRunning ? 0.3 : 1.0
        }
    }

    func setTime(seconds: Int)
    {
        totalSeconds = seconds
        remainingSeconds = seconds
        pkTime.selectRow(seconds / 60, inComponent: 0, animated: true)
        pkTime.selectRow(seconds % 60, inComponent: 1, animated: true)
        lblState.text = "Ready"
        updateDisplay(animated: true)
    }

    func currentLabel() -> String
    {
        let name = presetNames[segPreset.selectedSegmentIndex] as! String
        return name == "Custom" ? "cooking" : name
    }

    @IBAction func presetChanged(sender: Any)
    {
        let name = presetNames[segPreset.selectedSegmentIndex] as! String
        if let seconds = presetSeconds[name] as? Int {
            setTime(seconds: seconds)
        }
    }

    @IBAction func startPause(sender: Any)
    {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    @IBAction func resetTimer(sender: Any)
    {
        stopCountdown()
        NotificationManager.shared.cancelTimerDone()
        remainingSeconds = totalSeconds
        lblState.text = "Ready"
        updateControls()
        updateDisplay(animated: true)
    }

    func startTimer()
    {
        if remainingSeconds <= 0 {
            let alert = UIAlertController(title: "No time set", message: "Pick a time or a preset first.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true)
            return
        }

        isRunning = true
        endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(tick), userInfo: nil, repeats: true)

        NotificationManager.shared.scheduleTimerDone(seconds: remainingSeconds, label: currentLabel())

        lblState.text = "Remaining"
        updateControls()
    }

    func pauseTimer()
    {
        if let endDate = endDate {
            remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        }
        stopCountdown()
        NotificationManager.shared.cancelTimerDone()
        lblState.text = "Paused"
        updateControls()
        updateDisplay(animated: false)
    }

    func stopCountdown()
    {
        countdownTimer?.invalidate()
        countdownTimer = nil
        endDate = nil
        isRunning = false
    }

    @objc func tick()
    {
        guard let endDate = endDate else {
            return
        }
        remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        updateDisplay(animated: true)

        if remainingSeconds == 0 {
            timerFinished()
        }
    }

    func timerFinished()
    {
        stopCountdown()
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

    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return component == 0 ? minuteValues.count : secondValues.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if component == 0 {
            return "\(minuteValues[row]) min"
        }
        return "\(secondValues[row]) sec"
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let minutes = minuteValues[pickerView.selectedRow(inComponent: 0)] as! Int
        let seconds = secondValues[pickerView.selectedRow(inComponent: 1)] as! Int
        totalSeconds = minutes * 60 + seconds
        remainingSeconds = totalSeconds
        segPreset.selectedSegmentIndex = 3
        lblState.text = "Ready"
        updateDisplay(animated: true)
    }
}
