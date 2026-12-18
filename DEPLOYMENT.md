# Install SituationalAware on a Garmin fēnix 8

You can install the watch face directly from Windows over USB without publishing it to the Connect IQ Store.

## 1. Choose the signed release for your watch

Build from source using [Deploy future changes](#deploy-future-changes) first. Open the project's local `deploy` folder in File Explorer. Both builds have the same filename. **Copy only the file from the folder that matches your watch.**

| Watch | Signed release |
| --- | --- |
| fēnix 8 AMOLED 47 mm | `fenix847mm/SituationalAware.prg` |
| fēnix 8 Solar 51 mm or tactix 8 Solar Elite 51 mm | `fenix8solar51mm/SituationalAware.prg` |

## 2. Transfer the file over USB

1. Connect the watch to your PC with a USB data cable.
2. In File Explorer, open **This PC** and select your Garmin watch.
3. Open **Internal Storage → GARMIN → APPS**. If the watch opens directly to its folders, go straight to **GARMIN → APPS**.
4. Copy `SituationalAware.prg` into **APPS**. When updating an existing installation, replace the previous file if prompted.
5. Wait for the transfer to finish, then disconnect the watch.

## 3. Activate the watch face

1. From the current watch face, hold the **middle-left** button.
2. Select **Watch Face** and scroll to **SituationalAware**. If it isn't listed, select **Add New** and look there.
3. Press the **upper-right START** button. Open **Edit** if prompted, then select **Apply**.

## 4. Test the controls

Start on the main face for each test.

| Press and hold | Expected result | How to return |
| --- | --- | --- |
| Date | Steps, heart rate, and Body Battery | Hold the date again |
| Time | Dawn and dusk, then sunrise and sunset | Keep holding and releasing until the clock returns |
| Altitude | Elevation graph for the last three hours | Hold anywhere on the graph |
| Temperature | Weather details | Hold anywhere on the weather screen |
| Latitude or longitude | Sun and Moon dial | Hold anywhere on the dial |

North stays at the top of the dial as you turn your wrist. Yellow marks the Sun and white marks the Moon. Hollow markers indicate estimated positions below the horizon. When the bearings nearly match, the Moon moves inward so both markers remain visible.

If the watch shows **No altitude history**, it has no elevation samples available for that window. You can still hold the screen to return.

## If coordinates and sun or moon times are missing

Go outside with a clear view of the sky. Press **START** and open a GPS activity such as **Walk**. Wait for the watch to confirm GPS readiness, then back out to the watch face. Check the coordinates and hold the time to check both solar views. Repeat after traveling if the coordinates are out of date.

| Display | Meaning |
| --- | --- |
| LAT / LON | Coordinates supplied by the watch. The watch face does not run continuous GPS. |
| LAST | Garmin's last known position or a saved watch reading. The face reuses its own saved reading for up to 24 hours after saving it. |
| WX | Approximate coordinates of Garmin's weather observation station. These are used to estimate event times and are not your GPS position. |
| NO LOCATION / GET GPS FIX | No usable position. Acquire a GPS fix as described above, or sync Garmin Connect and check the watch's Weather glance. |

The watch face stores one watch location and a timestamp locally for fallback. It only uses weather observations less than six hours old. Moon phase uses the date alone. A single rise or set time can still be absent on days when that event does not occur.

## Deploy future changes

1. Open the project folder containing `manifest.xml` in VS Code.
2. Press **Ctrl+Shift+P** and run **Monkey C: Build for Device**.
3. Choose your watch model, select **Release**, and save the output in the matching folder under `deploy`.
4. After the build succeeds, repeat the USB transfer and check the gestures.

For signing key or SDK setup, see the [Windows setup guide](source/WINDOWS-VSCODE.md).

## Garmin references

- [Sideloading a Connect IQ app](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/)
- [Selecting a fēnix 8 watch face](https://www8.garmin.com/manuals/webhelp/GUID-EECCAC99-90D6-4AB1-9A3A-EC433D3365E2/EN-US/GUID-2EA4B09F-BC09-4EA6-BA87-5911680F66BE.html)
