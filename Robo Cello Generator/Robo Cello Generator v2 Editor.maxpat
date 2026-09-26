{
  "patcher": {
    "fileversion": 1,
    "appversion": {
      "major": 9,
      "minor": 0,
      "revision": 5,
      "architecture": "x64",
      "modernui": 1
    },
    "classnamespace": "box",
    "rect": [
      80,
      80,
      1280,
      420
    ],
    "bglocked": 1,
    "openinpresentation": 1,
    "default_fontsize": 12,
    "default_fontface": 0,
    "default_fontname": "Ableton Sans",
    "gridonopen": 1,
    "gridsize": [
      8,
      8
    ],
    "gridsnaponopen": 1,
    "objectsnaponopen": 1,
    "statusbarvisible": 0,
    "toolbarvisible": 0,
    "lefttoolbarpinned": 0,
    "toptoolbarpinned": 0,
    "righttoolbarpinned": 0,
    "bottomtoolbarpinned": 0,
    "toolbars_unpinned_last_save": 0,
    "tallnewobj": 0,
    "boxanimatetime": 200,
    "enablehscroll": 0,
    "enablevscroll": 0,
    "description": "Floating presentation editor for Robo Cello Generator v2. Engine state remains in the parent device.",
    "digest": "Eight-state editor view/controller; safe to close and reopen.",
    "tags": "MIDI Generative Mechanical Cello Editor",
    "boxes": [
      {
        "box": {
          "id": "background",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            0,
            1280,
            420
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            1280,
            420
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "header_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            0,
            1280,
            34
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            1280,
            34
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.055,
            0.067,
            0.08,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "header_rule",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            33,
            1280,
            1
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            33,
            1280,
            1
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "border": 0
        }
      },
      {
        "box": {
          "id": "title",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            12,
            5,
            230,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            12,
            5,
            230,
            24
          ],
          "text": "ROBO CELLO GENERATOR  /  v1",
          "fontname": "Ableton Sans",
          "fontsize": 15,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ]
        }
      },
      {
        "box": {
          "id": "subhead",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1000,
            8,
            265,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            1000,
            8,
            265,
            18
          ],
          "text": "8 MONOPHONIC MECHANICAL VOICES",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 2,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "generate_button",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            248,
            6,
            78,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            248,
            6,
            78,
            22
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "GENERATE",
          "texton": "GENERATE",
          "mode": 0,
          "rounded": 5,
          "bgcolor": [
            0.12,
            0.35,
            0.34,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 9,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "generation_length",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            332,
            7,
            80,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            332,
            7,
            80,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Generation Length",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Generation Length",
              "parameter_shortname": "Generation Length",
              "parameter_mmin": 0,
              "parameter_mmax": 3,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 4,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 0,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "8 bars",
                "16 bars",
                "32 bars",
                "64 bars"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "sequence_mode",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            418,
            7,
            112,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            418,
            7,
            112,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "State Mode",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "State Mode",
              "parameter_shortname": "State Mode",
              "parameter_mmin": 0,
              "parameter_mmax": 4,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 5,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 1,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Clockwise",
                "Counterclockwise",
                "Ping Pong",
                "Random",
                "Weighted"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "lookahead",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            536,
            7,
            92,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            536,
            7,
            92,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Lookahead",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Lookahead",
              "parameter_shortname": "Lookahead",
              "parameter_mmin": 0,
              "parameter_mmax": 3,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 4,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 2,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "1 bar EXP",
                "2 bars EXP",
                "4 bars EXP",
                "8 bars EXP"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "panic_button",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            634,
            6,
            56,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            634,
            6,
            56,
            22
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "PANIC",
          "texton": "PANIC",
          "mode": 0,
          "rounded": 5,
          "bgcolor": [
            0.35,
            0.1,
            0.1,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            1,
            0.82,
            0.82,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 9,
          "fontface": 0
        }
      },
      {
        "box": {
          "id": "status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            700,
            7,
            290,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            700,
            7,
            290,
            18
          ],
          "text": "READY",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "circle_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            8,
            42,
            224,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            8,
            42,
            224,
            196
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "circle_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            47,
            120,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            47,
            120,
            14
          ],
          "text": "STATE RING",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "node1",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            99,
            58,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            99,
            58,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "1",
          "texton": "1",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node2",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            154,
            76,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            154,
            76,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "2",
          "texton": "2",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node3",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            181,
            119,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            181,
            119,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "3",
          "texton": "3",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node4",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            154,
            166,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            154,
            166,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "4",
          "texton": "4",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node5",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            99,
            185,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            99,
            185,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "5",
          "texton": "5",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node6",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            44,
            166,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            44,
            166,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "6",
          "texton": "6",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node7",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            17,
            119,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            17,
            119,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "7",
          "texton": "7",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "node8",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            44,
            76,
            34,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            44,
            76,
            34,
            28
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "8",
          "texton": "8",
          "mode": 1,
          "rounded": 14,
          "bgcolor": [
            0.11,
            0.13,
            0.15,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 11,
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "current_state",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            76,
            111,
            88,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            76,
            111,
            88,
            18
          ],
          "text": "STATE —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
          "fontface": 1,
          "textjustification": 1,
          "textcolor": [
            0.98,
            0.66,
            0.24,
            1
          ]
        }
      },
      {
        "box": {
          "id": "next_state",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            76,
            131,
            88,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            76,
            131,
            88,
            16
          ],
          "text": "NEXT —",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "countdown",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            76,
            149,
            88,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            76,
            149,
            88,
            16
          ],
          "text": "—",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "sequence",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            14,
            217,
            212,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            14,
            217,
            212,
            14
          ],
          "text": "ENTRY —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240,
            42,
            264,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            240,
            42,
            264,
            196
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "state_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            248,
            47,
            100,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            248,
            47,
            100,
            14
          ],
          "text": "STATE CONTROLS",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "selected_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            353,
            47,
            143,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            353,
            47,
            143,
            14
          ],
          "text": "EDITING STATE 1",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 2,
          "textcolor": [
            0.98,
            0.66,
            0.24,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_length",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            248,
            69,
            78,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            248,
            69,
            78,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "State Length",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "State Length",
              "parameter_shortname": "State Length",
              "parameter_mmin": 0,
              "parameter_mmax": 4,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 5,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 3,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "1/2 bar",
                "1 bar",
                "2 bars",
                "4 bars",
                "8 bars"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "state_length_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            248,
            91,
            78,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            248,
            91,
            78,
            13
          ],
          "text": "LENGTH",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_activity",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            333,
            69,
            50,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            333,
            69,
            50,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Activity",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Activity",
              "parameter_shortname": "Activity",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                72
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 4,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "activity_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            329,
            91,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            329,
            91,
            58,
            13
          ],
          "text": "ACTIVITY",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_wander",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            390,
            69,
            50,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            390,
            69,
            50,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pitch Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pitch Wander",
              "parameter_shortname": "Pitch Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                42
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 5,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            386,
            91,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            386,
            91,
            58,
            13
          ],
          "text": "WANDER",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_spread",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            447,
            69,
            49,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            447,
            69,
            49,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Spread",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Spread",
              "parameter_shortname": "Spread",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                55
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 6,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "spread_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            443,
            91,
            57,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            443,
            91,
            57,
            13
          ],
          "text": "SPREAD",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_chaos",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            248,
            117,
            50,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            248,
            117,
            50,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Chaos",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Chaos",
              "parameter_shortname": "Chaos",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                18
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 7,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "chaos_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            244,
            139,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            244,
            139,
            58,
            13
          ],
          "text": "CHAOS",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_harmony_bias",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            305,
            117,
            61,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            305,
            117,
            61,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Harmony Bias",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Harmony Bias",
              "parameter_shortname": "Harmony Bias",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                35
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 8,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "bias_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            302,
            139,
            67,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            302,
            139,
            67,
            13
          ],
          "text": "CHORD ↔ SCALE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "state_lock",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            373,
            116,
            57,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            373,
            116,
            57,
            22
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "State Lock",
          "mode": 1,
          "text": "UNLOCK",
          "texton": "LOCKED",
          "rounded": 5,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "State Lock",
              "parameter_shortname": "State Lock",
              "parameter_mmin": 0,
              "parameter_mmax": 1,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 9,
              "parameter_steps": 2,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 9,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Off",
                "On"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "regenerate_state",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            437,
            116,
            59,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            437,
            116,
            59,
            22
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "REGEN",
          "texton": "REGEN",
          "mode": 0,
          "rounded": 5,
          "bgcolor": [
            0.092,
            0.105,
            0.124,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 9,
          "fontface": 0
        }
      },
      {
        "box": {
          "id": "state_help",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            249,
            161,
            245,
            60
          ],
          "presentation": 1,
          "presentation_rect": [
            249,
            161,
            245,
            60
          ],
          "text": "Activity is per cello. Wander changes distance weighting.\nSpread discourages duplicates only at higher values.\nLock stores the current generated 8-note voicing.",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "harmony_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            512,
            42,
            238,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            512,
            42,
            238,
            196
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "harmony_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            520,
            47,
            100,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            47,
            100,
            14
          ],
          "text": "HARMONY + RANGE",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "harmony_source",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            520,
            69,
            110,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            69,
            110,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Harmony Source",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Harmony Source",
              "parameter_shortname": "Harmony Source",
              "parameter_mmin": 0,
              "parameter_mmax": 3,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 4,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 10,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Live Scale",
                "Incoming Chord",
                "Chord + Scale",
                "Free"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "local_root",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            637,
            69,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            637,
            69,
            48,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Local Root",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Local Root",
              "parameter_shortname": "Local Root",
              "parameter_mmin": 0,
              "parameter_mmax": 11,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 12,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 11,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "C",
                "C#",
                "D",
                "D#",
                "E",
                "F",
                "F#",
                "G",
                "G#",
                "A",
                "A#",
                "B"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "local_scale",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            691,
            69,
            51,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            691,
            69,
            51,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Local Scale",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Local Scale",
              "parameter_shortname": "Local Scale",
              "parameter_mmin": 0,
              "parameter_mmax": 5,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 6,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 12,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Major",
                "Minor",
                "Dorian",
                "Mixolydian",
                "Maj Pent",
                "Chromatic"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "harmony_source_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            520,
            91,
            110,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            91,
            110,
            13
          ],
          "text": "SOURCE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "local_root_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            637,
            91,
            48,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            637,
            91,
            48,
            13
          ],
          "text": "ROOT",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "local_scale_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            691,
            91,
            51,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            691,
            91,
            51,
            13
          ],
          "text": "SCALE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "low_note",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            520,
            117,
            52,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            117,
            52,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Low Note",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Low Note",
              "parameter_shortname": "Low Note",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                60
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 13,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "high_note",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            579,
            117,
            52,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            579,
            117,
            52,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "High Note",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "High Note",
              "parameter_shortname": "High Note",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                78
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 14,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "full_range_travel",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            638,
            117,
            67,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            638,
            117,
            67,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Full Range Travel",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Full Range Travel",
              "parameter_shortname": "Full Range Travel",
              "parameter_mmin": 100,
              "parameter_mmax": 20000,
              "parameter_initial": [
                2800
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 2,
              "parameter_steps": 19901,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 15,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "low_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            516,
            139,
            60,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            516,
            139,
            60,
            13
          ],
          "text": "LOW C3=60",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "high_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            575,
            139,
            60,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            575,
            139,
            60,
            13
          ],
          "text": "HIGH F#4=78",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "travel_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            636,
            139,
            72,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            636,
            139,
            72,
            13
          ],
          "text": "FULL TRAVEL ms",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "harmony_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            520,
            163,
            222,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            163,
            222,
            16
          ],
          "text": "LIVE SCALE • LOCAL FALLBACK",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "range_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            520,
            184,
            222,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            184,
            222,
            16
          ],
          "text": "C3 — F#4",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.98,
            0.66,
            0.24,
            1
          ]
        }
      },
      {
        "box": {
          "id": "travel_notice",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            520,
            207,
            222,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            520,
            207,
            222,
            20
          ],
          "text": "2800ms is provisional • nonlinear position curve",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "dynamics_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            758,
            42,
            244,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            758,
            42,
            244,
            196
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "dynamics_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            766,
            47,
            100,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            766,
            47,
            100,
            14
          ],
          "text": "DYNAMICS",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_base",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            766,
            69,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            766,
            69,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Base",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Base",
              "parameter_shortname": "Pressure Base",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                70
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 16,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_wander",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            821,
            69,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            821,
            69,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Wander",
              "parameter_shortname": "Pressure Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 64,
              "parameter_initial": [
                7
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 65,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 17,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_attack",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            876,
            69,
            52,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            876,
            69,
            52,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Attack",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Attack",
              "parameter_shortname": "Pressure Attack",
              "parameter_mmin": 0,
              "parameter_mmax": 5000,
              "parameter_initial": [
                220
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 2,
              "parameter_steps": 5001,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 18,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_release",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            935,
            69,
            59,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            935,
            69,
            59,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Release",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Release",
              "parameter_shortname": "Pressure Release",
              "parameter_mmin": 0,
              "parameter_mmax": 5000,
              "parameter_initial": [
                320
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 2,
              "parameter_steps": 5001,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 19,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_base_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            762,
            91,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            762,
            91,
            56,
            13
          ],
          "text": "PRESS BASE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            817,
            91,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            817,
            91,
            56,
            13
          ],
          "text": "WANDER",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_attack_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            872,
            91,
            60,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            872,
            91,
            60,
            13
          ],
          "text": "ATTACK ms",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_release_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            931,
            91,
            67,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            931,
            91,
            67,
            13
          ],
          "text": "RELEASE ms",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_resolution",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            766,
            117,
            62,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            766,
            117,
            62,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Resolution",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Resolution",
              "parameter_shortname": "Pressure Resolution",
              "parameter_mmin": 0,
              "parameter_mmax": 2,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 3,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 20,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "32",
                "64",
                "128"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_move",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            835,
            117,
            70,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            835,
            117,
            70,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure During Move",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure During Move",
              "parameter_shortname": "Pressure During Move",
              "parameter_mmin": 0,
              "parameter_mmax": 2,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 3,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 21,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Release",
                "Hold",
                "Zero"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_min",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            912,
            117,
            38,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            912,
            117,
            38,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Minimum",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Minimum",
              "parameter_shortname": "Pressure Minimum",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 22,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "pressure_max",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            956,
            117,
            38,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            956,
            117,
            38,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Maximum",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Maximum",
              "parameter_shortname": "Pressure Maximum",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                100
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 23,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "resolution_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            762,
            139,
            70,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            762,
            139,
            70,
            13
          ],
          "text": "SAMPLES/STATE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "move_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            831,
            139,
            78,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            831,
            139,
            78,
            13
          ],
          "text": "DURING MOVE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_min_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            908,
            139,
            46,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            908,
            139,
            46,
            13
          ],
          "text": "MIN",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_max_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            952,
            139,
            46,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            952,
            139,
            46,
            13
          ],
          "text": "MAX",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_curve",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            766,
            166,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            766,
            166,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Curve",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Curve",
              "parameter_shortname": "Pressure Curve",
              "parameter_mmin": 0.05,
              "parameter_mmax": 4,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 0,
              "parameter_steps": 396,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 24,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "bow_cc",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            821,
            166,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            821,
            166,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Bow Speed CC",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Bow Speed CC",
              "parameter_shortname": "Bow Speed CC",
              "parameter_mmin": -1,
              "parameter_mmax": 127,
              "parameter_initial": [
                -1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 129,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 25,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "bow_base",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            876,
            166,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            876,
            166,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Base Bow Speed",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Base Bow Speed",
              "parameter_shortname": "Base Bow Speed",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                64
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 26,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "bow_wander",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            931,
            166,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            931,
            166,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Bow Speed Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Bow Speed Wander",
              "parameter_shortname": "Bow Speed Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 64,
              "parameter_initial": [
                8
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 65,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 27,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "curve_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            762,
            188,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            762,
            188,
            56,
            13
          ],
          "text": "CURVE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "bow_cc_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            817,
            188,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            817,
            188,
            56,
            13
          ],
          "text": "BOW CC",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "bow_base_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            872,
            188,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            872,
            188,
            56,
            13
          ],
          "text": "BOW BASE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "bow_wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            927,
            188,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            927,
            188,
            56,
            13
          ],
          "text": "BOW WANDER",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "bow_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            766,
            211,
            228,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            766,
            211,
            228,
            14
          ],
          "text": "BOW CC DISABLED",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.98,
            0.66,
            0.24,
            1
          ]
        }
      },
      {
        "box": {
          "id": "advanced_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1010,
            42,
            262,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            1010,
            42,
            262,
            196
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "advanced_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1018,
            47,
            100,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            47,
            100,
            14
          ],
          "text": "ADVANCED / SAFETY",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "position_mode",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            1018,
            69,
            112,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            69,
            112,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Position Mode",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Position Mode",
              "parameter_shortname": "Position Mode",
              "parameter_mmin": 0,
              "parameter_mmax": 1,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 0,
              "parameter_steps": 2,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 28,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Portamento / Note",
                "CC Trigger FUTURE"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "travel_up",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            1137,
            69,
            54,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1137,
            69,
            54,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Travel Up Factor",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Travel Up Factor",
              "parameter_shortname": "Travel Up Factor",
              "parameter_mmin": 0.1,
              "parameter_mmax": 5,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 0,
              "parameter_steps": 491,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 29,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "travel_down",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            1198,
            69,
            54,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1198,
            69,
            54,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Travel Down Factor",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Travel Down Factor",
              "parameter_shortname": "Travel Down Factor",
              "parameter_mmin": 0.1,
              "parameter_mmax": 5,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 0,
              "parameter_steps": 491,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 30,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          }
        }
      },
      {
        "box": {
          "id": "position_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1018,
            91,
            112,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            91,
            112,
            13
          ],
          "text": "POSITION MODE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "travel_up_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1133,
            91,
            62,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1133,
            91,
            62,
            13
          ],
          "text": "UP FACTOR",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "travel_down_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1194,
            91,
            62,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1194,
            91,
            62,
            13
          ],
          "text": "DOWN FACTOR",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "advanced_notice",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1018,
            118,
            236,
            42
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            118,
            236,
            42
          ],
          "text": "CC Trigger is intentionally disabled until protocol is known.\nDirection factors are ready for later calibration.",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "warnings",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1018,
            171,
            108,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            171,
            108,
            18
          ],
          "text": "WARNINGS 0",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.96,
            0.31,
            0.31,
            1
          ]
        }
      },
      {
        "box": {
          "id": "mode_notice",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1018,
            194,
            236,
            30
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            194,
            236,
            30
          ],
          "text": "GENERATE AHEAD: ACTIVE\nLIVE LOOKAHEAD: EXPERIMENTAL / NOT SCHEDULING",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "envelope_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            8,
            246,
            346,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            8,
            246,
            346,
            166
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "envelope_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            251,
            160,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            251,
            160,
            14
          ],
          "text": "MASTER PRESSURE ENVELOPE",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pressure_function",
          "maxclass": "function",
          "numinlets": 1,
          "numoutlets": 4,
          "patching_rect": [
            16,
            272,
            330,
            103
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            272,
            330,
            103
          ],
          "outlettype": [
            "float",
            "",
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "domain": 1000,
          "range": [
            0,
            1
          ],
          "addpoints": [
            0,
            0,
            0,
            80,
            1,
            0,
            720,
            0.82,
            0,
            1000,
            0.72,
            0
          ],
          "pointcolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "linecolor": [
            0.98,
            0.66,
            0.24,
            1
          ],
          "bgcolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ],
          "varname": "pressure_envelope"
        }
      },
      {
        "box": {
          "id": "apply_envelope",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            16,
            382,
            100,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            382,
            100,
            22
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "APPLY ENVELOPE",
          "texton": "APPLY ENVELOPE",
          "mode": 0,
          "rounded": 5,
          "bgcolor": [
            0.1,
            0.28,
            0.27,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "fontsize": 9,
          "fontface": 0
        }
      },
      {
        "box": {
          "id": "envelope_help",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            122,
            383,
            224,
            21
          ],
          "presentation": 1,
          "presentation_rect": [
            122,
            383,
            224,
            21
          ],
          "text": "Breakpoints interpolate; engine samples at 32/64/128.",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "weights_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            362,
            246,
            264,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            362,
            246,
            264,
            166
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "weights_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            370,
            251,
            160,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            370,
            251,
            160,
            14
          ],
          "text": "WEIGHTED NEXT STATE 1→8",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "weights_slider",
          "maxclass": "multislider",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            370,
            273,
            248,
            78
          ],
          "presentation": 1,
          "presentation_rect": [
            370,
            273,
            248,
            78
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 0,
          "size": 8,
          "setminmax": [
            0,
            100
          ],
          "setstyle": 1,
          "thickness": 8,
          "bgcolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "slidercolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "value": [
            25,
            100,
            100,
            100,
            100,
            100,
            100,
            100
          ]
        }
      },
      {
        "box": {
          "id": "weights_help",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            370,
            358,
            248,
            42
          ],
          "presentation": 1,
          "presentation_rect": [
            370,
            358,
            248,
            42
          ],
          "text": "Used only in Weighted mode. Zero-total lists safely fall back to uniform choice. Values belong to the selected state.",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "channels_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            634,
            246,
            264,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            634,
            246,
            264,
            166
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "channels_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            642,
            251,
            160,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            642,
            251,
            160,
            14
          ],
          "text": "CELLO MIDI CHANNELS 1→8",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "channels_slider",
          "maxclass": "multislider",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            642,
            273,
            248,
            78
          ],
          "presentation": 1,
          "presentation_rect": [
            642,
            273,
            248,
            78
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 0,
          "size": 8,
          "setminmax": [
            1,
            16
          ],
          "setstyle": 0,
          "thickness": 8,
          "bgcolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "slidercolor": [
            0.98,
            0.66,
            0.24,
            1
          ],
          "value": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8
          ]
        }
      },
      {
        "box": {
          "id": "channels_help",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            642,
            358,
            248,
            42
          ],
          "presentation": 1,
          "presentation_rect": [
            642,
            358,
            248,
            42
          ],
          "text": "Defaults 1–8. Each generated Note, Channel Pressure and optional Bow CC uses its cello's configured channel.",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            906,
            246,
            366,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            906,
            246,
            366,
            166
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.075,
            0.086,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "debug_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            251,
            170,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            251,
            170,
            14
          ],
          "text": "VOICE DEBUG • current → destination",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            271,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            271,
            350,
            15
          ],
          "text": "C1  ch1  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            287,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            287,
            350,
            15
          ],
          "text": "C2  ch2  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug3",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            303,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            303,
            350,
            15
          ],
          "text": "C3  ch3  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug4",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            319,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            319,
            350,
            15
          ],
          "text": "C4  ch4  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug5",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            335,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            335,
            350,
            15
          ],
          "text": "C5  ch5  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug6",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            351,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            351,
            350,
            15
          ],
          "text": "C6  ch6  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug7",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            367,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            367,
            350,
            15
          ],
          "text": "C7  ch7  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ]
        }
      },
      {
        "box": {
          "id": "debug8",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            914,
            383,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            914,
            383,
            350,
            15
          ],
          "text": "C8  ch8  —",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "ui_route",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 36,
          "patching_rect": [
            340,
            500,
            760,
            22
          ],
          "text": "route status warnings current_state next_state countdown sequence selected_label harmony_status range_status bow_status state_length_ui activity_ui wander_ui spread_ui chaos_ui harmony_bias_ui lock_ui weights_ui channels_ui node1 node2 node3 node4 node5 node6 node7 node8 debug1 debug2 debug3 debug4 debug5 debug6 debug7 debug8",
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_status",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            540,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_warnings",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            455,
            540,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_current_state",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            560,
            540,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_next_state",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            665,
            540,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_countdown",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            770,
            540,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_sequence",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            875,
            540,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_label",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            570,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_harmony_status",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            455,
            570,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_range_status",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            560,
            570,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_bow_status",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            665,
            570,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_state_length_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            770,
            570,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_activity_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            875,
            570,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_wander_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            600,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_spread_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            455,
            600,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_chaos_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            560,
            600,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_harmony_bias_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            665,
            600,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_lock_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            770,
            600,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_weights_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            875,
            600,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_channels_ui",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            630,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node1",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            455,
            630,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            560,
            630,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node3",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            665,
            630,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node4",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            770,
            630,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node5",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            875,
            630,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node6",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            660,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node7",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            455,
            660,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_node8",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            560,
            660,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug1",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            665,
            660,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            770,
            660,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug3",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            875,
            660,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug4",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            690,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug5",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            455,
            690,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug6",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            560,
            690,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug7",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            665,
            690,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "set_debug8",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            770,
            690,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_generation_length",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            840,
            150,
            22
          ],
          "text": "prepend generation_length",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_sequence_mode",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            842,
            150,
            22
          ],
          "text": "prepend sequence_mode",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_lookahead",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            844,
            150,
            22
          ],
          "text": "prepend lookahead",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_length",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            846,
            150,
            22
          ],
          "text": "prepend state_length",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_activity",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            848,
            150,
            22
          ],
          "text": "prepend state_activity",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_wander",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            850,
            150,
            22
          ],
          "text": "prepend state_wander",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_spread",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            852,
            150,
            22
          ],
          "text": "prepend state_spread",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_chaos",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            854,
            150,
            22
          ],
          "text": "prepend state_chaos",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_harmony_bias",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            856,
            150,
            22
          ],
          "text": "prepend state_harmony_bias",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_lock",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            858,
            150,
            22
          ],
          "text": "prepend state_lock",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_harmony_source",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            860,
            150,
            22
          ],
          "text": "prepend harmony_source",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_local_root",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            862,
            150,
            22
          ],
          "text": "prepend local_root",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_local_scale",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            864,
            150,
            22
          ],
          "text": "prepend local_scale",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_low_note",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            866,
            150,
            22
          ],
          "text": "prepend low_note",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_high_note",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            868,
            150,
            22
          ],
          "text": "prepend high_note",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_full_range_travel",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            870,
            150,
            22
          ],
          "text": "prepend full_range_travel",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_base",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            872,
            150,
            22
          ],
          "text": "prepend pressure_base",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_wander",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            874,
            150,
            22
          ],
          "text": "prepend pressure_wander",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_attack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            876,
            150,
            22
          ],
          "text": "prepend pressure_attack",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_release",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            878,
            150,
            22
          ],
          "text": "prepend pressure_release",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_resolution",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            880,
            150,
            22
          ],
          "text": "prepend pressure_resolution",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_move",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            882,
            150,
            22
          ],
          "text": "prepend pressure_move",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_min",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            884,
            150,
            22
          ],
          "text": "prepend pressure_min",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_max",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            886,
            150,
            22
          ],
          "text": "prepend pressure_max",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_pressure_curve",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            888,
            150,
            22
          ],
          "text": "prepend pressure_curve",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_bow_cc",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            890,
            150,
            22
          ],
          "text": "prepend bow_cc",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_bow_base",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            892,
            150,
            22
          ],
          "text": "prepend bow_base",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_bow_wander",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            894,
            150,
            22
          ],
          "text": "prepend bow_wander",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_position_mode",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            896,
            150,
            22
          ],
          "text": "prepend position_mode",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_travel_up_factor",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            898,
            150,
            22
          ],
          "text": "prepend travel_up_factor",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_travel_down_factor",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            900,
            150,
            22
          ],
          "text": "prepend travel_down_factor",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_weights",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            902,
            150,
            22
          ],
          "text": "prepend weights",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "prepend_channels",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            904,
            150,
            22
          ],
          "text": "prepend channels",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_0",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            20,
            1000,
            90,
            22
          ],
          "text": "select_state 0",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_1",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            90,
            1000,
            90,
            22
          ],
          "text": "select_state 1",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_2",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            160,
            1000,
            90,
            22
          ],
          "text": "select_state 2",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_3",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            230,
            1000,
            90,
            22
          ],
          "text": "select_state 3",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_4",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            300,
            1000,
            90,
            22
          ],
          "text": "select_state 4",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_5",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            370,
            1000,
            90,
            22
          ],
          "text": "select_state 5",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_6",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            440,
            1000,
            90,
            22
          ],
          "text": "select_state 6",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "select_state_7",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            510,
            1000,
            90,
            22
          ],
          "text": "select_state 7",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "generate_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            20,
            1040,
            65,
            22
          ],
          "text": "generate",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "panic_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            95,
            1040,
            55,
            22
          ],
          "text": "panic",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "regenerate_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            160,
            1040,
            105,
            22
          ],
          "text": "regenerate_state",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "dump_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            285,
            1040,
            45,
            22
          ],
          "text": "dump",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "envelope_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            340,
            1040,
            45,
            22
          ],
          "text": "t b b",
          "outlettype": [
            "bang",
            "bang"
          ]
        }
      },
      {
        "box": {
          "id": "shape_begin_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            395,
            1040,
            125,
            22
          ],
          "text": "pressure_shape_begin",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "pressure_point_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            530,
            1040,
            145,
            22
          ],
          "text": "prepend pressure_point",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "shape_end_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            685,
            1040,
            115,
            22
          ],
          "text": "pressure_shape_end",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "editor_inlet",
          "maxclass": "inlet",
          "index": 1,
          "comment": "Engine UI messages / editor window command",
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20,
            460,
            30,
            30
          ]
        }
      },
      {
        "box": {
          "id": "editor_outlet",
          "maxclass": "outlet",
          "index": 1,
          "comment": "Control messages to persistent engine",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1210,
            1120,
            30,
            30
          ]
        }
      },
      {
        "box": {
          "id": "editor_input_route",
          "maxclass": "newobj",
          "text": "route editor_window",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            65,
            460,
            135,
            22
          ]
        }
      },
      {
        "box": {
          "id": "editor_window_setup",
          "maxclass": "message",
          "text": "presentation 1, window size 80 80 1360 500, window flags float, window flags grow, window flags zoom, window flags close, window exec, front, topmost 1, clean",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            215,
            460,
            860,
            22
          ]
        }
      },
      {
        "box": {
          "id": "editor_thispatcher",
          "maxclass": "newobj",
          "text": "thispatcher",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            1090,
            460,
            80,
            22
          ]
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "ui_route",
            0
          ],
          "destination": [
            "set_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_status",
            0
          ],
          "destination": [
            "status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            1
          ],
          "destination": [
            "set_warnings",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_warnings",
            0
          ],
          "destination": [
            "warnings",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            2
          ],
          "destination": [
            "set_current_state",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_current_state",
            0
          ],
          "destination": [
            "current_state",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            3
          ],
          "destination": [
            "set_next_state",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_next_state",
            0
          ],
          "destination": [
            "next_state",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            4
          ],
          "destination": [
            "set_countdown",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_countdown",
            0
          ],
          "destination": [
            "countdown",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            5
          ],
          "destination": [
            "set_sequence",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_sequence",
            0
          ],
          "destination": [
            "sequence",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            6
          ],
          "destination": [
            "set_selected_label",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_label",
            0
          ],
          "destination": [
            "selected_label",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            7
          ],
          "destination": [
            "set_harmony_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_harmony_status",
            0
          ],
          "destination": [
            "harmony_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            8
          ],
          "destination": [
            "set_range_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_range_status",
            0
          ],
          "destination": [
            "range_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            9
          ],
          "destination": [
            "set_bow_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_bow_status",
            0
          ],
          "destination": [
            "bow_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            10
          ],
          "destination": [
            "set_state_length_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_state_length_ui",
            0
          ],
          "destination": [
            "state_length",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            11
          ],
          "destination": [
            "set_activity_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_activity_ui",
            0
          ],
          "destination": [
            "state_activity",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            12
          ],
          "destination": [
            "set_wander_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_wander_ui",
            0
          ],
          "destination": [
            "state_wander",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            13
          ],
          "destination": [
            "set_spread_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_spread_ui",
            0
          ],
          "destination": [
            "state_spread",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            14
          ],
          "destination": [
            "set_chaos_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_chaos_ui",
            0
          ],
          "destination": [
            "state_chaos",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            15
          ],
          "destination": [
            "set_harmony_bias_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_harmony_bias_ui",
            0
          ],
          "destination": [
            "state_harmony_bias",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            16
          ],
          "destination": [
            "set_lock_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_lock_ui",
            0
          ],
          "destination": [
            "state_lock",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            17
          ],
          "destination": [
            "set_weights_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_weights_ui",
            0
          ],
          "destination": [
            "weights_slider",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            18
          ],
          "destination": [
            "set_channels_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_channels_ui",
            0
          ],
          "destination": [
            "channels_slider",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            19
          ],
          "destination": [
            "set_node1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node1",
            0
          ],
          "destination": [
            "node1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            20
          ],
          "destination": [
            "set_node2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node2",
            0
          ],
          "destination": [
            "node2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            21
          ],
          "destination": [
            "set_node3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node3",
            0
          ],
          "destination": [
            "node3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            22
          ],
          "destination": [
            "set_node4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node4",
            0
          ],
          "destination": [
            "node4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            23
          ],
          "destination": [
            "set_node5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node5",
            0
          ],
          "destination": [
            "node5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            24
          ],
          "destination": [
            "set_node6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node6",
            0
          ],
          "destination": [
            "node6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            25
          ],
          "destination": [
            "set_node7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node7",
            0
          ],
          "destination": [
            "node7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            26
          ],
          "destination": [
            "set_node8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_node8",
            0
          ],
          "destination": [
            "node8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            27
          ],
          "destination": [
            "set_debug1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug1",
            0
          ],
          "destination": [
            "debug1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            28
          ],
          "destination": [
            "set_debug2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug2",
            0
          ],
          "destination": [
            "debug2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            29
          ],
          "destination": [
            "set_debug3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug3",
            0
          ],
          "destination": [
            "debug3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            30
          ],
          "destination": [
            "set_debug4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug4",
            0
          ],
          "destination": [
            "debug4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            31
          ],
          "destination": [
            "set_debug5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug5",
            0
          ],
          "destination": [
            "debug5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            32
          ],
          "destination": [
            "set_debug6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug6",
            0
          ],
          "destination": [
            "debug6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            33
          ],
          "destination": [
            "set_debug7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug7",
            0
          ],
          "destination": [
            "debug7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            34
          ],
          "destination": [
            "set_debug8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_debug8",
            0
          ],
          "destination": [
            "debug8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "generation_length",
            0
          ],
          "destination": [
            "prepend_generation_length",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_generation_length",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sequence_mode",
            0
          ],
          "destination": [
            "prepend_sequence_mode",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_sequence_mode",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lookahead",
            0
          ],
          "destination": [
            "prepend_lookahead",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_lookahead",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_length",
            0
          ],
          "destination": [
            "prepend_state_length",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_length",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_activity",
            0
          ],
          "destination": [
            "prepend_state_activity",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_activity",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_wander",
            0
          ],
          "destination": [
            "prepend_state_wander",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_wander",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_spread",
            0
          ],
          "destination": [
            "prepend_state_spread",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_spread",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_chaos",
            0
          ],
          "destination": [
            "prepend_state_chaos",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_chaos",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_harmony_bias",
            0
          ],
          "destination": [
            "prepend_state_harmony_bias",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_harmony_bias",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_lock",
            0
          ],
          "destination": [
            "prepend_state_lock",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_lock",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "harmony_source",
            0
          ],
          "destination": [
            "prepend_harmony_source",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_harmony_source",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "local_root",
            0
          ],
          "destination": [
            "prepend_local_root",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_local_root",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "local_scale",
            0
          ],
          "destination": [
            "prepend_local_scale",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_local_scale",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "low_note",
            0
          ],
          "destination": [
            "prepend_low_note",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_low_note",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "high_note",
            0
          ],
          "destination": [
            "prepend_high_note",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_high_note",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "full_range_travel",
            0
          ],
          "destination": [
            "prepend_full_range_travel",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_full_range_travel",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_base",
            0
          ],
          "destination": [
            "prepend_pressure_base",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_base",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_wander",
            0
          ],
          "destination": [
            "prepend_pressure_wander",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_wander",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_attack",
            0
          ],
          "destination": [
            "prepend_pressure_attack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_attack",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_release",
            0
          ],
          "destination": [
            "prepend_pressure_release",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_release",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_resolution",
            0
          ],
          "destination": [
            "prepend_pressure_resolution",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_resolution",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_move",
            0
          ],
          "destination": [
            "prepend_pressure_move",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_move",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_min",
            0
          ],
          "destination": [
            "prepend_pressure_min",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_min",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_max",
            0
          ],
          "destination": [
            "prepend_pressure_max",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_max",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_curve",
            0
          ],
          "destination": [
            "prepend_pressure_curve",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_pressure_curve",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bow_cc",
            0
          ],
          "destination": [
            "prepend_bow_cc",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_bow_cc",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bow_base",
            0
          ],
          "destination": [
            "prepend_bow_base",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_bow_base",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bow_wander",
            0
          ],
          "destination": [
            "prepend_bow_wander",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_bow_wander",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "position_mode",
            0
          ],
          "destination": [
            "prepend_position_mode",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_position_mode",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "travel_up",
            0
          ],
          "destination": [
            "prepend_travel_up_factor",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_travel_up_factor",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "travel_down",
            0
          ],
          "destination": [
            "prepend_travel_down_factor",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_travel_down_factor",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "weights_slider",
            0
          ],
          "destination": [
            "prepend_weights",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_weights",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "channels_slider",
            0
          ],
          "destination": [
            "prepend_channels",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_channels",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node1",
            0
          ],
          "destination": [
            "select_state_0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_0",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node2",
            0
          ],
          "destination": [
            "select_state_1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_1",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node3",
            0
          ],
          "destination": [
            "select_state_2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_2",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node4",
            0
          ],
          "destination": [
            "select_state_3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_3",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node5",
            0
          ],
          "destination": [
            "select_state_4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_4",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node6",
            0
          ],
          "destination": [
            "select_state_5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_5",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node7",
            0
          ],
          "destination": [
            "select_state_6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_6",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "node8",
            0
          ],
          "destination": [
            "select_state_7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "select_state_7",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "generate_button",
            0
          ],
          "destination": [
            "generate_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "generate_message",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "panic_button",
            0
          ],
          "destination": [
            "panic_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "panic_message",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "regenerate_state",
            0
          ],
          "destination": [
            "regenerate_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "regenerate_message",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "apply_envelope",
            0
          ],
          "destination": [
            "envelope_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "envelope_trigger",
            1
          ],
          "destination": [
            "shape_begin_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "shape_begin_message",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "envelope_trigger",
            0
          ],
          "destination": [
            "dump_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dump_message",
            0
          ],
          "destination": [
            "pressure_function",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_function",
            2
          ],
          "destination": [
            "pressure_point_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_point_prepend",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pressure_function",
            3
          ],
          "destination": [
            "shape_end_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "shape_end_message",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_inlet",
            0
          ],
          "destination": [
            "editor_input_route",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_input_route",
            0
          ],
          "destination": [
            "editor_window_setup",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_window_setup",
            0
          ],
          "destination": [
            "editor_thispatcher",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_input_route",
            1
          ],
          "destination": [
            "ui_route",
            0
          ]
        }
      }
    ],
    "parameters": {
      "parameterbanks": {},
      "inherited_shortname": 1,
      "generation_length": [
        "Generation Length",
        "Generation Length",
        0
      ],
      "sequence_mode": [
        "State Mode",
        "State Mode",
        0
      ],
      "lookahead": [
        "Lookahead",
        "Lookahead",
        0
      ],
      "state_length": [
        "State Length",
        "State Length",
        0
      ],
      "state_activity": [
        "Activity",
        "Activity",
        0
      ],
      "state_wander": [
        "Pitch Wander",
        "Pitch Wander",
        0
      ],
      "state_spread": [
        "Spread",
        "Spread",
        0
      ],
      "state_chaos": [
        "Chaos",
        "Chaos",
        0
      ],
      "state_harmony_bias": [
        "Harmony Bias",
        "Harmony Bias",
        0
      ],
      "state_lock": [
        "State Lock",
        "State Lock",
        0
      ],
      "harmony_source": [
        "Harmony Source",
        "Harmony Source",
        0
      ],
      "local_root": [
        "Local Root",
        "Local Root",
        0
      ],
      "local_scale": [
        "Local Scale",
        "Local Scale",
        0
      ],
      "low_note": [
        "Low Note",
        "Low Note",
        0
      ],
      "high_note": [
        "High Note",
        "High Note",
        0
      ],
      "full_range_travel": [
        "Full Range Travel",
        "Full Range Travel",
        0
      ],
      "pressure_base": [
        "Pressure Base",
        "Pressure Base",
        0
      ],
      "pressure_wander": [
        "Pressure Wander",
        "Pressure Wander",
        0
      ],
      "pressure_attack": [
        "Pressure Attack",
        "Pressure Attack",
        0
      ],
      "pressure_release": [
        "Pressure Release",
        "Pressure Release",
        0
      ],
      "pressure_resolution": [
        "Pressure Resolution",
        "Pressure Resolution",
        0
      ],
      "pressure_move": [
        "Pressure During Move",
        "Pressure During Move",
        0
      ],
      "pressure_min": [
        "Pressure Minimum",
        "Pressure Minimum",
        0
      ],
      "pressure_max": [
        "Pressure Maximum",
        "Pressure Maximum",
        0
      ],
      "pressure_curve": [
        "Pressure Curve",
        "Pressure Curve",
        0
      ],
      "bow_cc": [
        "Bow Speed CC",
        "Bow Speed CC",
        0
      ],
      "bow_base": [
        "Base Bow Speed",
        "Base Bow Speed",
        0
      ],
      "bow_wander": [
        "Bow Speed Wander",
        "Bow Speed Wander",
        0
      ],
      "position_mode": [
        "Position Mode",
        "Position Mode",
        0
      ],
      "travel_up": [
        "Travel Up Factor",
        "Travel Up Factor",
        0
      ],
      "travel_down": [
        "Travel Down Factor",
        "Travel Down Factor",
        0
      ]
    },
    "dependency_cache": [],
    "autosave": 0
  }
}
