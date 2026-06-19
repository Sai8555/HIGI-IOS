import Foundation
#if os(iOS)
import AudioToolbox
import UIKit
#elseif os(macOS)
import AppKit
#endif

class SoundManager {
    static let shared = SoundManager()
    
    private init() {}
    
    /// Chime played when device charger is plugged in (Siri success sound)
    func playPlugInSound() {
        #if os(iOS)
        // SystemSoundID 1002 is Siri success chime, very pleasant.
        AudioServicesPlaySystemSound(1002)
        #elseif os(macOS)
        // Play native macOS sound "Glass"
        if let sound = NSSound(named: "Glass") {
            sound.play()
        } else {
            NSSound.beep()
        }
        #endif
    }
    
    /// Chime played when battery charge target is reached (Tweet sent bird chirp)
    func playTargetReachedSound() {
        #if os(iOS)
        // SystemSoundID 1016 is Tweet Sent, a pleasant high chirp.
        AudioServicesPlaySystemSound(1016)
        #elseif os(macOS)
        // Play native macOS sound "Blow" or fall back to system beep
        if let sound = NSSound(named: "Blow") {
            sound.play()
        } else {
            NSSound.beep()
        }
        #endif
    }
    
    /// Warning chime played when battery is low and needs plugin (SMS alert reminder)
    func playLowBatterySound() {
        #if os(iOS)
        // SystemSoundID 1011 is SMS warning.
        AudioServicesPlaySystemSound(1011)
        #elseif os(macOS)
        // Play native macOS sound "Basso"
        if let sound = NSSound(named: "Basso") {
            sound.play()
        } else {
            NSSound.beep()
        }
        #endif
    }
}
