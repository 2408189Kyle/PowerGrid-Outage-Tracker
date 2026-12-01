"use strict";

require("dotenv").config();
const mqtt = require("mqtt");

const url = process.env.MQTT_URL || "mqtt://127.0.0.1:1883";
const prefix = (process.env.MQTT_TOPIC_PREFIX || "powergrid/nodes").replace(/^\/+|\/+$/g, "");
const nodes = [
    "N-POBLACION",
    "N-ALANGILAN",
    "N-PALLOCAN-WEST",
    "N-KUMINTANG-IBABA",
    "N-BOLBOK",
    "N-STA-RITA-KARSADA"
];

let seq = 0;
const client = mqtt.connect(url, { reconnectPeriod: 2000, connectTimeout: 10000 });

client.on("connect", () => {
    console.log(`Publishing simulated MQTT heartbeats to ${url}`);
    publish();
    setInterval(publish, 3000).unref();
});

client.on("error", (error) => {
    console.error(`MQTT publisher error: ${error.message}`);
});

function publish() {
    seq += 1;
    for (const node of nodes) {
        const payload = JSON.stringify({
            seq,
            latency_ms: 12 + Math.floor(Math.random() * 18),
            packet_loss_pct: Math.random() < 0.15 ? 1 : 0
        });
        client.publish(`${prefix}/${node}/heartbeat`, payload, { qos: 1 });
    }
}
