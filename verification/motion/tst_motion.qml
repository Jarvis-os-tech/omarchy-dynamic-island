import QtQuick
import QtTest
import "../../plugin/views"

TestCase {
    name: "IslandMotion"
    when: windowShown
    width: 600
    height: 420

    IslandMotion { id: morph }
    Item {
        width: 440; height: 380
        ViewSlot { id: slot; width: 404; height: 186 }
    }

    function init() {
        morph.reducedMotion = true;
        morph.targetWidth = 126;
        morph.targetHeight = 32;
        morph.targetRadius = 16;
        morph.pressed = false;
        morph.hovered = false;
        morph.expanded = false;
        morph.reducedMotion = false;
        slot.reducedMotion = true;
        slot.active = false;
        slot.reducedMotion = false;
    }

    function test_interrupted_expansion_settles_at_latest_target() {
        morph.targetWidth = 404;
        morph.targetHeight = 186;
        morph.targetRadius = 42;
        wait(80);
        morph.targetWidth = 236;
        morph.targetHeight = 32;
        morph.targetRadius = 16;
        tryVerify(function() { return Math.abs(morph.w - 236) < 0.5 && Math.abs(morph.h - 32) < 0.5 }, 3500);
        verify(morph.w >= 0 && morph.h >= 0);
    }

    function test_press_and_release_restore_geometry() {
        morph.pressed = true;
        tryVerify(function() { return morph.w < 125 && morph.h < 31.5 }, 1500);
        morph.pressed = false;
        tryVerify(function() { return Math.abs(morph.w - 126) < 0.5 && Math.abs(morph.h - 32) < 0.5 }, 3500);
    }

    function test_reduced_motion_skips_springs_and_reveal() {
        morph.reducedMotion = true;
        morph.targetWidth = 440;
        morph.targetHeight = 380;
        compare(morph.w, 440);
        compare(morph.h, 380);
        slot.reducedMotion = true;
        slot.active = true;
        compare(slot.opacity, 1);
        compare(slot.scale, 1);
    }

    function test_rapid_view_switches_leave_no_ghost_content() {
        slot.active = true;
        wait(45);
        slot.active = false;
        wait(25);
        slot.active = true;
        tryCompare(slot, "opacity", 1, 1500);
        tryCompare(slot, "scale", 1, 1500);
        verify(slot.enabled);
        slot.active = false;
        tryCompare(slot, "visible", false, 1000);
        verify(!slot.enabled);
    }
}
