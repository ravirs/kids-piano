# Kids Piano

A piano app for young beginners, for iPad and iPhone. It has no sign in, no ads and no purchases, and it never goes online.

- **Songs that wait.** The next key bounces and the song waits for it. A wrong key costs nothing.
- **Seven songs.** Jingle Bells, Joy to the World (opening), O Christmas Tree (opening), We Wish You a Merry Christmas, Silent Night, Mary Had a Little Lamb and Twinkle Twinkle Little Star.
- **Colors, letters and finger numbers** instead of sheet music.
- **Listen first.** The ear button plays the song and lights the keys.
- **A tree to decorate.** Each finished song hangs an ornament.
- **Free play** with real piano sounds.

## Run it on your iPad or iPhone

You need a Mac with Xcode 16 or later, and iOS or iPadOS 17 or later on the device.

1. Open `KidsPiano.xcodeproj`.
2. Select the KidsPiano target, open Signing & Capabilities, and pick your team. A free Apple ID works, but the app then has to be installed again every 7 days.
3. Plug in the device, choose it at the top of the window, and press Run. The first time, the device asks you to turn on Developer Mode and to trust your Apple ID.

## Where things are

- `KidsPiano/Core` holds the songs, the wait-for-the-key rule and the key layout. It has no screen code.
- `KidsPiano/Audio` plays the sounds.
- `KidsPiano/Views` holds the screens.
- To add a song, copy an entry in `SongLibrary.swift`. Each note is `syllable/pitch/beats`. Add its bar length to `CoreTests.swift`, and a spot for its ornament in `TreeView`.

## Play on a real keyboard

Plug in a digital keyboard that has USB MIDI, and its keys move the song along. The keyboard makes the sound, and any octave of the right letter counts. The grown-ups page shows whether it is connected. `KidsPiano/Audio/MIDIKeyboard.swift` does the listening.

## Credits

Piano sound: [Salamander Grand Piano](https://github.com/sfzinstruments/SalamanderGrandPiano) by Alexander Holm, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). The recordings were shortened, retuned to cover every key, and converted to mono with `tools/make_piano_sounds.py`.
