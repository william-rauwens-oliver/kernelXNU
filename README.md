# kernelXNU

kernelXNU is an experimental ARM64 mobile operating system written in Swift. The standalone kernel boots in QEMU. An iOS app lets you try the touch interface on an iPhone 17.

<p align="center">
  <img src="Mobile/Preview/home.png" width="27%" alt="Home screen with a UTC clock and four tools">
  <img src="Mobile/Preview/calculator.png" width="27%" alt="Integer calculator">
  <img src="Mobile/Preview/palette.png" width="27%" alt="Theme picker">
</p>

These screenshots come from the kernel running in QEMU. Swift draws the landscape and the pixel font into a 402 × 874 framebuffer.

## Try it on iPhone 17

Open [Mobile/KernelPhone.xcodeproj](Mobile/KernelPhone.xcodeproj) in Xcode. Select the **KernelPhone** scheme and the **iPhone 17** simulator, then press **⌘R**. The project is checked in. You only need XcodeGen to regenerate it after editing [project.yml](Mobile/project.yml).

For a physical iPhone, select your development team under *Signing & Capabilities* and choose an available bundle identifier. The app runs under iOS and uses its kernel. [iPhone secure boot](https://support.apple.com/guide/security/secb3000f149/web) verifies Apple's signature on the kernel. This project does not provide a flashable iPhone image.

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

Click the icons or use the terminal where you started QEMU.

| Screen | Controls |
| --- | --- |
| Home | `1` stopwatch, `2` calculator, `3` themes, `4` system info |
| Stopwatch | Space to start or pause, `r` to reset |
| Calculator | Digits, `+`, `-`, `*`, `/`, `=`, `c` to clear |
| Themes | `1` Dawn, `2` Lagoon, `3` Iris |
| Navigation | `h` for home, `l` for sleep, click to wake |

The calculator accepts eight digits and uses integer division. The stopwatch wraps after 99 minutes and 59.9 seconds. State stays in memory for the session.

## Architecture and limitations

- [Mobile/ARM64](Mobile/ARM64) contains the EL1 startup code, translation table, PL011 serial console, PL031 clock, RAMFB display and VirtIO tablet drivers, and the Embedded Swift event loop.
- [Mobile/Core](Mobile/Core) handles shared rendering and input. [Mobile/iPhone](Mobile/iPhone) translates iOS gestures into coordinates and displays the framebuffer in SwiftUI.
- [Vendor/xnu](https://github.com/apple-oss-distributions/xnu/tree/f6217f891ac0bb64f3d375211650a4c1ff8ca1ea) pins an unmodified copy of XNU 12377.1.9. The video driver uses Apple's [boot_args and Boot_Video definitions](https://github.com/apple-oss-distributions/xnu/blob/f6217f891ac0bb64f3d375211650a4c1ff8ca1ea/pexpert/pexpert/arm64/boot.h) with a fixed-length command line. The independent Swift kernel does not build Mach, BSD or IOKit.
- The QEMU `virt` board uses one CPU core and 128 MiB of RAM. Tools share one address space and a polling loop. The prototype lacks process isolation, persistent storage, iPhone hardware drivers and cellular support.
- The original 32-bit x86 prototype remains in [kernel](kernel) with its existing build commands.

## Tests

```sh
make mobile         # Build build/mobile/phone.elf
make mobile-test    # Test the shared Swift code on the host
make mobile-smoke   # Boot QEMU, inject clicks and capture screenshots
xcodebuild -project Mobile/KernelPhone.xcodeproj -scheme KernelPhone \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

The QEMU test uses the QEMU Machine Protocol (QMP) and writes PNG screenshots to `build/mobile/`. The iOS test uses taps to calculate 2 + 3, switch themes and wake the interface.
