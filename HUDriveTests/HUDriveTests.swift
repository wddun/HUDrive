//
//  HUDriveTests.swift
//  HUDriveTests
//
//  Created by William Dunning on 2/24/26.
//

import Testing
import Foundation
@testable import HUDrive

/// Pure display logic in NavigationManager: what the HUD shows for distances, times
/// and maneuvers. No route, location permission or network is needed.
@MainActor
struct NavigationManagerFormattingTests {

    private func makeManager() -> NavigationManager {
        NavigationManager(locationManager: LocationManager(), voiceGuidance: VoiceGuidanceService())
    }

    // MARK: Remaining distance

    @Test(arguments: [
        (0.0, "0 ft"),
        (100.0, "328 ft"),
        (159.0, "521 ft"),
        (160.0, "0.1 mi"),
        (1609.34, "1.0 mi"),
        (8046.7, "5.0 mi"),
        (16100.0, "10 mi"),
        (80467.0, "50 mi"),
    ])
    func remainingDistance(meters: Double, expected: String) {
        let nav = makeManager()
        nav.remainingDistance = meters
        #expect(nav.formattedRemainingDistance == expected)
    }

    // MARK: Remaining time

    @Test(arguments: [
        (0.0, "0 min"),
        (30.0, "0 min"),
        (600.0, "10 min"),
        (3540.0, "59 min"),
        (3600.0, "1h 0m"),
        (5400.0, "1h 30m"),
        (9000.0, "2h 30m"),
    ])
    func remainingTime(seconds: Double, expected: String) {
        let nav = makeManager()
        nav.remainingTime = seconds
        #expect(nav.formattedRemainingTime == expected)
    }

    // MARK: Distance to next maneuver

    @Test(arguments: [
        (0.0, "50 ft"),       // never below 50 ft
        (30.0, "100 ft"),     // rounds to nearest 50 ft
        (100.0, "350 ft"),
        (159.0, "500 ft"),
        (804.67, "0.5 mi"),
        (1609.34, "1.0 mi"),
        (20000.0, "12 mi"),
    ])
    func distanceToManeuver(meters: Double, expected: String) {
        let nav = makeManager()
        nav.distanceToNextManeuver = meters
        #expect(nav.formattedDistanceToManeuver == expected)
    }

    // MARK: ETA

    @Test func etaPlaceholderWhenNoRoute() {
        #expect(makeManager().formattedETA == "--:--")
    }

    @Test func etaIsTwelveHourClock() {
        let nav = makeManager()
        var parts = DateComponents()
        parts.year = 2026; parts.month = 6; parts.day = 1; parts.hour = 14; parts.minute = 5
        nav.eta = Calendar.current.date(from: parts)
        #expect(nav.formattedETA.hasPrefix("2:05"))
        #expect(nav.formattedETA.uppercased().contains("PM"))
    }

    // MARK: Step bookkeeping with no route

    @Test func noStepsMeansNoCurrentOrNextStep() {
        let nav = makeManager()
        #expect(nav.currentStep == nil)
        #expect(nav.nextStep == nil)
        #expect(nav.currentManeuverIcon == "arrow.up")
        #expect(nav.isNavigating == false)
    }

    // MARK: Maneuver icons

    @Test(arguments: [
        ("Turn left onto Main St", "arrow.turn.up.left"),
        ("Turn right onto Main St", "arrow.turn.up.right"),
        ("Bear slight left", "arrow.up.left"),
        ("Bear slight right", "arrow.up.right"),
        ("Make a sharp right", "arrow.turn.down.right"),
        ("Make a sharp left", "arrow.turn.down.left"),
        ("Make a U-turn", "arrow.uturn.left"),
        ("Turn right to make a U-turn", "arrow.uturn.right"),
        ("Merge onto I-40 East", "arrow.merge"),
        ("Take the ramp toward Raleigh", "arrow.up.right"),
        ("Arrive at your destination", "mappin.circle.fill"),
        ("Enter the roundabout", "arrow.triangle.turn.up.right.circle"),
        ("Continue straight", "arrow.up"),
        ("", "arrow.up"),
    ])
    func maneuverIcon(instruction: String, expected: String) {
        #expect(makeManager().iconForInstruction(instruction) == expected)
    }

    @Test func maneuverIconIsCaseInsensitive() {
        #expect(makeManager().iconForInstruction("TURN LEFT") == "arrow.turn.up.left")
    }
}
