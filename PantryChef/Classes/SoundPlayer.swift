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

    /// The current player. Kept as a field because a local player stops as soon as the method ends.
    var audioPlayer : AVAudioPlayer?

    /// Plays a sound file from the app bundle, e.g. playSound(named: "timer_done", ext: "aiff").
    func playSound(named: String, ext: String)
    {
        // If the file isn't in the bundle, still give the user a sound.
        guard let url = Bundle.main.url(forResource: named, withExtension: ext) else {
            print("Sound file \(named).\(ext) not found")
            AudioServicesPlaySystemSound(1005)
            return
        }

        do {
            // Playback category means the sound plays even with the silent switch on.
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

    /// Stops the sound if one is playing.
    func stopSound()
    {
        audioPlayer?.stop()
    }
}
