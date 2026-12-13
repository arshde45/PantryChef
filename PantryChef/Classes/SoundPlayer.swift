//
//  SoundPlayer.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Plays sound files from the app bundle with AVAudioPlayer, with a system sound as a fallback.
//

import UIKit
import AVFoundation
import AudioToolbox

class SoundPlayer: NSObject {

    var audioPlayer : AVAudioPlayer?

    func playSound(named: String, ext: String)
    {
        guard let url = Bundle.main.url(forResource: named, withExtension: ext) else {
            print("Sound file \(named).\(ext) not found")
            AudioServicesPlaySystemSound(1005)
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("Could not play sound: \(error)")
            AudioServicesPlaySystemSound(1005)
        }
    }

    func stopSound()
    {
        audioPlayer?.stop()
    }
}
