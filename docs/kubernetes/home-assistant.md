# Home Assistant

Source: [`kubernetes/home/home-assistant/`](https://github.com/davydehaas98/homelab/tree/main/kubernetes/home/home-assistant)

Home automation at <https://home-assistant.davydehaas.dev>. Zigbee devices reach it through Zigbee2MQTT and Mosquitto.

The automations and scripts in `config/`. What is made in the editors of Home Assistant is not in git and not listed
here, see `config/integrations/ui.yaml`.

A sidecar writes `config/` to the volume after a sync, but Home Assistant only applies it after a reload of the YAML
(Developer tools, YAML) or a restart of the pod.

## Lights (`config/automations/lights`)

| Automation         | When                                                   | Does                                                        |
| ------------------ | ------------------------------------------------------ | ----------------------------------------------------------- |
| Coming home        | Arriving home, from 1 hour before sunset until sunrise | Bedroom, kitchen and Go 50% warm, Iris 50% red, hallway 20% |
| Leaving home       | Leaving home                                           | All lights on the ground floor off                          |
| Toilet occupied    | Motion in the toilet                                   | Toilet light on, 50%                                        |
| Toilet free        | No motion for 15 minutes                               | Toilet light off                                            |
| Toilet light level | Toilet light on or changed, as after the wall switch   | Back to 50%                                                 |

## Alerts (`config/automations/alerts`)

Push notifications to the phone.

| Automation           | When                                                                                                          | Notification               |
| -------------------- | ------------------------------------------------------------------------------------------------------------- | -------------------------- |
| Water leak           | The water meter detects a leak                                                                                | Critical, sounds on silent |
| Water running        | Water flows for an hour without a break                                                                       | Time-sensitive             |
| Backup failed        | The automatic backup fails, not on the replay after a restart                                                 | Normal                     |
| Backup late          | At 12:00, no successful backup for 26 hours                                                                   | Normal                     |
| Ventilate            | PM2.5 above 50 µg/m³ for 15 minutes, VOC index above 350 for 30 minutes, or humidity above 70% for 30 minutes | Normal                     |
| Ventilate done       | A reading below its limit for the same time, after Ventilate, once all readings are below their limits        | Normal                     |
| Humidify             | Humidity below 30% for 2 hours                                                                                | Normal                     |
| Humidify done        | Humidity above 30% for 30 minutes, after Humidify, once all three sensors are above 30%                       | Normal                     |
| Washing machine done | Washer plug below 4 W for 10 seconds, not right after a restart                                               | Normal                     |
| Zigbee updates       | At 04:00, after asking Zigbee2MQTT to check every Zigbee device for a firmware update                         | Normal                     |

## Scripts (`config/scripts`)

| Script              | Does                                                                |
| ------------------- | ------------------------------------------------------------------- |
| Turn everything off | All lights on the ground floor off                                  |
| Turn off all lights | All lights with the label `lights` off                              |
| Sleep               | Bedroom and living room off, hallway at 20%                         |

## Prices (`config/integrations/prices.yaml`)

The electricity and water prices, each with the date it starts. The energy settings and the cost sensors read them.
