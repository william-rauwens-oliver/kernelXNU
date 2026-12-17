# kernelXNU

kernelXNU is an experimental mobile OS written in Embedded Swift. QEMU boots the ARM64 kernel straight to a French home screen with a UTC clock, reminders, 12 tools and a four-button dock. The kernel draws the 402 × 874 display and handles input directly. The screenshots below come from QEMU.

<p align="center">
  <img src="Mobile/Preview/home.png" width="27%" alt="QEMU home screen with widgets and a dock">
  <img src="Mobile/Preview/calendar.png" width="27%" alt="Calendar with month navigation">
  <img src="Mobile/Preview/memo.png" width="27%" alt="Persistent note with an AZERTY keyboard">
</p>

## Boot the standalone kernel on a Mac

You'll need Git, Python 3, Xcode and QEMU with the RAMFB device. The tested configuration uses QEMU 10.0.2 and Swift 6.2.3 from Swift.org. The setup script downloads the official 1.73 GB package, checks its SHA-256 digest and signature, and extracts the tools into `build/swift/`. It leaves your Xcode installation unchanged.

```sh
git clone --recurse-submodules --shallow-submodules https://github.com/william-rauwens-oliver/kernelXNU.git
cd kernelXNU
brew install qemu
./Mobile/setup-swift.sh
make mobile-run
```

In an existing clone, run `git submodule update --init --depth 1` to fetch the Apple sources. To use an existing toolchain with Embedded Swift for ARM64 ELF, Clang and ld.lld, run `make mobile-run TOOLS=/path/to/usr/bin/`.

### Run a packaged copy

Run `make mobile-bundle` to create `build/mobile/kernelXNU-QEMU.zip`. Extract the archive to a writable folder on a Mac with QEMU installed and double-click `Launch.command`. Keep `phone.elf` beside the launcher. This copy runs without a Swift toolchain. The archive excludes your saved data.

### Use the QEMU window

Click to tap and hold the left mouse button while dragging to swipe. The dock opens **Recherche**, **Récents**, **Commandes** and **Verrouiller**.

| Action | Gesture |
| --- | --- |
| Search tools | Swipe down from the middle of the home screen. Tap one of the first four matches or press Enter to open the first. |
| Reopen a tool | Swipe up on the home screen to see up to six recent tools from this session. |
| Return home | Tap **Accueil** or swipe up from the bottom of a tool. |
| Open alerts or controls | Pull down from the top left for alerts or the top right for brightness, quiet mode and wallpaper settings. |
| Wake the screen | Click or swipe up. The lock screen has no authentication. |

**Calendrier** browses months. Click the year to return to the current month. In **Rappels**, select a row to edit it, click the circle to mark it complete or save an empty row to delete it. In **Croquis**, drag across the grid with the pen or eraser. **Fichiers** opens the saved note, reminders and sketch. **Console** displays system information.

Use the AZERTY keyboard in the QEMU window, the on-screen keys or the terminal running QEMU. While editing text, letters enter text and Escape returns home.

| Screen | Controls |
| --- | --- |
| Home | `1` stopwatch, `2` calculator, `3` themes, `4` system info |
| Stopwatch | Space to start or pause, `r` to reset |
| Calculator | Digits, `+`, `-`, `*`, `/`, `=`, `c` to clear |
| Themes | `1` Dawn, `2` Lagoon, `3` Iris |
| Timer | `t` to open, tap the ten-second controls to adjust, Space to start or pause, `r` to reset |
| Alerts | `n` to open, tap the timer banner to dismiss it |
| Memo | `m` to open, type or tap the on-screen keyboard, Backspace to erase, Escape to return home |
| Navigation | `h` for home, `l` for sleep, click to wake |

The calculator accepts eight digits and uses integer division. The stopwatch wraps after 99 minutes and 59.9 seconds. The timer continues while you use other tools.

### Saved data

The launcher creates a 512-byte VirtIO disk named `preferences.img` beside `phone.elf`. For a source build this is `build/mobile/preferences.img`. It stores the wallpaper, brightness, quiet mode, one 96-character note, six 22-character reminders and a 40 × 40 monochrome sketch. Close QEMU before copying the disk to back it up. Removing the build directory also removes the source build's data. Without a recognized disk the kernel keeps changes in RAM.

## Companion app for iPhone 17

The separate SwiftUI app runs inside iOS and offers 16 tools. It has its own storage and uses iOS services for hardware features.

<p align="center">
  <img src="Mobile/Preview/lock.png" width="27%" alt="Lock screen with a layered sunset wallpaper">
  <img src="Mobile/Preview/desktop.png" width="27%" alt="iPhone 17 home screen with widgets, apps and a dock">
  <img src="Mobile/Preview/settings.png" width="27%" alt="Appearance and local data settings">
</p>

The screenshots above are from the iPhone 17 simulator. The interface is in French.

### Run the app

