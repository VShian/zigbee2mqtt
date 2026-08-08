const tuya = require("zigbee-herdsman-converters/lib/tuya");
const exposes = require("zigbee-herdsman-converters/lib/exposes");
const e = exposes.presets;
const ea = exposes.access;

// Custom converter that returns a specific action name when triggered
const actionConverter = (actionName) => ({
    from: () => actionName,
    to: () => null,
});

const definition = {
    fingerprint: [
        {
            modelID: "TS0601",
            manufacturerName: "_TZE200_me4agkzy",
        },
    ],
    model: "TS0601_4Gang_4Scene",
    vendor: "Tuya",
    description: "Tuya 4-Gang Switch with 4 Scene Buttons",
    fromZigbee: [tuya.fz.datapoints],
    toZigbee: [tuya.tz.datapoints],
    onEvent: tuya.onEventSetTime,
    configure: tuya.configureMagicPacket,

    exposes: [
        tuya.exposes.switch().withEndpoint("l1"),
        tuya.exposes.switch().withEndpoint("l2"),
        tuya.exposes.switch().withEndpoint("l3"),
        tuya.exposes.switch().withEndpoint("l4"),
        e.action(["scene_1", "scene_2", "scene_3", "scene_4"]),
        e.power_on_behavior(["off", "on", "previous"]).withAccess(ea.STATE_SET),
    ],

    meta: {
        tuyaDatapoints: [
            [24, "state_l1", tuya.valueConverter.onOff],
            [25, "state_l2", tuya.valueConverter.onOff],
            [26, "state_l3", tuya.valueConverter.onOff],
            [27, "state_l4", tuya.valueConverter.onOff],
            [5, "action", actionConverter("scene_1")],
            [6, "action", actionConverter("scene_2")],
            [7, "action", actionConverter("scene_3")],
            [8, "action", actionConverter("scene_4")],
            [38, "power_on_behavior", tuya.valueConverter.powerOnBehaviorEnum],
        ],
    },
};

module.exports = definition;
