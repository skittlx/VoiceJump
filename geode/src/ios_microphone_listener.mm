#include <Geode/Geode.hpp>

#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>

#include "voicejump/ios_microphone_listener.hpp"
#include "voicejump/sound_detector.hpp"

#include <atomic>
#include <chrono>
#include <memory>
#include <vector>

namespace voicejump {

struct IOSMicrophoneListener::Impl {
    AVAudioEngine* engine = nil;
    std::atomic_bool running{false};
    std::shared_ptr<SoundDetector> detector;
};

IOSMicrophoneListener::IOSMicrophoneListener() : m_impl(std::make_unique<Impl>()) {}

IOSMicrophoneListener::~IOSMicrophoneListener() {
    stop();
}

bool IOSMicrophoneListener::start(TriggerCallback on_trigger) {
    if (m_impl->running.exchange(true)) {
        return false;
    }

    // iOS terminates apps that access the microphone without
    // NSMicrophoneUsageDescription in the host app's Info.plist.
    [AVAudioSession.sharedInstance requestRecordPermission:^(BOOL granted) {
        if (!granted || !m_impl->running.load()) {
            m_impl->running = false;
            return;
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            if (!m_impl->running.load()) {
                return;
            }

            NSError* sessionError = nil;
            AVAudioSession* session = AVAudioSession.sharedInstance;
            if (![session setCategory:AVAudioSessionCategoryPlayAndRecord
                          withOptions:AVAudioSessionCategoryOptionMixWithOthers
                                error:&sessionError] ||
                ![session setActive:YES error:&sessionError]) {
                log::error("VoiceJump could not activate the iOS audio session.");
                m_impl->running = false;
                return;
            }

            AVAudioEngine* engine = [[AVAudioEngine alloc] init];
            AVAudioInputNode* input = engine.inputNode;
            AVAudioFormat* format = [input outputFormatForBus:0];
            if (!format || format.channelCount == 0 || !format.sampleRate) {
                log::error("VoiceJump could not get a microphone input format.");
                m_impl->running = false;
                return;
            }

            auto detector = std::make_shared<SoundDetector>();
            m_impl->detector = detector;
            m_impl->engine = engine;

            [input installTapOnBus:0
                        bufferSize:1024
                            format:format
                             block:^(AVAudioPCMBuffer* buffer, AVAudioTime*) {
                if (!m_impl->running.load() || !buffer.floatChannelData) {
                    return;
                }

                const auto frames = static_cast<std::size_t>(buffer.frameLength);
                const auto channels = static_cast<std::size_t>(buffer.format.channelCount);
                if (frames == 0 || channels == 0) {
                    return;
                }

                // Average channels to mono before applying the shared RMS detector.
                std::vector<float> mono(frames, 0.0F);
                for (std::size_t channel = 0; channel < channels; ++channel) {
                    const float* samples = buffer.floatChannelData[channel];
                    for (std::size_t i = 0; i < frames; ++i) {
                        mono[i] += samples[i] / static_cast<float>(channels);
                    }
                }

                if (detector->process(
                        mono.data(), mono.size(),
                        std::chrono::steady_clock::now())) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (m_impl->running.load() && on_trigger) {
                            on_trigger();
                        }
                    });
                }
            }];

            NSError* startError = nil;
            if (![engine startAndReturnError:&startError]) {
                log::error("VoiceJump could not start microphone capture.");
                [input removeTapOnBus:0];
                m_impl->engine = nil;
                m_impl->detector.reset();
                m_impl->running = false;
                return;
            }
            log::info("VoiceJump microphone listener started.");
        });
    }];

    return true;
}

void IOSMicrophoneListener::stop() {
    if (!m_impl || !m_impl->running.exchange(false)) {
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        AVAudioEngine* engine = m_impl->engine;
        if (engine) {
            [engine.inputNode removeTapOnBus:0];
            [engine stop];
            m_impl->engine = nil;
        }
        m_impl->detector.reset();
    });
}

bool IOSMicrophoneListener::isRunning() const {
    return m_impl && m_impl->running.load();
}

} // namespace voicejump
