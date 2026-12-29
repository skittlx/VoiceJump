#pragma once

#include <chrono>
#include <cstddef>

namespace voicejump {

// Detects loud-enough microphone input. The platform layer is responsible for
// obtaining samples and passing them here; this class never opens a microphone.
class SoundDetector {
public:
    struct Settings {
        float threshold = 0.08F; // RMS amplitude, expected range 0.0 to 1.0
        std::chrono::milliseconds cooldown{0};
    };

    SoundDetector();
    explicit SoundDetector(Settings settings);

    // Returns true once when audio rises above the configured threshold.
    // A new trigger requires the level to fall back below threshold first.
    // Pass a monotonic timestamp from the caller for optional cooldown handling.
    bool process(const float* samples,
                 std::size_t count,
                 std::chrono::steady_clock::time_point now);

    void reset();

private:
    Settings settings_;
    std::chrono::steady_clock::time_point last_trigger_{};
    bool has_triggered_ = false;
    bool above_threshold_ = false;
};

} // namespace voicejump
