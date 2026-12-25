/// Every tune here is traditional or out of copyright (the newest is Jingle Bells, 1857).
enum SongLibrary {
    static let all: [Song] = [
        Song(id: "jingle-bells", title: "Jingle Bells", picture: "🔔", level: 1, beatsPerMinute: 126, oneHandPosition: true, melody: """
        Jin-/E4/1 gle/E4/1 bells,/E4/2 jin-/E4/1 gle/E4/1 bells,/E4/2
        jin-/E4/1 gle/G4/1 all/C4/1.5 the/D4/0.5 way!/E4/4
        Oh/F4/1 what/F4/1 fun/F4/1.5 it/F4/0.5 is/F4/1 to/E4/1 ride/E4/1 in/E4/0.5 a/E4/0.5
        one-/E4/1 horse/D4/1 o-/D4/1 pen/E4/1 sleigh,/D4/2 hey!/G4/2
        Jin-/E4/1 gle/E4/1 bells,/E4/2 jin-/E4/1 gle/E4/1 bells,/E4/2
        jin-/E4/1 gle/G4/1 all/C4/1.5 the/D4/0.5 way!/E4/4
        Oh/F4/1 what/F4/1 fun/F4/1.5 it/F4/0.5 is/F4/1 to/E4/1 ride/E4/1 in/E4/0.5 a/E4/0.5
        one-/G4/1 horse/G4/1 o-/F4/1 pen/D4/1 sleigh!/C4/4
        """),
        Song(id: "joy-to-the-world", title: "Joy to the World", picture: "🎺", level: 1, beatsPerMinute: 76, melody: """
        Joy/C5/1 to/B4/0.75 the/A4/0.25 world,/G4/1.5 the/F4/0.5 Lord/E4/1 is/D4/1 come!/C4/1.5
        Let/G4/0.5 earth/A4/1.5 re-/A4/0.5 ceive/B4/1.5 her/B4/0.5 King!/C5/2
        """),
        Song(id: "o-christmas-tree", title: "O Christmas Tree", picture: "🎄", level: 2, beatsPerMinute: 84, melody: """
        O/G4/0.5 Christ-/C5/0.75 mas/C5/0.25 tree,/C5/1.5 O/D5/0.5 Christ-/E5/0.75 mas/E5/0.25 tree,/E5/1.5
        how/E5/0.5 love-/D5/0.5 ly/E5/0.5 are/F5/1 thy/B4/1 branch-/D5/1 es!/C5/1
        """),
        Song(id: "we-wish-you", title: "We Wish You a Merry Christmas", picture: "🎁", level: 3, beatsPerMinute: 126, melody: """
        We/G4/1 wish/C5/1 you/C5/0.5 a/D5/0.5 mer-/C5/0.5 ry/B4/0.5 Christ-/A4/1 mas,/A4/1
        we/A4/1 wish/D5/1 you/D5/0.5 a/E5/0.5 mer-/D5/0.5 ry/C5/0.5 Christ-/B4/1 mas,/G4/1
        we/G4/1 wish/E5/1 you/E5/0.5 a/F5/0.5 mer-/E5/0.5 ry/D5/0.5 Christ-/C5/1 mas/A4/1
        and/G4/0.5 a/G4/0.5 hap-/A4/1 py/D5/1 New/B4/1 Year!/C5/2
        """),
        Song(id: "silent-night", title: "Silent Night", picture: "🌙", level: 3, beatsPerMinute: 92, melody: """
        Si-/G4/1.5 _/A4/0.5 lent/G4/1 night,/E4/3 ho-/G4/1.5 _/A4/0.5 ly/G4/1 night,/E4/3
        all/D5/2 is/D5/1 calm,/B4/3 all/C5/2 is/C5/1 bright,/G4/3
        round/A4/2 yon/A4/1 vir-/C5/1.5 _/B4/0.5 gin/A4/1 mo-/G4/1.5 ther/A4/0.5 and/G4/1 child,/E4/3
        ho-/A4/2 ly/A4/1 in-/C5/1.5 fant/B4/0.5 so/A4/1 ten-/G4/1.5 der/A4/0.5 and/G4/1 mild,/E4/3
        sleep/D5/2 in/D5/1 hea-/F5/1.5 ven-/D5/0.5 ly/B4/1 peace,/C5/3 _/E5/3
        sleep/C5/1.5 _/G4/0.5 in/E4/1 hea-/G4/1.5 ven-/F4/0.5 ly/D4/1 peace./C4/3
        """),
        Song(id: "mary-lamb", title: "Mary Had a Little Lamb", picture: "🐑", level: 1, beatsPerMinute: 112, oneHandPosition: true, melody: """
        Ma-/E4/1 ry/D4/1 had/C4/1 a/D4/1 lit-/E4/1 tle/E4/1 lamb,/E4/2
        lit-/D4/1 tle/D4/1 lamb,/D4/2 lit-/E4/1 tle/G4/1 lamb,/G4/2
        Ma-/E4/1 ry/D4/1 had/C4/1 a/D4/1 lit-/E4/1 tle/E4/1 lamb,/E4/1 its/E4/1
        fleece/D4/1 was/D4/1 white/E4/1 as/D4/1 snow./C4/4
        """),
        Song(id: "twinkle", title: "Twinkle Twinkle Little Star", picture: "⭐️", level: 2, beatsPerMinute: 104, melody: """
        Twin-/C4/1 kle,/C4/1 twin-/G4/1 kle,/G4/1 lit-/A4/1 tle/A4/1 star,/G4/2
        how/F4/1 I/F4/1 won-/E4/1 der/E4/1 what/D4/1 you/D4/1 are!/C4/2
        Up/G4/1 a-/G4/1 bove/F4/1 the/F4/1 world/E4/1 so/E4/1 high,/D4/2
        like/G4/1 a/G4/1 dia-/F4/1 mond/F4/1 in/E4/1 the/E4/1 sky./D4/2
        Twin-/C4/1 kle,/C4/1 twin-/G4/1 kle,/G4/1 lit-/A4/1 tle/A4/1 star,/G4/2
        how/F4/1 I/F4/1 won-/E4/1 der/E4/1 what/D4/1 you/D4/1 are!/C4/2
        """),
    ]
}
