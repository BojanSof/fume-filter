#include "fume_filter/control.hpp"

#include <avr/interrupt.h>
#include <avr/io.h>
#include <avr/power.h>
#include <avr/wdt.h>
#include <util/atomic.h>

namespace {
using namespace fume_filter;

static_assert(F_CPU == board::cpu_hz);
static_assert(board::fan_prescaler == 2 && board::led_prescaler == 8);
static_assert(board::adc_prescaler == 64);

volatile uint16_t overflows;

uint16_t ticks()
{
    uint16_t snapshot;
    ATOMIC_BLOCK(ATOMIC_RESTORESTATE) {
        snapshot = overflows;
    }
    return snapshot;
}

class Adc {
public:
    static void init()
    {
        static_assert(board::fan_adc_channel == 3 && board::led_adc_channel == 1);
        DIDR0 = _BV(ADC3D) | _BV(ADC1D);
        ADCSRA = settings;
    }

    static bool read(uint8_t channel, uint16_t& result)
    {
        ADMUX = channel; // VCC reference, right-adjusted result
        // Discard the first conversion on each MUX selection.
        if (!convert() || !convert()) {
            return false;
        }
        result = ADC;
        return true;
    }

private:
    static constexpr uint8_t settings = _BV(ADEN) | _BV(ADPS2) | _BV(ADPS1);

    static bool convert()
    {
        ADCSRA = settings | _BV(ADSC);
        // The first conversion can take 25 ADC clocks (200 us).
        // Even one CPU cycle per iteration gives this loop 250 us.
        for (uint16_t remaining = 2000; remaining != 0; --remaining) {
            if ((ADCSRA & _BV(ADSC)) == 0) {
                return true;
            }
        }
        return false;
    }
};

class Pwm {
public:
    static void init()
    {
        PORTB = 0; // Preload both gates LOW and keep pull-ups disabled.
        DDRB = board::output_mask;
        PLLCSR = 0; // Synchronous Timer1 clock; PLL unused.
        OCR1C = board::fan_top;
        OCR1B = 0;
        GTCCR = _BV(PWM1B) | _BV(COM1B1);
        TCCR1 = _BV(CS11); // Channel A disconnected; CK/2.
        TCCR0A = led_mode;
        TCCR0B = _BV(CS01); // Fast PWM, fixed TOP=255, CK/8.
        TIFR = _BV(TOV0);
        TIMSK = _BV(TOIE0);
    }

    static void fan(uint16_t logical_command)
    {
        OCR1B = fan_compare(logical_command);
    }

    void led(uint16_t command)
    {
        if (command == 0 || command == board::led_period) {
            // Preload the latch before returning the pin to GPIO control.
            if (command == 0) {
                PORTB = PORTB & ~_BV(board::led_pwm_pin);
            } else {
                PORTB = PORTB | _BV(board::led_pwm_pin);
            }
            TCCR0A = led_mode;
            led_pending_ = false;
            return;
        }

        OCR0A = led_compare(command);
        if ((TCCR0A & _BV(COM0A1)) == 0) {
            // Keep the GPIO level until the new buffered compare value has
            // reached BOTTOM. Two overflow ticks cover either side of TOP.
            led_queued_at_ = ticks();
            led_pending_ = true;
        }
    }

    void service_led(uint16_t now)
    {
        if (led_pending_ && elapsed(now, led_queued_at_, 2)) {
            TCCR0A = led_mode | _BV(COM0A1);
            led_pending_ = false;
        }
    }

private:
    uint16_t led_queued_at_ = 0;
    bool led_pending_ = false;
    static constexpr uint8_t led_mode = _BV(WGM01) | _BV(WGM00);
};
}

ISR(TIMER0_OVF_vect)
{
    overflows = static_cast<uint16_t>(overflows + 1);
}

int main()
{
    clock_prescale_set(clock_div_1);
    Pwm pwm;
    pwm.init();
    Adc::init();
    sei();

    const uint16_t start = ticks();
    FanController fan(start);
    Potentiometer fan_knob;
    Potentiometer led_knob;
    constexpr uint16_t interval = ticks_for_ms(config::sample_ms);
    uint16_t last_sample = static_cast<uint16_t>(start - interval);
    wdt_enable(WDTO_120MS);

    for (;;) {
        const uint16_t now = ticks();
        pwm.service_led(now);
        if (!elapsed(now, last_sample, interval)) {
            continue;
        }
        last_sample = now;

        uint16_t fan_adc;
        uint16_t led_adc;
        if (!Adc::read(board::fan_adc_channel, fan_adc) ||
            !Adc::read(board::led_adc_channel, led_adc)) {
            pwm.fan(board::fan_period);
            pwm.led(0);
            // Leave outputs safe until the watchdog restarts the application.
            for (;;) {}
        }

        const uint16_t fan_pos = position(fan_knob.update(fan_adc), config::fan_direction);
        const uint16_t led_pos = position(led_knob.update(led_adc), config::led_direction);
        pwm.fan(fan.update(fan_pos, now));
        pwm.led(led_command(led_pos, config::led_curve));
        wdt_reset();
    }
}
