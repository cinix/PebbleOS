# Building firmware

Before building, make sure you've configured {doc}`./waf <../development/options>`. Then, run the following:

```shell
./waf build
```

## Loading firmware with a firmware development kit

Before attempting to flash, check the documentation for each {doc}`board <../boards/index>` on how to prepare and connect your watch for programming.

You can flash the built firmware by running:

```shell
./pbl flash
```

In some cases, you may have to specify the `--tty $SERIAL_ADAPTER` option where `$SERIAL_ADAPTER` is the path for your serial adapter, e.g. `/dev/ttyACM0`, `/dev/tty.usbmodem1102`, etc.

If flashing for the first time, you will also need to flash resources.
Some boards support direct resource programming by passing the `--resources` option.
The alternative is to flash while the firmware is running via the serial port using:

```shell
./pbl image_resources --tty $SERIAL_ADAPTER
```

When both firmware and resources are flashed, you should observe the watch booting into the main application.
You can also see the logs by opening the console:

```shell
./pbl console --tty $SERIAL_ADAPTER
```

Try sending `help` to get a list of available console commands.

## Loading firmware via Bluetooth

If you don't have a firmware development kit, you may bundle a `.pbz` file for sideloading
onto your sealed watch.

### Slot selection (obelix / getafix)

Boards that use the SF32LB52 SoC (Pebble Time 2, Pebble Round 2) have two firmware slots.
The watch boots from one slot and OTA updates are written to the other.
The bundle must target the **inactive** slot or the Pebble app will reject it with
"Failed to parse manifest."

| Watch state | Build with |
|---|---|
| Running slot 0 (factory default / odd update count) | `--slot 1` |
| Running slot 1 (even update count) | `--slot 0` |

Configure with the correct slot before building:

```shell
./pbl configure --board <BOARD> --slot 1   # for a factory-fresh watch
./pbl build
```

The active slot flips on every successful update, so alternate `--slot 0` and `--slot 1`
on subsequent sideloads.

Boards without dual-slot support (asterix) ignore `--slot`.

### Bundling and installing

```shell
./waf bundle
```

The resulting `.pbz` file will be located in the `build/` directory. Transfer this file
to the device paired to your watch, then, in the Pebble app, enable `Settings -> Show debug options`.
Go back to the Devices tab, tap your watch, then `Firmware Update Debug -> Sideload FW`, and select the `.pbz` file.
