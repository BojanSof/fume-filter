#include "fume_filter/control.hpp"

#include <cassert>
#include <initializer_list>

using namespace fume_filter;

void test_mapping()
{
    assert(position(0, Direction::normal) == 0);
    assert(position(1023, Direction::normal) == 1024);
    assert(position(512, Direction::normal) == 513);
    assert(position(config::endpoint_margin, Direction::normal) == 0);
    assert(position(1023 - config::endpoint_margin, Direction::normal) == 1024);
    uint16_t previous_pos = 0;
    uint16_t previous_fan = 0;
    uint16_t previous_stop = 0;
    uint16_t previous_linear = 0;
    uint16_t previous_quadratic = 0;
    for (uint16_t adc = 0; adc <= 1023; ++adc) {
        const auto pos = position(adc, Direction::normal);
        assert(pos >= previous_pos && pos <= position_max);
        assert(pos == position(1023 - adc, Direction::reversed));

        const auto fan = fan_command(pos, false);
        const auto stop = fan_command(pos, true);
        const auto linear = led_command(pos, BrightnessCurve::linear);
        const auto quadratic = led_command(pos, BrightnessCurve::quadratic);
        assert(fan >= previous_fan && fan >= 48 && fan <= 160);
        assert(stop >= previous_stop && (pos == 0 ? stop == 0 : stop == fan));
        assert(fan_compare(fan) <= fan_compare(previous_fan));
        assert(linear >= previous_linear && linear <= 256);
        assert(quadratic >= previous_quadratic && quadratic <= linear);

        previous_pos = pos;
        previous_fan = fan;
        previous_stop = stop;
        previous_linear = linear;
        previous_quadratic = quadratic;
    }
    assert(fan_command(0, false) == 48);
    assert(fan_command(1024, false) == 160);
    assert(fan_compare(0) == 159);
    assert(fan_compare(48) == 112);
    assert(fan_compare(80) == 80);
    assert(fan_compare(120) == 40);
    assert(fan_compare(159) == 1);
    assert(fan_compare(160) == 0);
    for (const auto curve : {BrightnessCurve::linear, BrightnessCurve::quadratic}) {
        assert(led_command(0, curve) == 0);
        assert(led_command(1024, curve) == 256);
    }
    assert(led_command(512, BrightnessCurve::linear) == 128);
    assert(led_command(512, BrightnessCurve::quadratic) == 64);
    assert(led_compare(1) == 0 && led_compare(255) == 254);
}

void test_filter()
{
    Potentiometer pot;
    assert(pot.update(512) == 512);
    for (int i = 0; i < 100; ++i) {
        assert(pot.update(514) == 512);
    }
    uint16_t value = pot.update(515);
    for (int i = 0; i < 100; ++i) {
        value = pot.update(515);
    }
    assert(value == 515);

    for (const uint16_t rail : {0, 1023, 0}) {
        for (int i = 0; i < 100; ++i) {
            value = pot.update(rail);
        }
        assert(position(value, Direction::normal) == (rail == 0 ? 0 : 1024));
    }

    Potentiometer low;
    assert(low.update(config::endpoint_margin + 1) == config::endpoint_margin + 1);
    for (int i = 0; i < 20; ++i) {
        value = low.update(config::endpoint_margin);
    }
    assert(value == config::endpoint_margin);
}

void test_startup_and_time()
{
    static_assert(ticks_for_ms(10) == 40);
    static_assert(ticks_for_ms(1000) == 3907);
    assert(!elapsed(2, 65534, 5));
    assert(elapsed(3, 65534, 5));
    constexpr uint16_t start = 65520;
    constexpr uint16_t end = static_cast<uint16_t>(start + ticks_for_ms(1000));
    FanController fan(start);
    assert(fan.update(0, start) == 160);
    assert(fan.update(0, end - 1) == 160);
    assert(fan.update(0, end) == 48);
    assert(fan.update(0, start) == 48); // Startup stays complete after rollover.
}

int main()
{
    test_mapping();
    test_filter();
    test_startup_and_time();
}
