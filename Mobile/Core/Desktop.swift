extension Canvas {
    func mix(_ a: UInt32, _ b: UInt32, _ t: Int) -> UInt32 {
        let f = UInt32(t), g = 256 - f
        let rb: UInt32 = 0xff00ff, green: UInt32 = 0x00ff00
        return (((a & rb)*g + (b & rb)*f) >> 8 & rb)
            | (((a & green)*g + (b & green)*f) >> 8 & green)
    }

    func accent(_ theme: Int) -> UInt32 {
        theme == 0 ? 0xff936a : (theme == 1 ? 0x72eac6 : 0xe6a3ff)
    }

    // A procedurally drawn coastal landscape. No assets, fonts or GPU required.
    func sunrise(_ theme: Int) {
        let glow = accent(theme)
        let dusk: UInt32 = theme == 0 ? 0x714272 : (theme == 1 ? 0x17627f : 0x5449a4)
        for y in 0..<575 {
            let color: UInt32
            if y < 300 { color = mix(ink, dusk, y*256/300) }
            else if y < 436 { color = mix(dusk, glow, (y-300)*256/136) }
            else { color = mix(dusk, ink, (y-436)*256/139) }
            box(0,y,402,1,color)
        }
        var seed: UInt32 = 517
        for _ in 0..<88 {
            seed = seed &* 1664525 &+ 1013904223
            let x = Int(seed % 402), y = Int((seed >> 10) % 310)
            if (45...357).contains(x) && (71...240).contains(y) { continue }
            box(x,y,2,2,muted)
            if seed % 9 == 0 { box(x-3,y,8,2,white); box(x,y-3,2,8,white) }
        }
        box(124,267,154,154,0xffe6a8,77)
        for i in 0..<8 { box(120,342+i*10,162,1+i/2,mix(dusk,glow,85+i*19)) }
        for x in stride(from: 0, to: 402, by: 3) {
            let jag = (x*29 % 23)/5 + (x*11 % 19)/4
            let back = min(320+abs(x-58)*2/3, 307+abs(x-339)*4/5) + jag
            let near = min(353 + x/2, 350 + (402-x)*3/5) + jag
            if back < 436 { box(x,back,3,436-back,mix(ink,dusk,168)) }
            if near < 436 { box(x,near,3,436-near,mix(ink,dusk,65)) }
        }
        for i in 0..<48 {
            let width = 8 + (i*37 % 77)
            box(201 - width/2 + i*31%49-24,436+i*2,width,2,mix(glow,ink,i*5))
        }
        for x in stride(from: 0, to: 402, by: 3) {
            let coast = min(415 + x, 452 + (402-x)/2) + x*7%13
            if coast < 575 { box(x,coast,3,575-coast,ink) }
        }
    }

    func icon(_ i: Int, _ x: Int, _ color: UInt32) {
        box(x-36,603,72,72,color,19)
        switch i {
        case 0:
            box(x-20,621,40,40,ink,20)
            box(x-15,626,30,30,color,15)
            box(x-7,613,14,5,ink)
            box(x-2,631,4,12,ink)
            box(x,639,10,4,ink)
            text("CHRONO",x,691,2,white)
        case 1:
            box(x-16,620,32,8,ink,2)
            for j in 0..<6 { box(x-16+j%3*13,636+j/3*13,7,7,ink,2) }
            text("CALCUL",x,691,2,white)
        case 2:
            for j in 0..<3 {
                box(x-19,624+j*13,38,4,ink)
                box(x-14+j*19%26,620+j*13,10,12,ink,3)
            }
            text("THEMES",x,691,2,white)
        default:
            box(x-21,618,42,42,ink,21)
            box(x-3,626,6,6,color)
            box(x-3,637,6,15,color)
            text("INFOS",x,691,2,white)
        }
    }

    func draw(_ state: Phone, now: UInt64, utc: UInt32, hosted: Bool) {
        let tint = accent(state.theme)
        box(0,0,402,874,ink)
        if state.page == .asleep {
            sunrise(state.theme)
            let minutes = Int(utc / 60) % 1440
            number(minutes / 60,171,140,10,white,digits:2)
            text(":",201,140,10,white)
            number(minutes % 60,341,140,10,white,digits:2)
            text(state.timer.alert ? "MINUTEUR TERMINE" : "VEILLE",201,635,3,tint)
            text("TOUCHER POUR REVENIR",201,767,2,white)
            return
        }
        if state.page == .home {
            sunrise(state.theme)
            text("KERNEL XNU",201,96,2,white)
            let minutes = Int(utc / 60) % 1440
            number(minutes / 60,171,140,10,white,digits:2)
            text(":",201,140,10,white)
            number(minutes % 60,341,140,10,white,digits:2)
            text("UTC",201,231,2,white)
            box(10,508,122,52,panel,24)
            box(270,508,122,52,panel,24)
            box(140,508,122,52,panel,24)
            text("NOTES",201,527,2,white)
            text("MINUTEUR",71,527,2,white)
            text("ALERTES",331,527,2,state.timer.alert ? tint : white)
            icon(0,63,tint)
            icon(1,155,0xffdc90)
            icon(2,247,0x88e3d3)
            icon(3,339,0xb7baff)
        } else {
            text("KERNEL XNU",201,96,2,muted)
        }
        switch state.page {
        case .memo: memo(state.memo,tint:tint)
        case .timer:
            text("MINUTEUR",201,163,5,white)
            let seconds = Int((state.timer.remaining + 999) / 1000)
            number(seconds / 60,180,254,8,white,digits:2)
            text(":",201,254,8,tint)
            number(seconds % 60,310,254,8,white,digits:2)
            if state.timer.deadline == nil {
                box(30,355,165,80,panel,16)
                box(207,355,165,80,panel,16)
                text("-10 S",112,383,3,white)
                text("+10 S",289,383,3,white)
            }
            box(30,460,165,80,tint,16)
            box(207,460,165,80,panel,16)
            text(state.timer.deadline == nil ? "DEPART" : "PAUSE",112,489,3,ink)
            text("RESET",289,489,3,white)
        case .alerts:
            text("ALERTES",201,163,5,white)
            box(26,285,350,120,panel,22)
            text("MINUTEUR",201,310,3,tint)
            text(state.timer.alert ? "TERMINE" : (state.timer.deadline == nil ? "INACTIF" : "EN COURS"),201,362,2,white)
        case .clock:
            text("CHRONO",201,163,5,white)
            let tenths = Int(state.elapsed(now)/100)
            number(tenths/600 % 100,133,330,7,white,digits:2)
            text(":",154,330,7,white)
            number(tenths/10 % 60,250,330,7,white,digits:2)
            text(".",270,330,7,tint)
            number(tenths % 10,330,330,7,tint)
            box(30,460,165,80,tint,16)
            box(207,460,165,80,panel,16)
            text(state.started == nil ? "DEPART" : "PAUSE",112,489,3,ink)
            text("ZERO",289,489,3,white)
        case .calculator:
            text("CALCUL ENTIER",201,154,3,muted)
            if state.calc.error { text("ERREUR",201,220,5,tint) }
            else { number(state.calc.value,362,220,6,white) }
            for i in 0..<16 {
                let x = 29 + (i%4)*88, y = 316 + (i/4)*96
                let key = Calculator.at(i)
                let selected = state.calc.operation == key && key >= 12
                box(x,y,80,88,selected ? white : (key >= 11 ? tint : panel),16)
                let symbols: StaticString = "0123456789C=+-X/"
                letter(symbols.utf8Start[key],x+30,y+30,4,key >= 11 ? ink : white)
            }
        case .palette:
            text("THEMES",201,163,5,white)
            for i in 0..<3 {
                let y = 270+i*100
                box(30,y,342,86,state.theme == i ? white : panel,16)
                box(53,y+21,44,44,accent(i),22)
                let label: StaticString = i == 0 ? "AURORE" : (i == 1 ? "LAGON" : "IRIS")
                text(label,212,y+32,3,state.theme == i ? ink : white)
            }
        case .system:
            text("SYSTEME",201,163,5,white)
            text("VERSION 0.2",201,269,3,tint)
            text(hosted ? "APPLI IOS" : "QEMU ARM64",201,351,3,white)
            text(hosted ? "SWIFT" : "EMBEDDED SWIFT",201,400,3,white)
            text("402 X 874",201,449,3,white)
            text(hosted ? "RENDU PARTAGE" : "XNU BOOT VIDEO",201,498,3,white)
            text(state.hasStorage ? "VIRTIO DISK" : "RAM",201,547,3,white)
        default: break
        }
        if state.timer.alert {
            box(34,24,334,62,tint,25)
            text("MINUTEUR TERMINE",201,48,2,ink)
        }
        box(100,758,202,56,panel,28)
        text(state.page == .home ? "VEILLE" : "ACCUEIL",201,779,2,white)
    }
}
