# HaliKey Firmware Change Log

One firmware for both HaliKey MIDI and HaliKey Pro.  Each release is named for the day it was made, and a number in case there's more than one that day.  The first line of `/show` on the serial console tells you which one your HaliKey has.  To update, use the [HaliKey Firmware Updater](./).

## 2026-12-29.2

* Fixed: tiny gaps in the microphone audio on Windows.  Several times a minute, HaliKey Pro was a moment late sending audio to the computer, and Windows recorded a thousandth of a second of silence.  It happened more often while sending Morse.

## 2026-12-29.1

* Fixed: HaliKey Pro forgetting its settings and messages.  Some HaliKey Pros went back to the default settings every time they were plugged in.  Any HaliKey Pro could do it if it was unplugged at the moment it was saving.  Your settings may well still be there: after this update, check them before you set them again.

## 2026-12-29.0

* Fixed: audio on Windows 10.  With 2026-12-27.0, a HaliKey Pro plugged into a Windows 10 computer didn't appear as an audio device.  It does now, and audio still works on Mac, iPhone and Linux.

## 2026-12-27.0

* Fixed: audio to iPhone and iPad.  A HaliKey Pro plugged into an iPhone or iPad was recognized as an audio device, and MIDI worked, but the phone never sent it any sound.  It does now.

## 2026-12-21.0

The first official release on this release process; 2026-12-17.0 was a rehearsal.

* `/bootsel` on the serial console restarts the HaliKey into BOOTSEL mode: it appears as a USB drive, with no button to press.  That also makes updating more reliable: the updater page's 1200-baud trick depends on the browser setting the baud rate right, and `/bootsel` doesn't.

## 2026-12-17.0

A rehearsal of the new release process.  This is not an official release.

* Firmware versions are now the release's date and number, like this one's.  `/show` prints it on its first line.
