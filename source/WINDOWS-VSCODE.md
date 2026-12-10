# Run SituationalAware on Windows in VS Code

## Set up Connect IQ

1. Install Java 11 or newer. In a new PowerShell window, run `java -version` to check that Windows can find it.
2. Download and open the Windows Connect IQ SDK Manager. Install an SDK and accept the prompt to make it active. Download the device profiles for **fēnix 8 47 mm** (`fenix847mm`) and **fēnix 8 Solar 51 mm** (`fenix8solar51mm`). These are the two targets in this project's [manifest](../manifest.xml). [Garmin SDK download](https://developer.garmin.com/connect-iq/sdk/)
3. Install Garmin's **Monkey C** extension in VS Code and restart VS Code. Press **Ctrl+Shift+P** and run **Monkey C: Verify Installation**. [Garmin extension guide](https://developer.garmin.com/connect-iq/reference-guides/visual-studio-code-extension/)

## Copy the signing key from your Mac

Connect IQ requires a signing key even for simulator builds. **To update an existing Connect IQ Store listing, use the original private key that signed the published watch face.**

1. On your Mac, open VS Code Settings and search for **Monkey C: Developer Key Path** to locate the original key file.
2. Copy that file to a private folder on Windows outside the repo.
3. On Windows, press **Ctrl+,** in VS Code, select **User** settings, and search for **Monkey C: Developer Key Path**. Enter the full Windows path to the copied key file.

If the build shows `-y undefined` or `Unable to load private key: undefined`, set **Developer Key Path** and retry. For local testing, you can generate a key with **Monkey C: Generate a Developer Key** from the Command Palette. [Garmin signing key guide](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/)

## Run in the simulator

1. In VS Code, choose **File → Open Folder** and select `D:\Repos\Monkey\SituationalAware`. This is the folder containing `manifest.xml`, `monkey.jungle`, `resources`, and `source`. The existing `source\MyWatchFace.code-workspace` also references a separate `MyWatchFace` folder, so opening `SituationalAware` directly avoids that dependency.
2. Open `source\SituationalAwareView.mc` and leave it selected in the editor.
3. Press **Ctrl+F5** (**Run → Run Without Debugging**), then select either supported fēnix model when prompted. VS Code builds the watch face and opens it in the Connect IQ simulator. [Garmin simulator instructions](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/)

If the device picker has no supported models, check that the two device profiles are downloaded in SDK Manager and that VS Code has the project root open. If compilation reports a signing error, check that **Developer Key Path** points to the private key file on Windows.

## Run on the watch

Connect the watch over USB. In VS Code, run **Monkey C: Build for Device**, choose your watch model, and select an output folder. Copy the generated `.prg` file into the watch's `GARMIN\APPS` folder, then select the watch face on the device. [Garmin sideloading instructions](https://developer.garmin.com/connect-iq/connect-iq-basics/your-first-app/)
