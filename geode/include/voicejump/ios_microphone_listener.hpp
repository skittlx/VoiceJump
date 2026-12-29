#pragma once

#include <functional>
#include <memory>

namespace voicejump {

// iOS-only microphone adapter. The callback is delivered on the main queue.
// The host app must contain NSMicrophoneUsageDescription before start() is used.
class IOSMicrophoneListener {
public:
    using TriggerCallback = std::function<void()>;

    IOSMicrophoneListener();
    ~IOSMicrophoneListener();

    IOSMicrophoneListener(IOSMicrophoneListener const&) = delete;
    IOSMicrophoneListener& operator=(IOSMicrophoneListener const&) = delete;

    // Requests microphone permission if needed, then begins listening.
    // Returns false immediately if the listener is already running.
    bool start(TriggerCallback on_trigger);
    void stop();
    bool isRunning() const;

private:
    struct Impl;
    std::unique_ptr<Impl> m_impl;
};

} // namespace voicejump
