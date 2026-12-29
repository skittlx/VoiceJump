#include <Geode/Geode.hpp>
#include <Geode/modify/PlayLayer.hpp>

#include "voicejump/ios_microphone_listener.hpp"

using namespace geode::prelude;

namespace {
voicejump::IOSMicrophoneListener g_microphone;
}

class $modify(VoiceJumpPlayLayer, PlayLayer) {
    bool init(GJGameLevel* level, bool useReplay, bool dontCreateObjects) {
        if (!PlayLayer::init(level, useReplay, dontCreateObjects)) {
            return false;
        }

        // The listener invokes this callback on the main queue. Keep the
        // game input call on that queue and only trigger during active play.
        g_microphone.start([] {
            auto* layer = PlayLayer::get();
            if (!layer || layer->m_isPaused || !layer->m_player1) {
                return;
            }

            layer->m_player1->pushButton(PlayerButton::Jump);
            layer->m_player1->releaseButton(PlayerButton::Jump);
        });

        return true;
    }

    void onExit() {
        g_microphone.stop();
        PlayLayer::onExit();
    }
};
