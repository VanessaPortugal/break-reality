-- BR009 R01: isolated replacement of P09 HUD only. No server authority changes.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local Input=game:GetService("UserInputService")
local player=Players.LocalPlayer
local shared=RS:WaitForChild("BreakReality")
local P=require(shared:WaitForChild("PresentationRules"))
local Controls=require(shared:WaitForChild("ControlConfig"))
local World=require(shared:WaitForChild("WorldConfig"))
local remote=shared:WaitForChild("BR_InventoryAction")
local spec=Http:JSONDecode([====[{
  "palette": {
    "bg": "#101D36",
    "panel": "#182D50",
    "edge": "#577DA4",
    "white": "#F5F8FF",
    "muted": "#B1C5DF",
    "cyan": "#39E9FF",
    "gold": "#FFC65C",
    "violet": "#B78AFF",
    "green": "#50F4B3",
    "orange": "#FFAD57"
  },
  "layouts": {
    "desktop": {
      "width": 1280,
      "height": 720,
      "widgets": [
        {
          "id": "profile",
          "kind": "panel",
          "box": [
            20,
            18,
            290,
            82
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "avatarFrame",
          "kind": "panel",
          "box": [
            28,
            26,
            64,
            64
          ],
          "bg": "#243D62",
          "edge": "#39E9FF",
          "radius": 9,
          "group": "hud"
        },
        {
          "id": "avatar",
          "kind": "image",
          "box": [
            31,
            29,
            58,
            58
          ],
          "asset": "avatar",
          "group": "hud"
        },
        {
          "id": "avatarFallback",
          "kind": "text",
          "box": [
            30,
            28,
            60,
            60
          ],
          "text": "YOU",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "player",
          "kind": "text",
          "box": [
            102,
            24,
            200,
            17
          ],
          "text": "RESEARCHER",
          "size": 13,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "level",
          "kind": "text",
          "box": [
            102,
            41,
            200,
            22
          ],
          "text": "LEVEL 02",
          "size": 18,
          "color": "#F5F8FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "xpTrack",
          "kind": "panel",
          "box": [
            102,
            77,
            200,
            7
          ],
          "bg": "#080F23",
          "edge": "#334C6B",
          "radius": 4,
          "group": "hud"
        },
        {
          "id": "xpFill",
          "kind": "panel",
          "box": [
            102,
            77,
            120.0,
            7
          ],
          "bg": "#39E9FF",
          "edge": "#39E9FF",
          "radius": 4,
          "group": "hud"
        },
        {
          "id": "xp",
          "kind": "text",
          "box": [
            102,
            84,
            200,
            13
          ],
          "text": "160 / 200 XP",
          "size": 10,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "zonePanel",
          "kind": "panel",
          "box": [
            940,
            18,
            320,
            68
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "region",
          "kind": "text",
          "box": [
            950,
            23,
            300,
            20
          ],
          "text": "SECTOR ZERO / LAB",
          "size": 15,
          "color": "#39E9FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "credits",
          "kind": "text",
          "box": [
            950,
            44,
            300,
            18
          ],
          "text": "RESEARCH CREDITS  •  35",
          "size": 14,
          "color": "#FFC65C",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "station",
          "kind": "text",
          "box": [
            950,
            63,
            300,
            16
          ],
          "text": "STATION 01  /  1 OF 2 APPLIED",
          "size": 13,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "menu",
          "kind": "button",
          "box": [
            20,
            250,
            112,
            37
          ],
          "text": "MENU",
          "size": 14,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "research",
          "kind": "button",
          "box": [
            20,
            291,
            112,
            37
          ],
          "text": "RESEARCH",
          "size": 14,
          "bg": "#182D50",
          "edge": "#FFC65C",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "guide",
          "kind": "button",
          "box": [
            20,
            332,
            112,
            37
          ],
          "text": "GUIDE",
          "size": 14,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Halo",
          "kind": "panel",
          "box": [
            450,
            563,
            124,
            126
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": true
        },
        {
          "id": "slot1",
          "kind": "button",
          "box": [
            453,
            566,
            118,
            120
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#50F4B3",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Top",
          "kind": "panel",
          "box": [
            463,
            572,
            98,
            3
          ],
          "bg": "#50F4B3",
          "edge": "#50F4B3",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot1Icon",
          "kind": "image",
          "box": [
            461,
            576,
            102,
            84
          ],
          "asset": "Elasticity",
          "group": "hud"
        },
        {
          "id": "slot1Missing",
          "kind": "text",
          "box": [
            459,
            578,
            106,
            83
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot1Name",
          "kind": "text",
          "box": [
            455,
            655,
            114,
            15
          ],
          "text": "ELASTICITY",
          "size": 12,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1State",
          "kind": "text",
          "box": [
            455,
            670,
            114,
            13
          ],
          "text": "SELECTED",
          "size": 11,
          "color": "#39E9FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Shade",
          "kind": "panel",
          "box": [
            458,
            576,
            108,
            78
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": false,
          "alpha": 0.88
        },
        {
          "id": "slot1Timer",
          "kind": "text",
          "box": [
            458,
            576,
            108,
            78
          ],
          "text": "LOCKED",
          "size": 12,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2Halo",
          "kind": "panel",
          "box": [
            578,
            563,
            124,
            126
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2",
          "kind": "button",
          "box": [
            581,
            566,
            118,
            120
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#B78AFF",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2Top",
          "kind": "panel",
          "box": [
            591,
            572,
            98,
            3
          ],
          "bg": "#B78AFF",
          "edge": "#B78AFF",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot2Icon",
          "kind": "image",
          "box": [
            589,
            576,
            102,
            84
          ],
          "asset": "Antigravity",
          "group": "hud"
        },
        {
          "id": "slot2Missing",
          "kind": "text",
          "box": [
            587,
            578,
            106,
            83
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2Name",
          "kind": "text",
          "box": [
            583,
            655,
            114,
            15
          ],
          "text": "ANTIGRAVITY",
          "size": 12,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2State",
          "kind": "text",
          "box": [
            583,
            670,
            114,
            13
          ],
          "text": "AVAILABLE",
          "size": 11,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2Shade",
          "kind": "panel",
          "box": [
            586,
            576,
            108,
            78
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": false,
          "alpha": 0.88
        },
        {
          "id": "slot2Timer",
          "kind": "text",
          "box": [
            586,
            576,
            108,
            78
          ],
          "text": "LOCKED",
          "size": 12,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3Halo",
          "kind": "panel",
          "box": [
            706,
            563,
            124,
            126
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3",
          "kind": "button",
          "box": [
            709,
            566,
            118,
            120
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#FFAD57",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3Top",
          "kind": "panel",
          "box": [
            719,
            572,
            98,
            3
          ],
          "bg": "#FFAD57",
          "edge": "#FFAD57",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot3Icon",
          "kind": "image",
          "box": [
            717,
            576,
            102,
            84
          ],
          "asset": "Propulsion",
          "group": "hud"
        },
        {
          "id": "slot3Missing",
          "kind": "text",
          "box": [
            715,
            578,
            106,
            83
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3Name",
          "kind": "text",
          "box": [
            711,
            655,
            114,
            15
          ],
          "text": "PROPULSION",
          "size": 12,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3State",
          "kind": "text",
          "box": [
            711,
            670,
            114,
            13
          ],
          "text": "LOCKED",
          "size": 11,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3Shade",
          "kind": "panel",
          "box": [
            714,
            576,
            108,
            78
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": true,
          "alpha": 0.88
        },
        {
          "id": "slot3Timer",
          "kind": "text",
          "box": [
            714,
            576,
            108,
            78
          ],
          "text": "LOCKED",
          "size": 12,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": true
        },
        {
          "id": "comboPanel",
          "kind": "panel",
          "box": [
            520.0,
            523,
            240,
            35
          ],
          "bg": "#142744",
          "edge": "#B78AFF",
          "radius": 8,
          "group": "hud",
          "visible": false
        },
        {
          "id": "comboIcon",
          "kind": "image",
          "box": [
            525.0,
            526,
            29,
            29
          ],
          "asset": "Antigravity+Elasticity",
          "group": "hud",
          "visible": false
        },
        {
          "id": "comboText",
          "kind": "text",
          "box": [
            560.0,
            525,
            195,
            31
          ],
          "text": "COMBINATION  /  FLOATING JUMP",
          "size": 10,
          "color": "#B78AFF",
          "align": "left",
          "group": "hud",
          "visible": false
        },
        {
          "id": "statusPanel",
          "kind": "panel",
          "box": [
            924,
            100,
            336,
            64
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "statusTitle",
          "kind": "text",
          "box": [
            934,
            104,
            316,
            16
          ],
          "text": "EXPERIMENT STATUS",
          "size": 11,
          "color": "#39E9FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "status",
          "kind": "text",
          "box": [
            934,
            120,
            316,
            41
          ],
          "text": "Apply the selected property at your station.",
          "size": 14,
          "color": "#F5F8FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "veil",
          "kind": "panel",
          "box": [
            0,
            0,
            1280,
            720
          ],
          "bg": "#080F20",
          "edge": "#080F20",
          "radius": 0,
          "group": "menu",
          "alpha": 0.86
        },
        {
          "id": "menuPanel",
          "kind": "panel",
          "box": [
            424,
            130,
            432,
            460
          ],
          "bg": "#111F39",
          "edge": "#FFC65C",
          "radius": 16,
          "group": "menu"
        },
        {
          "id": "brand",
          "kind": "text",
          "box": [
            442,
            142,
            396,
            20
          ],
          "text": "PLAY VOLTAGE!  /  SECTOR ZERO",
          "size": 12,
          "color": "#39E9FF",
          "align": "center",
          "group": "menu"
        },
        {
          "id": "menuTitle",
          "kind": "text",
          "box": [
            442,
            164,
            396,
            138
          ],
          "text": "BREAK REALITY",
          "size": 36,
          "color": "#F5F8FF",
          "align": "center",
          "group": "menu",
          "visible": false
        },
        {
          "id": "menuLogo",
          "kind": "image",
          "box": [
            442,
            164,
            396,
            138
          ],
          "asset": "Logo",
          "group": "menu"
        },
        {
          "id": "menuSubtitle",
          "kind": "text",
          "box": [
            442,
            303,
            396,
            27
          ],
          "text": "Discover. Extract. Combine.",
          "size": 14,
          "color": "#B1C5DF",
          "align": "center",
          "group": "menu"
        },
        {
          "id": "continue",
          "kind": "button",
          "box": [
            448,
            336,
            384,
            45
          ],
          "text": "CONTINUE",
          "size": 15,
          "bg": "#17667E",
          "edge": "#39E9FF",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "settings",
          "kind": "button",
          "box": [
            448,
            389,
            384,
            45
          ],
          "text": "SETTINGS",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "how",
          "kind": "button",
          "box": [
            448,
            442,
            384,
            45
          ],
          "text": "HOW TO PLAY",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "quality",
          "kind": "button",
          "box": [
            448,
            336,
            384,
            45
          ],
          "text": "GRAPHICS: HIGH",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "settings"
        },
        {
          "id": "motion",
          "kind": "button",
          "box": [
            448,
            389,
            384,
            45
          ],
          "text": "REDUCED MOTION: OFF",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "settings"
        },
        {
          "id": "helpText",
          "kind": "text",
          "box": [
            448,
            336,
            384,
            108
          ],
          "text": "Explore the colored cores. E: extract / apply. F: activate. R: reset. B: research. M: menu. Touch: use prompts and buttons. Native camera and movement stay unchanged.",
          "size": 13,
          "color": "#F5F8FF",
          "align": "left",
          "group": "help"
        },
        {
          "id": "back",
          "kind": "button",
          "box": [
            448,
            442,
            384,
            45
          ],
          "text": "BACK",
          "size": 14,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "sub"
        },
        {
          "id": "quests",
          "kind": "button",
          "box": [
            20,
            373,
            112,
            37
          ],
          "text": "QUESTS",
          "size": 14,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        }
      ],
      "tutorial": [
        640,
        68,
        360,
        86
      ]
    },
    "landscape": {
      "width": 844,
      "height": 390,
      "widgets": [
        {
          "id": "profile",
          "kind": "panel",
          "box": [
            12,
            9,
            220,
            68
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "avatarFrame",
          "kind": "panel",
          "box": [
            20,
            17,
            50,
            50
          ],
          "bg": "#243D62",
          "edge": "#39E9FF",
          "radius": 9,
          "group": "hud"
        },
        {
          "id": "avatar",
          "kind": "image",
          "box": [
            23,
            20,
            44,
            44
          ],
          "asset": "avatar",
          "group": "hud"
        },
        {
          "id": "avatarFallback",
          "kind": "text",
          "box": [
            22,
            19,
            46,
            46
          ],
          "text": "YOU",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "player",
          "kind": "text",
          "box": [
            80,
            15,
            144,
            17
          ],
          "text": "RESEARCHER",
          "size": 11,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "level",
          "kind": "text",
          "box": [
            80,
            32,
            144,
            22
          ],
          "text": "LEVEL 02",
          "size": 16,
          "color": "#F5F8FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "xpTrack",
          "kind": "panel",
          "box": [
            80,
            54,
            144,
            7
          ],
          "bg": "#080F23",
          "edge": "#334C6B",
          "radius": 4,
          "group": "hud"
        },
        {
          "id": "xpFill",
          "kind": "panel",
          "box": [
            80,
            54,
            86.39999999999999,
            7
          ],
          "bg": "#39E9FF",
          "edge": "#39E9FF",
          "radius": 4,
          "group": "hud"
        },
        {
          "id": "xp",
          "kind": "text",
          "box": [
            80,
            61,
            144,
            13
          ],
          "text": "160 / 200 XP",
          "size": 10,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "zonePanel",
          "kind": "panel",
          "box": [
            602,
            9,
            230,
            65
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "region",
          "kind": "text",
          "box": [
            612,
            14,
            210,
            20
          ],
          "text": "SECTOR ZERO / LAB",
          "size": 13,
          "color": "#39E9FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "credits",
          "kind": "text",
          "box": [
            612,
            35,
            210,
            18
          ],
          "text": "RESEARCH CREDITS  •  35",
          "size": 12,
          "color": "#FFC65C",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "station",
          "kind": "text",
          "box": [
            612,
            54,
            210,
            16
          ],
          "text": "STATION 01  /  1 OF 2 APPLIED",
          "size": 11,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "menu",
          "kind": "button",
          "box": [
            289,
            9,
            62,
            44
          ],
          "text": "MENU",
          "size": 12,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "research",
          "kind": "button",
          "box": [
            355,
            9,
            62,
            44
          ],
          "text": "RESEARCH",
          "size": 12,
          "bg": "#182D50",
          "edge": "#FFC65C",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "guide",
          "kind": "button",
          "box": [
            421,
            9,
            62,
            44
          ],
          "text": "GUIDE",
          "size": 12,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Halo",
          "kind": "panel",
          "box": [
            271,
            281,
            98,
            97
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": true
        },
        {
          "id": "slot1",
          "kind": "button",
          "box": [
            274,
            284,
            92,
            91
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#50F4B3",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Top",
          "kind": "panel",
          "box": [
            284,
            290,
            72,
            3
          ],
          "bg": "#50F4B3",
          "edge": "#50F4B3",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot1Icon",
          "kind": "image",
          "box": [
            282,
            294,
            76,
            55
          ],
          "asset": "Elasticity",
          "group": "hud"
        },
        {
          "id": "slot1Missing",
          "kind": "text",
          "box": [
            280,
            296,
            80,
            54
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot1Name",
          "kind": "text",
          "box": [
            276,
            344,
            88,
            15
          ],
          "text": "ELASTICITY",
          "size": 10,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1State",
          "kind": "text",
          "box": [
            276,
            359,
            88,
            13
          ],
          "text": "SELECTED",
          "size": 9,
          "color": "#39E9FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Shade",
          "kind": "panel",
          "box": [
            279,
            294,
            82,
            49
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": false,
          "alpha": 0.88
        },
        {
          "id": "slot1Timer",
          "kind": "text",
          "box": [
            279,
            294,
            82,
            49
          ],
          "text": "LOCKED",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2Halo",
          "kind": "panel",
          "box": [
            373,
            281,
            98,
            97
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2",
          "kind": "button",
          "box": [
            376,
            284,
            92,
            91
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#B78AFF",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2Top",
          "kind": "panel",
          "box": [
            386,
            290,
            72,
            3
          ],
          "bg": "#B78AFF",
          "edge": "#B78AFF",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot2Icon",
          "kind": "image",
          "box": [
            384,
            294,
            76,
            55
          ],
          "asset": "Antigravity",
          "group": "hud"
        },
        {
          "id": "slot2Missing",
          "kind": "text",
          "box": [
            382,
            296,
            80,
            54
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2Name",
          "kind": "text",
          "box": [
            378,
            344,
            88,
            15
          ],
          "text": "ANTIGRAVITY",
          "size": 10,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2State",
          "kind": "text",
          "box": [
            378,
            359,
            88,
            13
          ],
          "text": "AVAILABLE",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2Shade",
          "kind": "panel",
          "box": [
            381,
            294,
            82,
            49
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": false,
          "alpha": 0.88
        },
        {
          "id": "slot2Timer",
          "kind": "text",
          "box": [
            381,
            294,
            82,
            49
          ],
          "text": "LOCKED",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3Halo",
          "kind": "panel",
          "box": [
            475,
            281,
            98,
            97
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3",
          "kind": "button",
          "box": [
            478,
            284,
            92,
            91
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#FFAD57",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3Top",
          "kind": "panel",
          "box": [
            488,
            290,
            72,
            3
          ],
          "bg": "#FFAD57",
          "edge": "#FFAD57",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot3Icon",
          "kind": "image",
          "box": [
            486,
            294,
            76,
            55
          ],
          "asset": "Propulsion",
          "group": "hud"
        },
        {
          "id": "slot3Missing",
          "kind": "text",
          "box": [
            484,
            296,
            80,
            54
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3Name",
          "kind": "text",
          "box": [
            480,
            344,
            88,
            15
          ],
          "text": "PROPULSION",
          "size": 10,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3State",
          "kind": "text",
          "box": [
            480,
            359,
            88,
            13
          ],
          "text": "LOCKED",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3Shade",
          "kind": "panel",
          "box": [
            483,
            294,
            82,
            49
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": true,
          "alpha": 0.88
        },
        {
          "id": "slot3Timer",
          "kind": "text",
          "box": [
            483,
            294,
            82,
            49
          ],
          "text": "LOCKED",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": true
        },
        {
          "id": "comboPanel",
          "kind": "panel",
          "box": [
            313.0,
            241,
            218,
            35
          ],
          "bg": "#142744",
          "edge": "#B78AFF",
          "radius": 8,
          "group": "hud",
          "visible": false
        },
        {
          "id": "comboIcon",
          "kind": "image",
          "box": [
            318.0,
            244,
            29,
            29
          ],
          "asset": "Antigravity+Elasticity",
          "group": "hud",
          "visible": false
        },
        {
          "id": "comboText",
          "kind": "text",
          "box": [
            353.0,
            243,
            173,
            31
          ],
          "text": "COMBINATION  /  FLOATING JUMP",
          "size": 10,
          "color": "#B78AFF",
          "align": "left",
          "group": "hud",
          "visible": false
        },
        {
          "id": "statusPanel",
          "kind": "panel",
          "box": [
            598,
            82,
            234,
            56
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "statusTitle",
          "kind": "text",
          "box": [
            608,
            86,
            214,
            16
          ],
          "text": "EXPERIMENT STATUS",
          "size": 11,
          "color": "#39E9FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "status",
          "kind": "text",
          "box": [
            608,
            102,
            214,
            33
          ],
          "text": "Apply the selected property at your station.",
          "size": 12,
          "color": "#F5F8FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "veil",
          "kind": "panel",
          "box": [
            0,
            0,
            844,
            390
          ],
          "bg": "#080F20",
          "edge": "#080F20",
          "radius": 0,
          "group": "menu",
          "alpha": 0.86
        },
        {
          "id": "menuPanel",
          "kind": "panel",
          "box": [
            252,
            20,
            340,
            350
          ],
          "bg": "#111F39",
          "edge": "#FFC65C",
          "radius": 16,
          "group": "menu"
        },
        {
          "id": "brand",
          "kind": "text",
          "box": [
            270,
            32,
            304,
            20
          ],
          "text": "PLAY VOLTAGE!  /  SECTOR ZERO",
          "size": 12,
          "color": "#39E9FF",
          "align": "center",
          "group": "menu"
        },
        {
          "id": "menuTitle",
          "kind": "text",
          "box": [
            270,
            54,
            304,
            80
          ],
          "text": "BREAK REALITY",
          "size": 29,
          "color": "#F5F8FF",
          "align": "center",
          "group": "menu",
          "visible": false
        },
        {
          "id": "menuLogo",
          "kind": "image",
          "box": [
            270,
            54,
            304,
            80
          ],
          "asset": "Logo",
          "group": "menu"
        },
        {
          "id": "menuSubtitle",
          "kind": "text",
          "box": [
            270,
            135,
            304,
            27
          ],
          "text": "Discover. Extract. Combine.",
          "size": 14,
          "color": "#B1C5DF",
          "align": "center",
          "group": "menu"
        },
        {
          "id": "continue",
          "kind": "button",
          "box": [
            276,
            168,
            292,
            45
          ],
          "text": "CONTINUE",
          "size": 15,
          "bg": "#17667E",
          "edge": "#39E9FF",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "settings",
          "kind": "button",
          "box": [
            276,
            221,
            292,
            45
          ],
          "text": "SETTINGS",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "how",
          "kind": "button",
          "box": [
            276,
            274,
            292,
            45
          ],
          "text": "HOW TO PLAY",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "quality",
          "kind": "button",
          "box": [
            276,
            168,
            292,
            45
          ],
          "text": "GRAPHICS: HIGH",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "settings"
        },
        {
          "id": "motion",
          "kind": "button",
          "box": [
            276,
            221,
            292,
            45
          ],
          "text": "REDUCED MOTION: OFF",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "settings"
        },
        {
          "id": "helpText",
          "kind": "text",
          "box": [
            276,
            168,
            292,
            108
          ],
          "text": "Explore the colored cores. E: extract / apply. F: activate. R: reset. B: research. M: menu. Touch: use prompts and buttons. Native camera and movement stay unchanged.",
          "size": 13,
          "color": "#F5F8FF",
          "align": "left",
          "group": "help"
        },
        {
          "id": "back",
          "kind": "button",
          "box": [
            276,
            274,
            292,
            45
          ],
          "text": "BACK",
          "size": 14,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "sub"
        },
        {
          "id": "quests",
          "kind": "button",
          "box": [
            487,
            9,
            62,
            44
          ],
          "text": "QUESTS",
          "size": 12,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        }
      ],
      "tutorial": [
        422,
        66,
        280,
        86
      ]
    },
    "portrait": {
      "width": 390,
      "height": 844,
      "widgets": [
        {
          "id": "profile",
          "kind": "panel",
          "box": [
            10,
            12,
            188,
            70
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "avatarFrame",
          "kind": "panel",
          "box": [
            18,
            20,
            52,
            52
          ],
          "bg": "#243D62",
          "edge": "#39E9FF",
          "radius": 9,
          "group": "hud"
        },
        {
          "id": "avatar",
          "kind": "image",
          "box": [
            21,
            23,
            46,
            46
          ],
          "asset": "avatar",
          "group": "hud"
        },
        {
          "id": "avatarFallback",
          "kind": "text",
          "box": [
            20,
            22,
            48,
            48
          ],
          "text": "YOU",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "player",
          "kind": "text",
          "box": [
            80,
            18,
            110,
            17
          ],
          "text": "RESEARCHER",
          "size": 11,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "level",
          "kind": "text",
          "box": [
            80,
            35,
            110,
            22
          ],
          "text": "LEVEL 02",
          "size": 16,
          "color": "#F5F8FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "xpTrack",
          "kind": "panel",
          "box": [
            80,
            59,
            110,
            7
          ],
          "bg": "#080F23",
          "edge": "#334C6B",
          "radius": 4,
          "group": "hud"
        },
        {
          "id": "xpFill",
          "kind": "panel",
          "box": [
            80,
            59,
            66.0,
            7
          ],
          "bg": "#39E9FF",
          "edge": "#39E9FF",
          "radius": 4,
          "group": "hud"
        },
        {
          "id": "xp",
          "kind": "text",
          "box": [
            80,
            66,
            110,
            13
          ],
          "text": "160 / 200 XP",
          "size": 10,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "zonePanel",
          "kind": "panel",
          "box": [
            204,
            12,
            176,
            70
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "region",
          "kind": "text",
          "box": [
            214,
            17,
            156,
            20
          ],
          "text": "SECTOR ZERO / LAB",
          "size": 13,
          "color": "#39E9FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "credits",
          "kind": "text",
          "box": [
            214,
            38,
            156,
            18
          ],
          "text": "CREDITS  •  35",
          "size": 12,
          "color": "#FFC65C",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "station",
          "kind": "text",
          "box": [
            214,
            57,
            156,
            16
          ],
          "text": "STATION 01  /  1/2",
          "size": 11,
          "color": "#B1C5DF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "menu",
          "kind": "button",
          "box": [
            57,
            93,
            65,
            46
          ],
          "text": "MENU",
          "size": 12,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "research",
          "kind": "button",
          "box": [
            126,
            93,
            65,
            46
          ],
          "text": "RESEARCH",
          "size": 12,
          "bg": "#182D50",
          "edge": "#FFC65C",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "guide",
          "kind": "button",
          "box": [
            195,
            93,
            65,
            46
          ],
          "text": "GUIDE",
          "size": 12,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Halo",
          "kind": "panel",
          "box": [
            45,
            672,
            94,
            108
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": true
        },
        {
          "id": "slot1",
          "kind": "button",
          "box": [
            48,
            675,
            88,
            102
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#50F4B3",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Top",
          "kind": "panel",
          "box": [
            58,
            681,
            68,
            3
          ],
          "bg": "#50F4B3",
          "edge": "#50F4B3",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot1Icon",
          "kind": "image",
          "box": [
            56,
            685,
            72,
            66
          ],
          "asset": "Elasticity",
          "group": "hud"
        },
        {
          "id": "slot1Missing",
          "kind": "text",
          "box": [
            54,
            687,
            76,
            65
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot1Name",
          "kind": "text",
          "box": [
            50,
            746,
            84,
            15
          ],
          "text": "ELASTICITY",
          "size": 10,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1State",
          "kind": "text",
          "box": [
            50,
            761,
            84,
            13
          ],
          "text": "SELECTED",
          "size": 9,
          "color": "#39E9FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot1Shade",
          "kind": "panel",
          "box": [
            53,
            685,
            78,
            60
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": false,
          "alpha": 0.88
        },
        {
          "id": "slot1Timer",
          "kind": "text",
          "box": [
            53,
            685,
            78,
            60
          ],
          "text": "LOCKED",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2Halo",
          "kind": "panel",
          "box": [
            148,
            672,
            94,
            108
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2",
          "kind": "button",
          "box": [
            151,
            675,
            88,
            102
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#B78AFF",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2Top",
          "kind": "panel",
          "box": [
            161,
            681,
            68,
            3
          ],
          "bg": "#B78AFF",
          "edge": "#B78AFF",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot2Icon",
          "kind": "image",
          "box": [
            159,
            685,
            72,
            66
          ],
          "asset": "Antigravity",
          "group": "hud"
        },
        {
          "id": "slot2Missing",
          "kind": "text",
          "box": [
            157,
            687,
            76,
            65
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot2Name",
          "kind": "text",
          "box": [
            153,
            746,
            84,
            15
          ],
          "text": "ANTIGRAVITY",
          "size": 10,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2State",
          "kind": "text",
          "box": [
            153,
            761,
            84,
            13
          ],
          "text": "AVAILABLE",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot2Shade",
          "kind": "panel",
          "box": [
            156,
            685,
            78,
            60
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": false,
          "alpha": 0.88
        },
        {
          "id": "slot2Timer",
          "kind": "text",
          "box": [
            156,
            685,
            78,
            60
          ],
          "text": "LOCKED",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3Halo",
          "kind": "panel",
          "box": [
            251,
            672,
            94,
            108
          ],
          "bg": "#1D4766",
          "edge": "#39E9FF",
          "radius": 13,
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3",
          "kind": "button",
          "box": [
            254,
            675,
            88,
            102
          ],
          "text": "",
          "size": 14,
          "bg": "#1B3154",
          "edge": "#FFAD57",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3Top",
          "kind": "panel",
          "box": [
            264,
            681,
            68,
            3
          ],
          "bg": "#FFAD57",
          "edge": "#FFAD57",
          "radius": 2,
          "group": "hud"
        },
        {
          "id": "slot3Icon",
          "kind": "image",
          "box": [
            262,
            685,
            72,
            66
          ],
          "asset": "Propulsion",
          "group": "hud"
        },
        {
          "id": "slot3Missing",
          "kind": "text",
          "box": [
            260,
            687,
            76,
            65
          ],
          "text": "ART\nPENDING",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": false
        },
        {
          "id": "slot3Name",
          "kind": "text",
          "box": [
            256,
            746,
            84,
            15
          ],
          "text": "PROPULSION",
          "size": 10,
          "color": "#F5F8FF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3State",
          "kind": "text",
          "box": [
            256,
            761,
            84,
            13
          ],
          "text": "LOCKED",
          "size": 9,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud"
        },
        {
          "id": "slot3Shade",
          "kind": "panel",
          "box": [
            259,
            685,
            78,
            60
          ],
          "bg": "#0B1428",
          "edge": "#344968",
          "radius": 7,
          "group": "hud",
          "visible": true,
          "alpha": 0.88
        },
        {
          "id": "slot3Timer",
          "kind": "text",
          "box": [
            259,
            685,
            78,
            60
          ],
          "text": "LOCKED",
          "size": 10,
          "color": "#B1C5DF",
          "align": "center",
          "group": "hud",
          "visible": true
        },
        {
          "id": "comboPanel",
          "kind": "panel",
          "box": [
            86.0,
            632,
            218,
            35
          ],
          "bg": "#142744",
          "edge": "#B78AFF",
          "radius": 8,
          "group": "hud",
          "visible": false
        },
        {
          "id": "comboIcon",
          "kind": "image",
          "box": [
            91.0,
            635,
            29,
            29
          ],
          "asset": "Antigravity+Elasticity",
          "group": "hud",
          "visible": false
        },
        {
          "id": "comboText",
          "kind": "text",
          "box": [
            126.0,
            634,
            173,
            31
          ],
          "text": "COMBINATION  /  FLOATING JUMP",
          "size": 10,
          "color": "#B78AFF",
          "align": "left",
          "group": "hud",
          "visible": false
        },
        {
          "id": "statusPanel",
          "kind": "panel",
          "box": [
            10,
            153,
            370,
            58
          ],
          "bg": "#101D36",
          "edge": "#577DA4",
          "radius": 10,
          "group": "hud"
        },
        {
          "id": "statusTitle",
          "kind": "text",
          "box": [
            20,
            157,
            350,
            16
          ],
          "text": "EXPERIMENT STATUS",
          "size": 11,
          "color": "#39E9FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "status",
          "kind": "text",
          "box": [
            20,
            173,
            350,
            35
          ],
          "text": "Apply the selected property at your station.",
          "size": 12,
          "color": "#F5F8FF",
          "align": "left",
          "group": "hud"
        },
        {
          "id": "veil",
          "kind": "panel",
          "box": [
            0,
            0,
            390,
            844
          ],
          "bg": "#080F20",
          "edge": "#080F20",
          "radius": 0,
          "group": "menu",
          "alpha": 0.86
        },
        {
          "id": "menuPanel",
          "kind": "panel",
          "box": [
            20,
            230,
            350,
            350
          ],
          "bg": "#111F39",
          "edge": "#FFC65C",
          "radius": 16,
          "group": "menu"
        },
        {
          "id": "brand",
          "kind": "text",
          "box": [
            38,
            242,
            314,
            20
          ],
          "text": "PLAY VOLTAGE!  /  SECTOR ZERO",
          "size": 12,
          "color": "#39E9FF",
          "align": "center",
          "group": "menu"
        },
        {
          "id": "menuTitle",
          "kind": "text",
          "box": [
            38,
            264,
            314,
            80
          ],
          "text": "BREAK REALITY",
          "size": 29,
          "color": "#F5F8FF",
          "align": "center",
          "group": "menu",
          "visible": false
        },
        {
          "id": "menuLogo",
          "kind": "image",
          "box": [
            38,
            264,
            314,
            80
          ],
          "asset": "Logo",
          "group": "menu"
        },
        {
          "id": "menuSubtitle",
          "kind": "text",
          "box": [
            38,
            345,
            314,
            27
          ],
          "text": "Discover. Extract. Combine.",
          "size": 14,
          "color": "#B1C5DF",
          "align": "center",
          "group": "menu"
        },
        {
          "id": "continue",
          "kind": "button",
          "box": [
            44,
            378,
            302,
            45
          ],
          "text": "CONTINUE",
          "size": 15,
          "bg": "#17667E",
          "edge": "#39E9FF",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "settings",
          "kind": "button",
          "box": [
            44,
            431,
            302,
            45
          ],
          "text": "SETTINGS",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "how",
          "kind": "button",
          "box": [
            44,
            484,
            302,
            45
          ],
          "text": "HOW TO PLAY",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "home"
        },
        {
          "id": "quality",
          "kind": "button",
          "box": [
            44,
            378,
            302,
            45
          ],
          "text": "GRAPHICS: HIGH",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "settings"
        },
        {
          "id": "motion",
          "kind": "button",
          "box": [
            44,
            431,
            302,
            45
          ],
          "text": "REDUCED MOTION: OFF",
          "size": 15,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "settings"
        },
        {
          "id": "helpText",
          "kind": "text",
          "box": [
            44,
            378,
            302,
            108
          ],
          "text": "Explore the colored cores. E: extract / apply. F: activate. R: reset. B: research. M: menu. Touch: use prompts and buttons. Native camera and movement stay unchanged.",
          "size": 13,
          "color": "#F5F8FF",
          "align": "left",
          "group": "help"
        },
        {
          "id": "back",
          "kind": "button",
          "box": [
            44,
            484,
            302,
            45
          ],
          "text": "BACK",
          "size": 14,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "sub"
        },
        {
          "id": "quests",
          "kind": "button",
          "box": [
            264,
            93,
            65,
            46
          ],
          "text": "QUESTS",
          "size": 12,
          "bg": "#182D50",
          "edge": "#577DA4",
          "color": "#F5F8FF",
          "radius": 9,
          "align": "center",
          "group": "hud"
        }
      ],
      "tutorial": [
        195,
        220,
        280,
        86
      ]
    }
  }
}]====])
local pg=player:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui")
gui.Name="BR_HUD";gui.ResetOnSpawn=false;gui.DisplayOrder=3
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.ClipToDeviceSafeArea=true;gui.Parent=pg
local canvas=Instance.new("Frame");canvas.Name="BR009Canvas";canvas.BackgroundTransparency=1;canvas.AnchorPoint=Vector2.new(.5,.5);canvas.Position=UDim2.fromScale(.5,.5);canvas.Parent=gui
local scale=Instance.new("UIScale");scale.Parent=canvas
local v={};local definitions={};local connections={};local page="loading";local loaded=false;local inv=nil;local activeLayout=nil;local scaleValue=1
local readinessTimedOut=false;local thumb="";local toastUntil=0;local toast="";local guideCard=nil;local guideLayout;local lastEquip=0
local function connect(signal,fn) local c=signal:Connect(fn);table.insert(connections,c);return c end
local function rgb(h) return Color3.fromRGB(tonumber(h:sub(2,3),16),tonumber(h:sub(4,5),16),tonumber(h:sub(6,7),16)) end
local function getAsset(key)
    local registry=shared:FindFirstChild("ART008_R3_Images")
    local item=registry and registry:FindFirstChild(key)
    if item and item:IsA("StringValue") and item.Value:match("^rbxassetid://%d+$") then return item.Value end
    return ""
end
local function decode()
    local raw=player:GetAttribute("BR_Inventory")
    if type(raw)~="string" then inv=nil;return end
    local ok,result=pcall(function() return Http:JSONDecode(raw) end)
    inv=ok and P.inventory(result) or nil
end
local function canOpen() return P.canOpen(player:GetAttribute("BR_DuelMode"),player:GetAttribute("BR_Ragdoll")) end
local function show(nextPage)
    page=nextPage;player:SetAttribute("BR_LocalMenuOpen",page~="closed")
end
local function equip(id)
    if not loaded or page~="closed" or player:GetAttribute("BR_LocalInventoryOpen")==true or not canOpen() then return end
    if inv and inv.discovered[id]==true and inv.equipped~=id and os.clock()-lastEquip>.2 then
        lastEquip=os.clock();remote:FireServer("equip",id)
    end
end
local function toggleMenu()
    if loaded and canOpen() then show(page=="closed" and "home" or "closed") end
end
local actions={menu=toggleMenu,research=function() player:SetAttribute("BR_LocalInventoryToggle",not player:GetAttribute("BR_LocalInventoryToggle")) end,
    guide=function() player:SetAttribute("BR_LocalGuideToggle",not player:GetAttribute("BR_LocalGuideToggle")) end,
    quests=function() player:SetAttribute("BR_LocalMissionToggle",not player:GetAttribute("BR_LocalMissionToggle")) end,
    ["continue"]=function() if loaded then show("closed") end end,settings=function() show("settings") end,how=function() show("help") end,
    back=function() show("home") end,
    quality=function() remote:FireServer("preference","quality",P.nextQuality(player:GetAttribute("BR_LocalQuality") or "low")) end,
    motion=function() remote:FireServer("preference","reducedMotion",player:GetAttribute("BR_LocalReducedMotion")~=true) end}
for i,id in ipairs(P.PROPERTIES) do local key=id;actions["slot"..i]=function() equip(key) end end
local function make(d,index)
    local obj=Instance.new(d.kind=="button" and "TextButton" or (d.kind=="text" and "TextLabel" or (d.kind=="image" and "ImageLabel" or "Frame")))
    obj.Name=d.id;obj.BorderSizePixel=0;obj.ZIndex=index;obj.Parent=canvas
    local b=d.box;obj.Position=UDim2.fromOffset(b[1],b[2]);obj.Size=UDim2.fromOffset(b[3],b[4]);obj.BackgroundTransparency=1
    if d.bg then obj.BackgroundColor3=rgb(d.bg);obj.BackgroundTransparency=1-(d.alpha or 1);local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,d.radius or 8);c.Parent=obj
        local s=Instance.new("UIStroke");s.Name="Edge";s.Color=rgb(d.edge);s.Thickness=d.id:find("Halo") and 2 or 1;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=obj
    end
    if d.kind=="text" or d.kind=="button" then
        obj.Text=d.text or "";obj.TextColor3=rgb(d.color or spec.palette.white);obj.Font=Enum.Font.GothamBold;obj.TextWrapped=true;obj.TextScaled=true
        local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=8;limit.MaxTextSize=d.size or 14;limit.Parent=obj
        obj.TextXAlignment=d.align=="center" and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        obj.TextYAlignment=Enum.TextYAlignment.Center
    elseif d.kind=="image" then obj.ScaleType=Enum.ScaleType.Fit;obj.Image=d.asset=="avatar" and thumb or getAsset(d.asset) end
    if obj:IsA("GuiButton") then obj.AutoButtonColor=true;obj.Selectable=true;local fn=actions[d.id];if fn then obj.Activated:Connect(fn) end end
    -- Decorative widgets do not intercept input; veil blocks gameplay prompts only via existing menu attribute.
    if d.id=="veil" then obj.Active=true end
    v[d.id]=obj;definitions[d.id]=d
end
local function resize()
    local size=gui.AbsoluteSize;local w,h=size.X,size.Y;if w<1 or h<1 then return end
    local key=w<h and "portrait" or ((Input.PreferredInput==Enum.PreferredInput.Touch or w<950 or h<520) and "landscape" or "desktop")
    local L=spec.layouts[key]
    scaleValue=math.min(w/L.width,h/L.height)
    canvas.Size=UDim2.fromOffset(L.width,L.height);scale.Scale=scaleValue
    if activeLayout~=key then
        for _,o in pairs(v) do o:Destroy() end;v={};definitions={};activeLayout=key
        for index,d in ipairs(L.widgets) do make(d,index) end
    end
    if guideLayout then guideLayout() end
end
local function txt(id,t) local o=v[id];if o then o.Text=t end end
local function vis(id,b) local o=v[id];if o then o.Visible=b end end
local function zone()
    local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then
        for _,id in ipairs({"LAB","SPAWN","TRAIN"}) do local z=World.ZONES[id];if z and math.abs(root.Position.X-z.x)<=z.width/2 and math.abs(root.Position.Z-z.z)<=z.depth/2 then return "SECTOR ZERO / "..id end end
    end
    if root and root.Position.Z < -272 and root.Position.Z >= -464 then return "VOLT CITY / PLAZA" end
    return "VOLT CITY / TRANSIT"
end
guideLayout=function()
    if not activeLayout then return end
    if not guideCard or not guideCard.Parent then
        local tutorial=pg:FindFirstChild("BR_Tutorial")
        local card=tutorial and tutorial:FindFirstChild("Guide")
        if not card or not card:IsA("GuiObject") then return end
        guideCard=card
    end
    local card=guideCard;local L=spec.layouts[activeLayout];local t=L.tutorial
    -- One canvas, one UIScale, one geometry writer. Interaction owns text and visibility.
    if card.Parent~=canvas then card.Parent=canvas end
    card.ZIndex=100
    card.AnchorPoint=Vector2.new(.5,0)
    card.Position=UDim2.fromOffset(t[1],t[2])
    card.Size=UDim2.fromOffset(t[3],t[4])
    card:SetAttribute("BR_GuideLayoutReady",true)
end
local function refresh()
    if not activeLayout then return end
    local mode=player:GetAttribute("BR_DuelMode");local blocked=not canOpen()
    if blocked and loaded and page~="closed" then show("closed") end
    local result=mode=="result" and P.remaining(player:GetAttribute("BR_DuelResultUntil"),workspace:GetServerTimeNow())>0
    local hud=loaded and page=="closed" and not blocked and not result and player:GetAttribute("BR_LocalInventoryOpen")~=true
    local menuVisible=page~="closed" and not blocked
    for id,o in pairs(v) do local d=definitions[id];local group=d.group;o.Visible=group=="hud" and hud or (group=="menu" and menuVisible) or (menuVisible and (group==page or (group=="sub" and (page=="settings" or page=="help")))) end
    if player:GetAttribute("BR_LocalMissionsOpen")==true then for id,o in pairs(v) do if definitions[id].group=="hud" then o.Visible=false end end;return end
    if not hud then for _,id in ipairs({"avatarFallback","comboPanel","comboIcon","comboText"}) do vis(id,false) end end
    if menuVisible then
        local logo=getAsset("Logo");v.menuLogo.Image=logo;vis("menuLogo",logo~="");vis("menuTitle",logo=="")
        txt("menuSubtitle",page=="loading" and "Waiting for world and research profile..." or (page=="settings" and "Presentation preferences" or (readinessTimedOut and "Research profile still pending." or "Discover. Extract. Combine.")))
        txt("quality","GRAPHICS: "..string.upper(player:GetAttribute("BR_LocalQuality") or "low"));txt("motion","REDUCED MOTION: "..(player:GetAttribute("BR_LocalReducedMotion")==true and "ON" or "OFF"))
    end
    if not hud then return end
    txt("player",player.DisplayName);txt("level",inv and string.format("LEVEL %02d",inv.level) or "LEVEL —")
    txt("xp",inv and string.format("%d / %d XP",inv.xp,inv.nextLevelXP) or "PROFILE PENDING")
    local b=definitions.xpTrack.box;v.xpFill.Size=UDim2.fromOffset(b[3]*(inv and math.clamp(P.progress(inv) or 0,0,1) or 0),b[4])
    v.xpFill.Visible=inv~=nil and (P.progress(inv) or 0)>0;v.avatar.Image=thumb;vis("avatarFallback",thumb=="")
    txt("region",zone());local creditLabel=activeLayout=="portrait" and "CREDITS  •  " or "RESEARCH CREDITS  •  ";txt("credits",creditLabel..tostring(inv and inv.credits or "—"))
    txt("station","STATION "..tostring(player:GetAttribute("BR_Station") or "—").."  /  "..tostring(player:GetAttribute("BR_AppliedCount") or 0)..(activeLayout=="portrait" and "/2" or " OF 2 APPLIED"))
    local msg=os.clock()<toastUntil and toast or tostring(player:GetAttribute("BR_Status") or "")
    local profile=player:GetAttribute("BR_ProfileStatus");if type(profile)=="string" and profile:find("pendente",1,true) then msg=profile end
    if zone()=="SECTOR ZERO / TRAIN" then msg=tostring(player:GetAttribute("BR_ImpactStatus") or msg) end
    txt("status",msg~="" and msg or "Explore the colored cores.")
    local kind=P.feedback(msg);v.status.TextColor3=rgb(kind=="error" and spec.palette.gold or (kind=="success" and spec.palette.green or spec.palette.white))
    local selected=player:GetAttribute("BR_SelectedKey") or "";local appliedKey=player:GetAttribute("BR_AppliedKey") or "";local applied=P.components(appliedKey) or {}
    local remaining=P.remaining(player:GetAttribute("BR_ReadyAt"),workspace:GetServerTimeNow())
    local core=workspace:FindFirstChild("BR_Prototype");local cube=core and core:FindFirstChild("Cube_"..player.UserId)
    local running=cube and cube:IsA("BasePart") and not cube.Anchored and cube:GetAttribute("BR_RecipeKey")==appliedKey
    local combo=#applied==2;vis("comboPanel",combo);vis("comboText",combo);v.comboIcon.Image=combo and getAsset(appliedKey) or "";vis("comboIcon",combo and v.comboIcon.Image~="")
    local labels={["Antigravity+Elasticity"]="FLOATING JUMP",["Elasticity+Propulsion"]="RICOCHET",["Antigravity+Propulsion"]="SHORT FLIGHT"};txt("comboText",combo and ("COMBINATION / "..(labels[appliedKey] or appliedKey)) or "")
    for i,id in ipairs(P.PROPERTIES) do
        local prefix="slot"..i;local available=inv~=nil and inv.discovered[id]==true;local chosen=available and selected==id;local equipped=available and inv.equipped==id
        local isApplied=table.find(applied,id)~=nil;local cooldown=available and isApplied and remaining>0
        local button=v[prefix];button.Active=available;button.Selectable=available;button.Edge.Color=rgb(chosen and spec.palette.cyan or (equipped and spec.palette.gold or definitions[prefix].edge));button.Edge.Thickness=chosen and 2.5 or 1
        vis(prefix.."Halo",chosen);local asset=getAsset(id);v[prefix.."Icon"].Image=asset;vis(prefix.."Icon",asset~="");vis(prefix.."Missing",asset=="" and available)
        local state=not available and (inv and "LOCKED" or "PENDING") or (isApplied and running and "ACTIVE" or (chosen and "SELECTED" or (equipped and "EQUIPPED" or (isApplied and "APPLIED" or "AVAILABLE"))))
        txt(prefix.."State",state);v[prefix.."State"].TextColor3=rgb(chosen and spec.palette.cyan or (equipped and spec.palette.gold or (running and isApplied and spec.palette.green or spec.palette.muted)))
        vis(prefix.."Shade",not available or cooldown);vis(prefix.."Timer",not available or cooldown);txt(prefix.."Timer",not available and (inv and "LOCKED" or "—") or string.format("%.1fs",remaining))
    end
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"),resize);connect(Input:GetPropertyChangedSignal("PreferredInput"),resize)
connect(pg.DescendantAdded,function(item)
    if item.Name=="Guide" and item.Parent and item.Parent.Name=="BR_Tutorial" then task.defer(guideLayout) end
end)
-- Presence of a syntactically valid ID is not proof of CDN access. Preload asynchronously;
-- never put icon loading on gameplay or HUD readiness path.
task.spawn(function()
    local provider=game:GetService("ContentProvider");local ids={}
    for _,key in ipairs({"Logo","Elasticity","Antigravity","Propulsion","Antigravity+Elasticity","Antigravity+Propulsion","Elasticity+Propulsion"}) do
        local asset=getAsset(key);if asset~="" then table.insert(ids,asset) end
    end
    local received,failed=0,0
    local ok=pcall(function() provider:PreloadAsync(ids,function(_,status) received=received+1;if status~=Enum.AssetFetchStatus.Success then failed=failed+1 end end) end)
    if #ids==7 and ok and received==7 and failed==0 then player:SetAttribute("BR_LocalR4Images","LOADED")
    else player:SetAttribute("BR_LocalR4Images","INCOMPLETE");warn("[BR HUD] official icons incomplete",#ids,received,failed) end
end)
connect(Input.InputBegan,function(input,processed) if not processed and not Input:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode[Controls.KEYS.menu] then toggleMenu() end end)
connect(player:GetAttributeChangedSignal("BR_Inventory"),decode)
connect(player:GetAttributeChangedSignal("BR_InventoryStatus"),function() local msg=player:GetAttribute("BR_InventoryStatus");local k=P.feedback(msg);if k=="unlock" or k=="error" then toast=tostring(msg);toastUntil=os.clock()+3 end end)
connect(script.Destroying,function() for _,c in ipairs(connections) do c:Disconnect() end;if guideCard and guideCard.Parent then guideCard:SetAttribute("BR_GuideLayoutReady",false) end;gui:Destroy();player:SetAttribute("BR_LocalMenuOpen",false) end)
resize();decode();show("loading")
task.spawn(function() local ok,image=pcall(function() return Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100) end);if ok then thumb=image end end)
task.spawn(function()
    local deadline=os.clock()+30;local ready=false;repeat local world=workspace:FindFirstChild("BR_Prototype");if world and world:GetAttribute("BR_GameplayReady")==true and inv then ready=true;break end;task.wait(.2) until os.clock()>=deadline or not gui.Parent
    if gui.Parent then readinessTimedOut=not ready;loaded=ready;if ready then show("home") else show("loading") end end
    while gui.Parent and not loaded do
        local world=workspace:FindFirstChild("BR_Prototype")
        if world and world:GetAttribute("BR_GameplayReady")==true and inv then loaded=true;readinessTimedOut=false;show("home");break end
        task.wait(.5)
    end
end)
task.spawn(function() while gui.Parent do refresh();task.wait(.15) end end)
