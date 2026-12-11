# ReArtAble · V1.06

Unofficial drawing tools for the **reMarkable Paper Pro Move running software 3.29.1.0, build 20261028104944**. The release uses the native drawing app and Xovi. It includes mirror and four-way symmetry, editable Bézier previews, Lazy Pen smoothing, shapes, lasso and shape fills, full-page grids, screen refresh, wax pencil colors, translucent Sketch fountain pen colors, and white shading.

**AI disclosure.** I used OpenAI Codex to help write and debug ReArtAble’s code. I tested the drawing tools on my reMarkable Paper Pro Move and used those results to guide development.

> **Read before installing.** You are hacking your tablet. Enabling developer mode requires a factory reset that erases locally stored files and reduces security protections. A modification or incompatible update can leave your drawing app unusable and require software recovery. Check your backups before proceeding. **Use this project at your own risk. I provide it as-is, without warranty. To the extent permitted by law, I accept no responsibility for device damage, lost drawings or data, downtime, or other losses resulting from installation, use, or removal.** This is an independent community project. See reMarkable’s own explanation of warranty coverage and developer mode. [Developer mode and its risks](https://support.remarkable.com/articles/Knowledge/Developer-mode)

**Planning to draw away from your computer? Install TripleTap during setup.** ReArtAble stays installed through a reboot, but the tablet starts in stock mode. Once the home screen appears, press the power button three times quickly and wait for the drawing app to reopen. You can then use ReArtAble offline until the next reboot. Waking the tablet from sleep does not require another triple press. [TripleTap installation guide](https://github.com/rmitchellscott/xovi-tripletap#installation)

## Changelog

### V1.06

Translucent lasso and shape fills now store two endpoints per straight horizontal row. On the same 500-row test fill, the drawing tool submitted 1,998 points, down from 21,498 in V1.05 (about 91% fewer). White translucent lasso fills on black paper looked the same in tablet testing and felt faster to draw. Redraw time was not benchmarked. The fill still accepts up to 22,500 anchors.

If you installed V1.05 using the public installer, close your notebook and run its saved uninstall script before following the V1.06 installation steps. On the tablet, run `sh /home/root/.move-drawing-tools-v1.05/uninstall.sh`.

### V1.05

Added the adjustable full-page Grid and updated the Shapes, Bézier and symmetry editors.

## Features

Open a notebook and tap **… → Drawing tools** to find the tools below. For a Bézier curve, shape outline, or grid, first choose the pen, color, and thickness you want in the regular pen menu. While a preview is open, return to **Drawing tools** to find its controls.

| Tool | What you can do |
| --- | --- |
| **Symmetry** | Choose **Mirror** for two-way reflection or **Quad** for four-way reflection. Draw a stroke and lift the pen to see its copies. Under **Adjust axis**, drag the center handle to move the dotted guide or the outer handle to rotate it in 5° steps. **Recenter** returns the axis to the document center. **Reset rotation** makes it vertical again. |
| **Lazy Pen** | Steady freehand lines by letting the ink trail the pen tip. **Short** stays closest to your hand. **Medium** and **Long** smooth broader movements. Choose **Off** to return to ordinary drawing or to use the shape, curve, grid, or lasso tools. |
| **Bézier** | Choose **Start curve** and tap with the pen to place anchors along a path. Adding a point adjusts the curve through its neighbor. Drag an anchor to move it, or drag a handle tip to change how the curve bends. **Done** turns the preview into an ink stroke. The handles are available during the preview. |
| **Shapes** | Choose a circle, a stretchable oval, or a polygon with **3, 4, 5, 6, 8, or 10 sides**. Tap the page to place it. Drag the center to move it or an outer handle to resize it. Rotation snaps in 5° steps. Choose **Shape fill → Outline only** for a traced outline, or pick an opacity for a filled shape. Tap **Done** to commit it. |
| **Grid** | Preview a square grid across the whole page, including the area below the screen on a long page. It starts at **8 cells across the shorter side**. Tap **Closer** or **Wider** to adjust spacing between 2 and 32 cells across that side. **Done** draws each line as its own ink stroke, so Undo removes one line at a time. |
| **Lasso fill** | Choose a pen color, select an opacity, then trace around the area you want to fill. Lifting the pen closes the boundary and fills it. Turn **Lazy Short** on before choosing the opacity if you want a steadier outline. Lasso and shape fills offer **6%, 12%, 25%, 50%, 75%, and 100%**. |
| **Refresh screen** | Clear a faint menu or drawing that lingers on the e-ink display. Tap once and let the menu close and the display refresh. Your ink stays on the page. |

### Brushes and colors

These options live in the regular pen color palettes.

- **Wax pencil** — Select **Pencil** and a wax swatch. Light pressure lays down a faint mark. Heavier pressure and repeated passes build toward the selected color, including over dark ink. Try Wax White on black for a highlight, or layer Wax Yellow over a darker color.
- **Sketch fountain pen** — Select **Fountain pen** and a Sketch swatch in white, black, red, or blue. Each stroke uses **12% opacity**. Draw a light construction line in one pass, then retrace the parts you want to emphasize.
- **White shader** — Select **Shader** and its white swatch. Shade over a dark area in overlapping passes to build a gradual highlight while retaining the shader texture.

## Install with Codex

If you are new to terminal commands, Codex can guide you through the same installation described below. Use the desktop app on the computer connected to your tablet. A Free account can try this. A first-time setup may take more than one session, especially if the USB connection needs troubleshooting. [Get Codex](https://openai.com/codex/) · [Codex plans and usage](https://learn.chatgpt.com/docs/pricing)

1. **Back up your drawings first.** If developer mode is off, enabling it factory-resets your tablet. Check that you can open your important notebooks from your backup before starting. If developer mode is already on, tell Codex so you can skip the reset.
2. **Download the ReArtAble ZIP** from the release page on your computer and extract it. Open Codex, sign in, and select the extracted folder containing both **README.md** and **install.sh** as your project. [ReArtAble releases](https://github.com/Agenuineidiot/ReArtAble/releases)
3. **Connect the tablet** with a USB cable that supports data. Start a new chat in that project and paste this message:

   > Help me install this ReArtAble release. I’m new to terminal commands. Read the README in this folder and guide me one step at a time. First help me check my tablet model, software version, and backup. If developer mode is off, explain the factory reset and wait for me to enable it myself. Once connected, verify the exact firmware build. Check whether Xovi, Qt Resource Rebuilder, and TripleTap are already working. Explain any changes and ask me before installing anything or reloading the drawing app. Use the linked upstream instructions for missing dependencies and this release’s packaged installer. Run its compatibility check first and stop if it fails. If an earlier version is installed, identify it before removing anything. Help me verify the Drawing tools menu and explain how to start Xovi after reboot.

4. **Keep your developer password private.** If SSH asks for it, type it yourself into the password prompt on your computer. If Codex cannot show an interactive prompt, ask it to walk you through that step in a local terminal. Never paste the password into chat or a GitHub issue.
5. **Check the result on the tablet.** Open a notebook and tap **… → Drawing tools**. For everyday use after a reboot, wait for the home screen and triple-press the power button to start Xovi once TripleTap is installed.

If your Codex allowance runs out, resume the same chat after it resets. Ask: **“Check what is already installed and tell me the next unfinished step before making changes.”** You can also continue with the numbered manual instructions below.

## 1. Check your device and save your drawings

1. Open **Settings → General → Software** on the tablet. Check the model and software version against the first line above. Other models and firmware versions have not been validated. The installer checks the exact model, build and original drawing app. If it says **Unsupported**, stop.
2. Let your notebooks finish syncing. Open important documents in the desktop app to check that the latest pages arrived. Export important drawings to your computer as an additional backup. Unsynced files on the tablet can be lost during the reset. [Sync help](https://support.remarkable.com/articles/Knowledge/Help-with-sync-and-the-reMarkable-cloud)
3. Read the recovery guide before making changes. Have a computer, a USB-C **data** cable, your reMarkable account login and sufficient battery power available. [Official software recovery guide](https://support.remarkable.com/articles/Knowledge/Software-recovery)

## 2. Enable developer mode and connect

If developer mode is already enabled, skip the reset. Otherwise follow the official steps for your Move, complete setup after the reset, pair your account again and allow your files to sync. The same guide shows where to find your tablet’s own SSH username and password. Keep the password private. [Developer mode and SSH credentials](https://support.remarkable.com/articles/Knowledge/Developer-mode)

**After enabling developer mode, we recommend turning off automatic software updates on the tablet.** Open **Settings → General → Software** and switch automatic updates off. ReArtAble V1.06 was tested on firmware **3.29.1.0**. An automatic firmware update can stop the drawing tools from working. Before updating manually, check that a ReArtAble release supports the exact version you plan to install. While updates are off, security fixes also wait until you update manually. [ReArtAble releases](https://github.com/Agenuineidiot/ReArtAble/releases)

1. Connect the tablet directly to your computer by USB. On Windows open **Start → PowerShell**. On Mac open **Applications → Utilities → Terminal**. Type the following command on the **computer** and press Enter.

   ```sh
   ssh root@10.11.99.1
   ```

2. On a first connection to your own USB-connected tablet, SSH may ask whether to trust its host key. Check the device you connected, then type `yes` and press Enter. If SSH instead warns that an existing key **changed**, stop and verify why before proceeding.
3. Enter the tablet’s **developer password** and press Enter. Password characters stay invisible as you type. A prompt such as `root@...` means subsequent commands run **on the tablet**. Type `exit` to return to the computer.
4. If the connection times out, unlock the tablet and try a known data cable. If Windows says `ssh` or `scp` is unrecognized, install **OpenSSH Client** under Windows Optional Features. [Microsoft OpenSSH guide](https://learn.microsoft.com/windows-server/administration/openssh/openssh_install_firstuse)

## 3. Install the dependencies

**Required:** Xovi loads the extensions; Qt Resource Rebuilder adds the menus. Both come from the upstream reMarkable Xovi extensions release. Use the **aarch64** package. If both already work on this firmware and the resource table has been built, go straight to the TripleTap instructions at the end of this section. [Dependency downloads](https://github.com/asivery/rm-xovi-extensions/releases) · [Upstream installation tutorial, through “Optional Validation”](https://github.com/asivery/rm-hacks-qmd/blob/master/INSTALL.MD)

1. Download and unzip the dependency package on the computer. Find `install-xovi-for-rm` and `qt-resource-rebuilder.so`. Open a terminal in the folder containing those two files. On Windows you can open that folder in Explorer, type `powershell` in the address bar and press Enter. On Mac type `cd ` into Terminal, drag the folder into the window and press Enter.
2. **On the computer**, copy both files and connect to the tablet.

   ```sh
   scp -O install-xovi-for-rm qt-resource-rebuilder.so root@10.11.99.1:/home/root/
   ssh root@10.11.99.1
   ```

3. **On the tablet**, run each line below in order. Wait for each command to finish. Stop on an error. Creating the resource table can take time and may restart the drawing app.

   ```sh
   cd /home/root
   chmod +x install-xovi-for-rm
   ./install-xovi-for-rm
   mkdir -p xovi/extensions.d xovi/exthome/qt-resource-rebuilder
   mv qt-resource-rebuilder.so xovi/extensions.d/
   xovi/rebuild_hashtable
   exit
   ```

4. **Install TripleTap for everyday use.** Follow the linked tutorial while your tablet is still connected. This gives you a power-button shortcut to start Xovi after a reboot, even when your computer is at home. If you skip this step and have no other on-device launcher, you will need to connect over SSH after each reboot and run `/home/root/xovi/start` before the drawing tools appear. [TripleTap installation tutorial](https://github.com/rmitchellscott/xovi-tripletap#installation)

## 4. Download and install ReArtAble

This package is for a fresh installation of these drawing tools. The installer checks for conflicting files before it writes anything. Owners of a development build should keep their existing restore snapshot. The renderer is built from a copy of the tablet’s own application and verified against the tested result.

1. At the top of this GitHub repository, open **Code → Download ZIP**. Extract the ZIP. Open the extracted folder that directly contains **install.sh**. Open PowerShell or Terminal **in that folder**, as in step 3 above.
2. Close any open notebook on the tablet. Finish or cancel pending shape and curve previews. **On the computer**, run each line below. The first command prepares an upload folder; the second copies the package. The letter in `-O` is a capital O.

   ```sh
   ssh root@10.11.99.1 "mkdir -p /home/root/move-tools-package-v1.06"
   scp -O -r payload FILES PACKAGE.sha256 renderer-delta.sh install.sh uninstall.sh root@10.11.99.1:/home/root/move-tools-package-v1.06/
   ssh root@10.11.99.1
   ```

3. **On the tablet**, check compatibility and package integrity first.

   ```sh
   cd /home/root/move-tools-package-v1.06
   sh install.sh --check
   ```

   Continue only after **Compatibility and package checks passed.** A mismatch means stop. Changing the version or checksum in the script can let incompatible code run.

4. **On the tablet**, install and start the tools. Wait for the **Installed V1.06** message before starting Xovi. Starting Xovi reloads the drawing app.

   ```sh
   sh install.sh
   /home/root/xovi/start
   ```

5. Open a scratch notebook. Choose a pen, color and thickness. Open **… → Drawing tools → Grid**. A square grid should preview across the page. Reopen **Drawing tools**, choose **Closer** or **Wider**, then **Done** to draw or **Cancel** to discard. Each grid line is an individual ink stroke. Once the tools work you can type `exit` and disconnect USB. After your next full reboot, wait for the home screen, press the power button three times quickly, and reopen **… → Drawing tools**. For a manual fallback, connect over USB, sign in with SSH, and run `/home/root/xovi/start`. The Xovi maintainer warns that forcing automatic startup during boot can cause a boot loop. [Xovi startup guidance](https://github.com/asivery/rm-xovi-extensions#disclaimers)

## Removal and recovery

- **To return to the stock app for this session**, close your notebook, connect by USB, sign in with SSH, then run `/home/root/xovi/stock`. This also disables other active Xovi extensions for that session.
- **To uninstall this package**, close your notebook, sign in with SSH, and run the command below on the tablet. It returns to the stock app and removes the files recorded by this installer. Xovi, Qt Resource Rebuilder, and TripleTap have their own upstream uninstall procedures. The upload folder can be kept for future use.

  ```sh
  sh /home/root/.move-drawing-tools-v1.06/uninstall.sh
  ```

- **If the screen goes blank after starting Xovi**, try the stock command over USB first. If the tablet is unresponsive, use the manufacturer’s recovery instructions and review the data-loss warning. [Software recovery](https://support.remarkable.com/articles/Knowledge/Software-recovery)
- **After a firmware update**, return to stock and wait for a release tested against your new version. Keep copies of important artwork. Mod-specific colors and effects can render differently in other apps or without the extension.

## Release verification

The installed V1.06 feature set was tested on a Paper Pro Move. The public package was assembled from that snapshot. The renderer delta was applied to the matching stock binary on a computer and reproduced the exact installed renderer hash. A clean installation of this public installer on a second tablet is still unverified. Reports are most useful with the model, software version, exact error and step number. Keep developer passwords and private notebook files out of issue reports.
