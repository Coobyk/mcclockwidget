# Minecraft Clock for iOS

Native SwiftUI port of MCClockWidget with:

- the same vanilla 64-frame Minecraft clock maths (`timeOfDay` warp plus `floor(value * 64)`),
- the original clock textures rendered with nearest-neighbor scaling,
- a WidgetKit Home Screen widget containing only the dial,
- a live app screen with local time, Minecraft time, ticks, frame, and sky phase,
- alarms with repeat days, labels, and 10-minute snooze actions,
- pause/resume/reset timer with completion notification,
- stopwatch with laps,
- the Silkscreen pixel font and Minecraft-inspired dark UI.

## Platform differences

iOS does not expose Android's widget-pinning API, continuous background alarm ringing, or exact full-screen alarm activities to ordinary apps. Alarms and timer completion therefore use local notifications, and the Add to Home Screen button shows the manual widget-install steps. The clock maths, textures, layout, and foreground behavior otherwise follow the Android app. iOS can composite widgets over its own Home Screen material even when the widget background is transparent, so the dial may not visually float directly on the wallpaper the way the Android widget does.

## Build an unsigned IPA

Install Xcode and XcodeGen, then run:

```sh
cd ios
./build-ipa.sh
```

The output is `ios/build/MCClock-unsigned.ipa`. It is intentionally unsigned. Sign it while sideloading with AltStore, Sideloadly, or another signer. A free Apple ID can be used, subject to Apple's normal free-provisioning limits.

The bundle identifiers are:

- app: `com.coobyk.mc.clock`
- widget extension: `com.coobyk.mc.clock.widget`

No app group or paid-only entitlement is required.
