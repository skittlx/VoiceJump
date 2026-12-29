#include <Geode/Geode.hpp>

using namespace geode::prelude;

// Initial loader check only. Microphone capture and gameplay input are not
// enabled until the iOS permission and audio-session path is verified.
$on_mod(Loaded) {
    log::info("VoiceJump Geode module loaded.");
}
