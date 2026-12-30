import Testing
@testable import LangurCore

@Test func layoutsGetPosesInOrderAndTheRestStayResting() {
    var slots = PoseSlots()
    slots.update(layouts: ["abc", "ru", "uk", "de", "fr"], poseCount: 4)
    #expect(slots.slots == ["abc": 0, "ru": 1, "uk": 2, "de": 3])
}

@Test func existingPosesSurviveLayoutChanges() {
    var slots = PoseSlots(slots: ["abc": 0, "ru": 1, "uk": 2])
    slots.update(layouts: ["de", "abc", "uk"], poseCount: 4)
    #expect(slots.slots == ["abc": 0, "uk": 2, "de": 1])
    // Another character has fewer poses.
    slots.update(layouts: ["de", "abc", "uk"], poseCount: 2)
    #expect(slots.slots == ["abc": 0, "de": 1])
}

@Test func choosingTakenPoseSwapsLayouts() {
    var slots = PoseSlots(slots: ["abc": 0, "ru": 1])
    slots.assign(1, to: "abc")
    #expect(slots.slots == ["abc": 1, "ru": 0])
    slots.assign(nil, to: "abc")
    #expect(slots.slots == ["ru": 0])
    slots.update(layouts: ["abc", "ru"], poseCount: 4, resting: ["abc"])
    #expect(slots.slots == ["ru": 0])
}
