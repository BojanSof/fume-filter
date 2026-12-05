#pragma once

#include <stdint.h>

namespace fume_filter::board {
inline constexpr uint32_t cpu_hz = 8000000UL;

inline constexpr uint8_t reset_pin = 5;
inline constexpr uint8_t fan_adc_pin = 3;
inline constexpr uint8_t fan_pwm_pin = 4;
inline constexpr uint8_t led_pwm_pin = 0;
inline constexpr uint8_t isp_mosi_pin = led_pwm_pin;
inline constexpr uint8_t isp_miso_pin = 1;
inline constexpr uint8_t led_adc_pin = 2;
inline constexpr uint8_t isp_sck_pin = led_adc_pin;
inline constexpr uint8_t fan_adc_channel = 3;
inline constexpr uint8_t led_adc_channel = 1;
inline constexpr uint8_t output_mask = (1U << fan_pwm_pin) | (1U << led_pwm_pin);

inline constexpr uint16_t fan_pwm_hz = 25000;
inline constexpr uint8_t fan_prescaler = 2;
inline constexpr uint16_t fan_period = cpu_hz / (fan_prescaler * fan_pwm_hz * 1UL);
inline constexpr uint8_t fan_top = fan_period - 1;
inline constexpr uint8_t led_prescaler = 8;
inline constexpr uint16_t led_period = 256;
inline constexpr uint8_t adc_prescaler = 64;
inline constexpr uint16_t tick_us = 1000000UL * led_prescaler * led_period / cpu_hz;

static_assert(cpu_hz == 1UL * fan_prescaler * fan_period * fan_pwm_hz);
static_assert(fan_period > 2 && fan_period <= 256);
static_assert(cpu_hz / adc_prescaler == 125000);
}
