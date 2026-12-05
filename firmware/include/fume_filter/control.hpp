#pragma once

#include "fume_filter/board.hpp"

namespace fume_filter {
enum class Direction : uint8_t { normal, reversed };
enum class BrightnessCurve : uint8_t { linear, quadratic };

namespace config {
inline constexpr Direction fan_direction = Direction::normal;
inline constexpr Direction led_direction = Direction::normal;
inline constexpr BrightnessCurve led_curve = BrightnessCurve::quadratic;
inline constexpr bool fan_can_stop = false;
inline constexpr uint8_t fan_min_percent = 30;
inline constexpr uint8_t fan_max_percent = 100;
inline constexpr uint16_t sample_ms = 10;
inline constexpr uint16_t startup_ms = 1000;
inline constexpr uint8_t endpoint_margin = 8;
inline constexpr uint8_t deadband = 3;
inline constexpr uint8_t filter_shift = 3; // EMA weight of 1/8

static_assert(fan_min_percent > 0 && fan_min_percent <= fan_max_percent);
static_assert(fan_max_percent <= 100);
static_assert(filter_shift > 0 && filter_shift <= 5);
static_assert(deadband > 0 && deadband <= endpoint_margin);
static_assert(sample_ms > 0 && startup_ms <= 16000);
}

inline constexpr uint16_t adc_max = 1023;
inline constexpr uint16_t position_max = 1024;

constexpr uint16_t position(uint16_t adc, Direction direction)
{
    if (direction == Direction::reversed) {
        adc = adc_max - adc;
    }
    if (adc <= config::endpoint_margin) {
        return 0;
    }
    if (adc >= adc_max - config::endpoint_margin) {
        return position_max;
    }
    constexpr uint16_t span = adc_max - 2 * config::endpoint_margin;
    return static_cast<uint16_t>(
        ((adc - config::endpoint_margin) * 1024UL + span / 2) / span);
}

class Potentiometer {
public:
    uint16_t update(uint16_t sample)
    {
        // Store the EMA in fractional ADC counts. Round each nonzero
        // correction away from zero so even a one-count step converges.
        constexpr uint16_t scale = 1U << config::filter_shift;
        const uint16_t target = sample * scale;
        if (accepted_ == uninitialized) {
            filtered_ = target;
            accepted_ = sample;
        } else if (target > filtered_) {
            filtered_ += (target - filtered_ + scale - 1) >> config::filter_shift;
        } else {
            filtered_ -= (filtered_ - target + scale - 1) >> config::filter_shift;
        }

        const uint16_t value = (filtered_ + scale / 2) >> config::filter_shift;
        const uint16_t change = value > accepted_ ? value - accepted_ : accepted_ - value;
        if (change >= config::deadband ||
            (value <= config::endpoint_margin && accepted_ > config::endpoint_margin) ||
            (value >= adc_max - config::endpoint_margin &&
             accepted_ < adc_max - config::endpoint_margin)) {
            accepted_ = value;
        }
        return accepted_;
    }

private:
    static constexpr uint16_t uninitialized = 0xffff;
    uint16_t filtered_ = 0;
    uint16_t accepted_ = uninitialized;
};

constexpr uint16_t ticks_for_ms(uint16_t ms)
{
    return static_cast<uint16_t>((ms * 1000UL + board::tick_us - 1) / board::tick_us);
}

constexpr bool elapsed(uint16_t now, uint16_t start, uint16_t interval)
{
    return static_cast<uint16_t>(now - start) >= interval;
}

// Commands measure the fan connector's high time in Timer1 clocks.
constexpr uint16_t fan_command(uint16_t pos, bool can_stop)
{
    if (can_stop && pos == 0) {
        return 0;
    }
    constexpr uint16_t minimum = (board::fan_period * config::fan_min_percent + 99) / 100;
    constexpr uint16_t maximum = board::fan_period * config::fan_max_percent / 100;
    static_assert(minimum <= maximum, "Configured fan range has no representable duty");
    return minimum + (((maximum - minimum) * static_cast<uint32_t>(pos) + 512) >> 10);
}

constexpr uint8_t fan_compare(uint16_t command)
{
    const uint16_t gate_high = board::fan_period - command;
    // Timer1 non-inverting PWM gives static LOW at zero and HIGH at TOP.
    return gate_high >= board::fan_top ? board::fan_top : static_cast<uint8_t>(gate_high);
}

class FanController {
public:
    explicit FanController(uint16_t start) : start_(start) {}

    uint16_t update(uint16_t pos, uint16_t now)
    {
        if (starting_) {
            if (!elapsed(now, start_, ticks_for_ms(config::startup_ms))) {
                return board::fan_period;
            }
            starting_ = false;
        }
        return fan_command(pos, config::fan_can_stop);
    }

private:
    uint16_t start_;
    bool starting_ = true;
};

constexpr uint16_t led_command(uint16_t pos, BrightnessCurve curve)
{
    if (curve == BrightnessCurve::linear) {
        return (pos + 2) >> 2;
    }
    return static_cast<uint16_t>((static_cast<uint32_t>(pos) * pos + 2048) >> 12);
}

// LED interior commands measure high clocks, including the BOTTOM clock.
constexpr uint8_t led_compare(uint16_t command)
{
    return static_cast<uint8_t>(command - 1);
}
}
