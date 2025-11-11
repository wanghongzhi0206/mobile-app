//
//  TTSService.swift
//  VocabMaster
//
//  Created by Claude on 2025-11-11.
//

import AVFoundation

class TTSService: ObservableObject {
    static let shared = TTSService()
    private let synthesizer = AVSpeechSynthesizer()

    private init() {}

    func speak(_ text: String, language: String = "en-US") {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = 0.5 // Slightly slower for learning
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0

        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    func isSpeaking() -> Bool {
        return synthesizer.isSpeaking
    }
}
