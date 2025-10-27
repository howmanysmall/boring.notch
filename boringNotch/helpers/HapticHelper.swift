//
//  HapticHelper.swift
//  boringNotch
//
//  Created for strong haptic feedback support
//

import AppKit

/**
 * Provides strong haptic feedback using multiple AppKit methods.
 *
 * SwiftUI's `.sensoryFeedback` may not work reliably on all MacBook models,
 * especially newer ones. This helper uses multiple AppKit APIs in combination
 * for the strongest possible haptic feedback.
 */
final class HapticHelper {
    public static let shared = HapticHelper()
    
    private let feedbackPerformer: NSHapticFeedbackPerformer
    
    private init() {
        self.feedbackPerformer = NSHapticFeedbackManager.defaultPerformer
    }
    
    /**
     * Performs the strongest possible haptic impact feedback.
     *
     * Combines multiple haptic patterns in rapid succession for maximum strength:
     * 1. Generic pattern (strongest single pattern)
     * 2. Level change pattern
     * 3. NSSound beep (adds audio + tactile on some models)
     */
    public func impact() {
        // Primary strong feedback
        feedbackPerformer.perform(
            .generic,
            performanceTime: .now
        )
        
        // Secondary reinforcement (slight delay for compounding effect)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) { [weak self] in
            self?.feedbackPerformer.perform(
                .levelChange,
                performanceTime: .now
            )
        }
        
        // Tertiary audio+haptic (system beep provides additional tactile on some Macs)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) {
            NSSound.beep()
        }
    }
    
    /**
     * Performs a strong impact without audio beep.
     *
     * Use this for repeated actions where audio would be annoying.
     */
    public func impactSilent() {
        feedbackPerformer.perform(
            .generic,
            performanceTime: .now
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) { [weak self] in
            self?.feedbackPerformer.perform(
                .levelChange,
                performanceTime: .now
            )
        }
    }
    
    /**
     * Performs an alignment haptic feedback (lighter).
     *
     * Useful for subtle UI feedback.
     */
    public func light() {
        feedbackPerformer.perform(
            .alignment,
            performanceTime: .now
        )
    }
    
    /**
     * Performs a level change haptic feedback (medium strength).
     */
    public func medium() {
        feedbackPerformer.perform(
            .levelChange,
            performanceTime: .now
        )
    }
}
