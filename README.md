# SituationalAware

Open one of the two Connect IQ projects in VS Code. Both use the sibling `Shared` folder through their own `monkey.jungle` files. Keep the folder layout when cloning.

| Project | What it runs |
| --- | --- |
| [WatchFace](WatchFace) | The original touch-operated watch face with a north-up Sun and Moon dial |
| [Widget](Widget) | SituationalAware Explorer, a separate watch app with a glance and button controls |
| [Shared](Shared) | Solar and lunar calculations, passive location fallback, detail screens and altitude graph |

## Try Explorer

Follow the [Windows build guide](docs/WINDOWS-VSCODE.md) with the **Widget** folder. For a tactix 8 Solar Elite 51 mm choose `fenix8solar51mm`. For a fēnix 8 AMOLED 47 mm choose `fenix847mm`. Build with your developer key. Copy only the Explorer program to `GARMIN\APPS` over USB and disconnect. Keep the existing face installed. Launch SituationalAware Explorer from the apps list or add its glance to the watch's glance list.

| Action | Buttons | Touch |
| --- | --- | --- |
| Browse six pages | UP or DOWN | Tap above or below the selected menu item |
| Open selected page | START | Tap the center item |
| Return to the menu | BACK | Tap the detail screen, above the action on GPS |
| Request or cancel GPS | START on GPS location | Tap the bottom action |
| Exit from menu | BACK | System back gesture where available |

The Sun & Moon screen uses true heading at the top when available. The center shows the heading. Without a heading the dial is north-up. Yellow represents the Sun and white the Moon. Hollow markers indicate negative elevation. The separate compass page shows true heading in degrees.

Explorer requests GPS only on demand. It stops at a usable fix, cancellation, page change, hiding the app or a 60-second timeout. The two apps have separate local storage. A fix saved in Explorer does not write to the watch face's cache. LAST identifies a previous location and WX identifies weather station coordinates.

## Device checks

1. Open the glance and select Sun & Moon. Rotate the watch and compare the heading to the compass screen. With no position, request a fix on GPS location.
2. With touch disabled, cycle through all six pages in both directions. Check BACK returns to the selected menu entry, then exits.
3. Check altitude history, weather and health with and without available data. Test cancellation and timeout on GPS location.
4. Reopen the original face and follow its [control checks](docs/DEPLOYMENT.md#4-test-the-controls).

[Watch face publishing guide](docs/PUBLISHING.md)