Open [Mobile/KernelPhone.xcodeproj](Mobile/KernelPhone.xcodeproj) in Xcode. Select the **KernelPhone** scheme and the **iPhone 17** simulator, then press **⌘R**. The project is checked in. You only need XcodeGen to regenerate it after editing [project.yml](Mobile/project.yml).

For a physical iPhone, select your development team under *Signing & Capabilities* and choose an available bundle identifier. The app runs under iOS and uses its kernel. [iPhone secure boot](https://support.apple.com/guide/security/secb3000f149/web) verifies Apple's signature on the kernel. This project does not provide a flashable iPhone image.

### Explore the phone

Swipe up on the lock screen or tap **Ouvrir**. On the home screen, swipe down to search apps and notes or swipe up to see recent tools. Use the bell to check pending tasks and timer alerts. Tap the switches in the top right to dim the interface, hide banners or change the appearance. The lock screen is a visual interaction with no authentication.

| Tools | What you can do |
| --- | --- |
| Calendar, Notes, Reminders, Contacts | Create, edit and delete local entries. Open the dialer or message composer from a contact. |
| Clock, Calculator | Start a stopwatch or countdown and perform eight-digit integer calculations. |
| Photos, Camera, Files | Import local copies, preview files and take photos on supported devices with permission. |
| Sketch, Music | Draw with PencilKit and play an audio file of your choice. |
| Phone, Messages, Web | Hand off a number to the system dialer, prepare a message with the iOS composer or browse with Safari. |
| Settings, Console | Choose a wallpaper or view read-only device and session diagnostics. |

The iOS app keeps records, preferences, recent tools, imported files and the drawing in its sandbox. Calendar and contacts are local to the app. Alerts appear inside the app while it is active. The dialer, SMS composer and camera depend on the host device. The simulator cannot place cellular calls or send SMS.

## Architecture and limitations

- [Mobile/ARM64](Mobile/ARM64) contains the EL1 startup code, translation table, PL011 serial console, PL031 clock, RAMFB display and VirtIO tablet, keyboard and block drivers. The Embedded Swift event loop uses the ARM timer and GICv2 to wake from idle every 10 ms.
- [Mobile/Core](Mobile/Core) implements the framebuffer UI, calculator, countdown and input handling. [Mobile/iPhone](Mobile/iPhone) adds the native SwiftUI shell. Console reports the iOS host and app state. The kernel runs separately in QEMU.
- [Vendor/xnu](https://github.com/apple-oss-distributions/xnu/tree/f6217f891ac0bb64f3d375211650a4c1ff8ca1ea) pins an unmodified copy of XNU 12377.1.9. The video driver uses Apple's [boot_args and Boot_Video definitions](https://github.com/apple-oss-distributions/xnu/blob/f6217f891ac0bb64f3d375211650a4c1ff8ca1ea/pexpert/pexpert/arm64/boot.h) with a fixed-length command line. The independent Swift kernel does not build Mach, BSD or IOKit.
- The QEMU `virt` board uses one CPU core and 128 MiB of RAM. Tools share one address space and a polling loop. The prototype lacks process isolation, a general-purpose filesystem, networking, iPhone hardware drivers and cellular support.
- The original 32-bit x86 prototype remains in [kernel](kernel) with its existing build commands.

## Design resources

Both targets share the wallpaper design in [Wallpaper.swift](Mobile/Design/Wallpaper.swift). The guest draws the 16 icons from a sprite sheet generated by [GuestIcons.swift](Mobile/Design/GuestIcons.swift). The app icon and QEMU assets are checked in. To regenerate them on macOS, run the following commands from the repository root.

```sh
mkdir -p build
swiftc -parse-as-library Mobile/Design/*.swift -o build/export-art
build/export-art
```

The guest uses a rasterized subset of [Inter by Rasmus Andersson and contributors](https://github.com/google/fonts/tree/731277002495d04cd9790f1ae3eddd88ec55a887/ofl/inter) under the [SIL Open Font License](Mobile/Font/OFL.txt). To rebuild the glyph atlas, install Pillow and run `python3 Mobile/Font/generate.py /path/to/Inter.ttf` with that revision of the variable font. The script checks the source file's SHA-256 digest.

## Tests

```sh
make mobile         # Produce build/mobile/phone.elf
make mobile-test    # Test the shared Swift code on the host
make mobile-smoke   # Boot QEMU, inject clicks and capture screenshots
xcodebuild -project Mobile/KernelPhone.xcodeproj -scheme KernelPhone \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

The smoke test boots the ARM64 image, injects taps, drags and keystrokes over the QEMU Machine Protocol (QMP), and saves framebuffer captures in `build/mobile/`. It exercises the launcher, search, drawing and timer, checks the data disk and reopens saved content after a virtual reset. It uses a separate temporary disk.

The iPhone 17 UI test opens all 16 tools, calculates 2 + 3, saves a note and verifies it after relaunch. It uses a separate test directory and never places a call, sends a message or requests camera access.
