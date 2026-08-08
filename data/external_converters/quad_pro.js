const exposes = require("zigbee-herdsman-converters/lib/exposes");
const tuya = require("zigbee-herdsman-converters/lib/tuya");

const e = exposes.presets;
const ea = exposes.access;

const definition = {
    fingerprint: [{modelID: "TS0601", manufacturerName: "_TZE284_ea4p6fo2"}],
    model: "Tuya_Keypad_LCD_Corrected",
    vendor: "Tuya",
    description: "4-gang switch with scenes and LCD",

    extend: [
        tuya.modernExtend.tuyaWeatherForecast({
            includeCurrentWeather: true,
            numberOfForecastDays: 3,
            correctForNegativeValues: false,
            weatherConditionMap: tuya.M8ProTuyaWeatherCondition,
        }),
        tuya.modernExtend.tuyaBase({
            dp: true,
            timeStart: "2000",
            forceTimeUpdates: true,
            queryOnConfigure: true,
        }),
    ],

    exposes: [
        e.switch().withEndpoint("l1"),
        e.switch().withEndpoint("l2"),
        e.switch().withEndpoint("l3"),
        e.switch().withEndpoint("l4"),
        e.action(["scene_1", "scene_2", "scene_3", "scene_4"]),
        e.power_on_behavior(["off", "on", "previous"]).withAccess(ea.STATE_SET),
        e.binary("show_weather", ea.STATE_SET, "ON", "OFF").withDescription("Show time and weather on the display"),
        e.enum("show_screen", ea.STATE_SET, ["motion", "on_press", "on"]).withDescription("Screen display mode"),
        e.binary("backlight", ea.STATE_SET, "ON", "OFF").withDescription("Button backlights"),
        e.temperature(),
        e
            .numeric("temperature_1", ea.STATE_SET)
            .withValueMin(-65)
            .withValueMax(99)
            .withValueStep(0.1)
            .withUnit("°C")
            .withDescription("Weather temperature"),
        e.enum("condition_1", ea.STATE_SET, Object.keys(tuya.M8ProTuyaWeatherCondition)).withDescription("Weather condition"),
    ],

    endpoint: () => ({l1: 1, l2: 1, l3: 1, l4: 1}),

    meta: {
        multiEndpoint: true,
        disableDefaultResponse: true,
        tuyaDatapoints: [
            [24, "state_l1", tuya.valueConverter.onOff],
            [25, "state_l2", tuya.valueConverter.onOff],
            [26, "state_l3", tuya.valueConverter.onOff],
            [27, "state_l4", tuya.valueConverter.onOff],
            [9, "action", tuya.valueConverter.static("scene_1")],
            [10, "action", tuya.valueConverter.static("scene_2")],
            [11, "action", tuya.valueConverter.static("scene_3")],
            [12, "action", tuya.valueConverter.static("scene_4")],
            [36, "show_weather", tuya.valueConverter.onOff],
            [
                37,
                "show_screen",
                tuya.valueConverterBasic.lookup({
                    motion: tuya.enum(0),
                    on_press: tuya.enum(1),
                    on: tuya.enum(2),
                }),
            ],
            [38, "power_on_behavior", tuya.valueConverter.powerOnBehaviorEnum],
            [101, "backlight", tuya.valueConverter.onOff],
            [105, "temperature", tuya.valueConverter.divideBy10],
            [102, null, tuya.valueConverter.raw],
            [103, null, tuya.valueConverter.raw],
            [107, null, tuya.valueConverter.raw],
            [108, null, tuya.valueConverter.raw],
            [109, null, tuya.valueConverter.raw],
            [120, null, tuya.valueConverter.raw],
            [121, null, tuya.valueConverter.raw],
            [122, null, tuya.valueConverter.raw],
            [123, null, tuya.valueConverter.raw],
            [124, null, tuya.valueConverter.raw],
            [125, null, tuya.valueConverter.raw],
            [126, null, tuya.valueConverter.raw],
            [127, null, tuya.valueConverter.raw],
        ],
    },
};

module.exports = definition;
