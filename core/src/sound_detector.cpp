#include "voicejump/sound_detector.hpp"

#include <algorithm>
#include <cmath>

namespace voicejump {

SoundDetector::SoundDetector() : SoundDetector(Settings{}) {}

SoundDetector::SoundDetector(Settings settings) : settings_(settings) {
    settings_.threshold = std::clamp(settings_.threshold, 0.0F, 1.0F);
    if (settings_.cooldown.count() < 0) {
        settings_.cooldown = std::chrono::milliseconds{0};
    }
}

bool SoundDetector::process(const float* samples,
                            std::size_t count,
                            std::chrono::steady_clock::time_point now) {
    if (samples == nullptr || count == 0) {
        return false;
    }

    double sum_of_squares = 0.0;
    for (std::size_t i = 0; i < count; ++i) {
        const double sample = std::clamp(
            static_cast<double>(samples[i]), -1.0, 1.0);
        sum_of_squares += sample * sample;
    }

    const double rms = std::sqrt(sum_of_squares / count);
    if (rms <= settings_.threshold) {
        above_threshold_ = false;
        return false;
    }

    // Trigger only on a fresh transition from quiet to sound. This prevents
    // sustained speech from generating a jump on every audio buffer.
    if (above_threshold_) {
        return false;
    }
    above_threshold_ = true;

    if (has_triggered_ && now - last_trigger_ < settings_.cooldown) {
        return false;
    }

    last_trigger_ = now;
    has_triggered_ = true;
    return true;
}

void SoundDetector::reset() {
    last_trigger_ = {};
    has_triggered_ = false;
    above_threshold_ = false;
}

} // namespace voicejump
