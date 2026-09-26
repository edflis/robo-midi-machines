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
      1200,
      820
    ],
    "bglocked": 0,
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
    "statusbarvisible": 2,
    "toolbarvisible": 1,
    "lefttoolbarpinned": 0,
    "toptoolbarpinned": 0,
    "righttoolbarpinned": 0,
    "bottomtoolbarpinned": 0,
    "toolbars_unpinned_last_save": 0,
    "tallnewobj": 0,
    "boxanimatetime": 200,
    "enablehscroll": 1,
    "enablevscroll": 1,
    "devicewidth": 1170,
    "description": "Robo MIDI Delay v6: note-triggered Feedback Random, straight/dotted timing, Rate Wander, velocity decay and scale-aware pitch.",
    "digest": "Per-voice Feedback Random with compact controls, dotted rates, stepped Sample & Hold scope and dual themes.",
    "tags": "MIDI Delay Performance Mechanical Scale LFO Random",
    "boxes": [
      {
        "box": {
          "id": "panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            0,
            1120,
            180
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            1170,
            169
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.047,
            0.059,
            0.067,
            1
          ],
          "border": 0,
          "rounded": 10,
          "varname": "v6_panel"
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
            7,
            190,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            14,
            3,
            285,
            23
          ],
          "text": "ROBO MIDI DELAY  /  v6",
          "fontname": "Ableton Sans Medium",
          "fontsize": 17,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_title"
        }
      },
      {
        "box": {
          "id": "subtitle",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            825,
            9,
            278,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            715,
            6,
            310,
            16
          ],
          "text": "● LIVE SYNC     ● SCALE AWARE",
          "fontname": "Ableton Sans",
          "fontsize": 10,
          "textjustification": 2,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "varname": "v6_subtitle"
        }
      },
      {
        "box": {
          "id": "main_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            14,
            31,
            220,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            18,
            39,
            35,
            16
          ],
          "text": "MAIN",
          "fontsize": 11,
          "fontface": 1,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "varname": "v6_main_group"
        }
      },
      {
        "box": {
          "id": "rate_dial",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            14,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            18,
            75,
            70,
            70
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Rate",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Rate",
              "parameter_shortname": "Rate",
              "parameter_mmin": 0,
              "parameter_mmax": 1,
              "parameter_initial": [
                0.5
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 1,
              "parameter_steps": 0,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 0,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "rate_value",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            14,
            108,
            46,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            18,
            146,
            70,
            13
          ],
          "text": "1/16",
          "textjustification": 1,
          "fontname": "Ableton Sans Medium",
          "fontsize": 11,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "varname": "v6_rate_value"
        }
      },
      {
        "box": {
          "id": "rate_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            14,
            140,
            46,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            18,
            61,
            70,
            13
          ],
          "text": "RATE",
          "textjustification": 1,
          "fontsize": 10,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_rate_label"
        }
      },
      {
        "box": {
          "id": "dotted",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            65,
            72,
            64,
            23
          ],
          "presentation": 1,
          "presentation_rect": [
            630,
            4,
            76,
            20
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "Dotted",
          "mode": 1,
          "text": "STRAIGHT",
          "texton": "DOTTED",
          "rounded": 6,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Dotted",
              "parameter_shortname": "Dotted",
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
              "parameter_order": 1,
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
          },
          "bgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "bgoncolor": [
            0.31,
            0.83,
            0.77,
            0.82
          ],
          "activebgcolor": [
            0.14,
            0.17,
            0.19,
            1
          ],
          "activebgoncolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "textoncolor": [
            0.045,
            0.06,
            0.067,
            1
          ]
        }
      },
      {
        "box": {
          "id": "dotted_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            65,
            140,
            64,
            17
          ],
          "presentation": 0,
          "text": "DIVISIONS",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "feedback_dial",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            136,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            106,
            75,
            68,
            68
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Feedback",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Feedback",
              "parameter_shortname": "Feedback",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                25
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 0,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 2,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "feedback_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            130,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            102,
            61,
            76,
            13
          ],
          "text": "FEEDBACK",
          "textjustification": 1,
          "fontsize": 10,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_feedback_label"
        }
      },
      {
        "box": {
          "id": "feedback_random",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            280,
            72,
            64,
            23
          ],
          "presentation": 1,
          "presentation_rect": [
            140,
            38,
            40,
            22
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "Feedback Random",
          "mode": 1,
          "text": "OFF",
          "texton": "ON",
          "rounded": 6,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Feedback Random",
              "parameter_shortname": "Feedback Random",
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
              "parameter_order": 22,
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
          },
          "bgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "bgoncolor": [
            0.94,
            0.62,
            0.4,
            0.82
          ],
          "activebgcolor": [
            0.14,
            0.17,
            0.19,
            1
          ],
          "activebgoncolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "textoncolor": [
            0.045,
            0.06,
            0.067,
            1
          ]
        }
      },
      {
        "box": {
          "id": "feedback_random_amount",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            350,
            72,
            58,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            184,
            42,
            43,
            18
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Feedback Random Amount",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Feedback Random Amount",
              "parameter_shortname": "Feedback Random Amount",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                100
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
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
          },
          "activebgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "activeslidercolor": [
            0.94,
            0.62,
            0.4,
            0.35
          ],
          "activetricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "activetricolor2": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "tricolor2": [
            0.94,
            0.62,
            0.4,
            1
          ]
        }
      },
      {
        "box": {
          "id": "feedback_wander",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            414,
            72,
            58,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            233,
            42,
            45,
            18
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Feedback Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Feedback Wander",
              "parameter_shortname": "Feedback Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 50,
              "parameter_initial": [
                10
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 0,
              "parameter_steps": 51,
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
          },
          "activebgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "activeslidercolor": [
            0.94,
            0.62,
            0.4,
            0.35
          ],
          "activetricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "activetricolor2": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "tricolor2": [
            0.94,
            0.62,
            0.4,
            1
          ]
        }
      },
      {
        "box": {
          "id": "feedback_random_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            280,
            54,
            92,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            58,
            40,
            78,
            14
          ],
          "text": "FEEDBACK RANDOM",
          "fontsize": 7,
          "fontface": 1,
          "textcolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "textjustification": 1,
          "varname": "v6_feedback_random_group"
        }
      },
      {
        "box": {
          "id": "feedback_random_amount_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            350,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            184,
            34,
            43,
            8
          ],
          "text": "AMOUNT",
          "textjustification": 1,
          "fontsize": 7,
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "varname": "v6_feedback_random_amount_label"
        }
      },
      {
        "box": {
          "id": "feedback_wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            414,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            233,
            34,
            45,
            8
          ],
          "text": "WANDER",
          "textjustification": 1,
          "fontsize": 7,
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "varname": "v6_feedback_wander_label"
        }
      },
      {
        "box": {
          "id": "mix_dial",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            190,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            208,
            75,
            68,
            68
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Mix",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Mix",
              "parameter_shortname": "Mix",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                50
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 0,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 3,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "mix_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            190,
            140,
            46,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            204,
            61,
            76,
            13
          ],
          "text": "MIX",
          "textjustification": 1,
          "fontsize": 10,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_mix_label"
        }
      },
      {
        "box": {
          "id": "minimum_gate",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            390,
            4,
            82,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            394,
            4,
            82,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Minimum Gate",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Minimum Gate",
              "parameter_shortname": "Minimum Gate",
              "parameter_mmin": 1,
              "parameter_mmax": 200,
              "parameter_initial": [
                30
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 2,
              "parameter_steps": 200,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 20,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "activebgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "activeslidercolor": [
            0.31,
            0.83,
            0.77,
            0.35
          ],
          "activetricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "activetricolor2": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "tricolor2": [
            0.31,
            0.83,
            0.77,
            1
          ]
        }
      },
      {
        "box": {
          "id": "minimum_gate_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            310,
            6,
            76,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            310,
            6,
            76,
            16
          ],
          "text": "MIN GATE",
          "textjustification": 2,
          "fontsize": 10,
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "varname": "v6_minimum_gate_label"
        }
      },
      {
        "box": {
          "id": "velocity_decay",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            120,
            38,
            64,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            558,
            4,
            64,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Velocity Decay",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Velocity Decay",
              "parameter_shortname": "Velocity Decay",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                75
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 101,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 21,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "activebgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "activeslidercolor": [
            0.31,
            0.83,
            0.77,
            0.35
          ],
          "activetricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "activetricolor2": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "tricolor2": [
            0.31,
            0.83,
            0.77,
            1
          ]
        }
      },
      {
        "box": {
          "id": "velocity_decay_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            58,
            42,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            485,
            6,
            65,
            16
          ],
          "text": "VEL DECAY",
          "textjustification": 2,
          "fontsize": 9,
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "varname": "v6_velocity_decay_label"
        }
      },
      {
        "box": {
          "id": "random_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            246,
            31,
            210,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            308,
            39,
            80,
            16
          ],
          "text": "RANDOM",
          "fontsize": 11,
          "fontface": 1,
          "textcolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "varname": "v6_random_group"
        }
      },
      {
        "box": {
          "id": "random_rate",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            246,
            72,
            64,
            23
          ],
          "presentation": 1,
          "presentation_rect": [
            390,
            38,
            98,
            22
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "Random Rate",
          "mode": 1,
          "text": "RANDOM OFF",
          "texton": "RANDOM ON",
          "rounded": 6,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Random Rate",
              "parameter_shortname": "Random Rate",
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
              "parameter_order": 4,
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
          },
          "bgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "bgoncolor": [
            0.94,
            0.62,
            0.4,
            0.82
          ],
          "activebgcolor": [
            0.14,
            0.17,
            0.19,
            1
          ],
          "activebgoncolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "textoncolor": [
            0.045,
            0.06,
            0.067,
            1
          ]
        }
      },
      {
        "box": {
          "id": "random_rate_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            246,
            140,
            64,
            17
          ],
          "presentation": 0,
          "text": "RANDOM",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "random_amount",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            315,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            320,
            75,
            55,
            55
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Random Amount",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Random Amount",
              "parameter_shortname": "Random Amount",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 0,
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
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "random_amount_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            309,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            318,
            61,
            59,
            13
          ],
          "text": "AMOUNT",
          "textjustification": 1,
          "fontsize": 10,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_random_amount_label"
        }
      },
      {
        "box": {
          "id": "random_wander",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            405,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            415,
            75,
            55,
            55
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Rate Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Rate Wander",
              "parameter_shortname": "Rate Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 6,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 7,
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
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.94,
            0.62,
            0.4,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "random_wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            399,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            406,
            61,
            73,
            13
          ],
          "text": "WANDER",
          "textjustification": 1,
          "fontsize": 10,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_random_wander_label"
        }
      },
      {
        "box": {
          "id": "pitch_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            478,
            31,
            272,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            516,
            39,
            60,
            16
          ],
          "text": "PITCH",
          "fontsize": 11,
          "fontface": 1,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "varname": "v6_pitch_group"
        }
      },
      {
        "box": {
          "id": "pitch_mode",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            478,
            57,
            88,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            580,
            38,
            221,
            22
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pitch Mode",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pitch Mode",
              "parameter_shortname": "Pitch Mode",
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
              "parameter_order": 8,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Off",
                "Fixed",
                "Scale",
                "Random Scale"
              ]
            }
          },
          "bgcolor": [
            0.105,
            0.13,
            0.145,
            1
          ],
          "elementcolor": [
            0.2,
            0.25,
            0.27,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.31,
            0.83,
            0.77,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pitch_mode_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            478,
            140,
            88,
            17
          ],
          "presentation": 0,
          "text": "MODE",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pitch_dial",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            573,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            516,
            75,
            55,
            55
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pitch",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pitch",
              "parameter_shortname": "Pitch",
              "parameter_mmin": -24,
              "parameter_mmax": 24,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 7,
              "parameter_steps": 49,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 9,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pitch_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            567,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            512,
            61,
            63,
            13
          ],
          "text": "FIXED",
          "textjustification": 1,
          "fontsize": 9,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_pitch_label"
        }
      },
      {
        "box": {
          "id": "scale_step",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            627,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            583,
            75,
            55,
            55
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Scale Step",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Scale Step",
              "parameter_shortname": "Scale Step",
              "parameter_mmin": -8,
              "parameter_mmax": 8,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 17,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 10,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "scale_step_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            621,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            577,
            61,
            67,
            13
          ],
          "text": "SCALE STEP",
          "textjustification": 1,
          "fontsize": 9,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_scale_step_label"
        }
      },
      {
        "box": {
          "id": "pitch_min",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            681,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            660,
            75,
            45,
            45
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pitch Min",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pitch Min",
              "parameter_shortname": "Pitch Min",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 8,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 11,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pitch_min_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            681,
            140,
            46,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            653,
            61,
            59,
            13
          ],
          "text": "LOW NOTE",
          "textjustification": 1,
          "fontsize": 9,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_pitch_min_label"
        }
      },
      {
        "box": {
          "id": "pitch_max",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            731,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            736,
            75,
            45,
            45
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pitch Max",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pitch Max",
              "parameter_shortname": "Pitch Max",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                127
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 8,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 12,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0
            }
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "pitch_max_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            731,
            140,
            46,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            726,
            61,
            65,
            13
          ],
          "text": "HIGH NOTE",
          "textjustification": 1,
          "fontsize": 9,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_pitch_max_label"
        }
      },
      {
        "box": {
          "id": "scale_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            478,
            153,
            299,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            516,
            143,
            285,
            15
          ],
          "text": "LIVE: CHROMATIC",
          "fontsize": 10,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "textjustification": 0,
          "varname": "v6_scale_status"
        }
      },
      {
        "box": {
          "id": "lfo_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            790,
            31,
            255,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            829,
            39,
            52,
            16
          ],
          "text": "LFO",
          "fontsize": 11,
          "fontface": 1,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "varname": "v6_lfo_group"
        }
      },
      {
        "box": {
          "id": "lfo_on",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            790,
            57,
            47,
            23
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            38,
            50,
            22
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "LFO On",
          "mode": 1,
          "text": "OFF",
          "texton": "ON",
          "rounded": 6,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO On",
              "parameter_shortname": "LFO On",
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
              "parameter_order": 13,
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
          },
          "bgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "bgoncolor": [
            0.31,
            0.83,
            0.77,
            0.82
          ],
          "activebgcolor": [
            0.14,
            0.17,
            0.19,
            1
          ],
          "activebgoncolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "textoncolor": [
            0.045,
            0.06,
            0.067,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_on_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            790,
            140,
            47,
            17
          ],
          "presentation": 0,
          "text": "LFO",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_shape",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            843,
            57,
            78,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1012,
            38,
            140,
            22
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "LFO Shape",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO Shape",
              "parameter_shortname": "LFO Shape",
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
              "parameter_order": 14,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Sine",
                "Triangle",
                "Saw Up",
                "Saw Down",
                "Square",
                "S&H"
              ]
            }
          },
          "bgcolor": [
            0.105,
            0.13,
            0.145,
            1
          ],
          "elementcolor": [
            0.2,
            0.25,
            0.27,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.31,
            0.83,
            0.77,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_shape_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            843,
            140,
            78,
            17
          ],
          "presentation": 0,
          "text": "SHAPE",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_rate",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            928,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            1022,
            82,
            50,
            50
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "LFO Rate",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO Rate",
              "parameter_shortname": "LFO Rate",
              "parameter_mmin": 0,
              "parameter_mmax": 1,
              "parameter_initial": [
                0.6
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 1,
              "parameter_steps": 0,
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
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_rate_value",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            928,
            108,
            46,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            1017,
            135,
            60,
            15
          ],
          "text": "1/4",
          "textjustification": 1,
          "fontsize": 10,
          "textcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "varname": "v6_lfo_rate_value"
        }
      },
      {
        "box": {
          "id": "lfo_rate_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            922,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            1017,
            64,
            60,
            15
          ],
          "text": "LFO RATE",
          "textjustification": 1,
          "fontsize": 9,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_lfo_rate_label"
        }
      },
      {
        "box": {
          "id": "lfo_sync",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            979,
            57,
            52,
            23
          ],
          "presentation": 1,
          "presentation_rect": [
            940,
            38,
            65,
            22
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "LFO Sync",
          "mode": 1,
          "text": "FREE",
          "texton": "SYNC",
          "rounded": 6,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO Sync",
              "parameter_shortname": "LFO Sync",
              "parameter_mmin": 0,
              "parameter_mmax": 1,
              "parameter_initial": [
                1
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 2,
              "parameter_unitstyle": 9,
              "parameter_steps": 2,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 16,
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
          },
          "bgcolor": [
            0.11,
            0.135,
            0.15,
            1
          ],
          "bgoncolor": [
            0.31,
            0.83,
            0.77,
            0.82
          ],
          "activebgcolor": [
            0.14,
            0.17,
            0.19,
            1
          ],
          "activebgoncolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "textoncolor": [
            0.045,
            0.06,
            0.067,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_sync_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            979,
            140,
            52,
            17
          ],
          "presentation": 0,
          "text": "MODE",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_depth",
          "maxclass": "live.dial",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            1037,
            61,
            46,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            1090,
            82,
            50,
            50
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "LFO Depth",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO Depth",
              "parameter_shortname": "LFO Depth",
              "parameter_mmin": 0,
              "parameter_mmax": 100,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 5,
              "parameter_steps": 0,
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
          },
          "dialcolor": [
            0.12,
            0.15,
            0.17,
            1
          ],
          "fgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "needlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "activedialcolor": [
            0.15,
            0.18,
            0.2,
            1
          ],
          "activefgdialcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "activeneedlecolor": [
            0.91,
            0.94,
            0.95,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_depth_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1031,
            140,
            58,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            1085,
            64,
            60,
            15
          ],
          "text": "DEPTH",
          "textjustification": 1,
          "fontsize": 9,
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "varname": "v6_lfo_depth_label"
        }
      },
      {
        "box": {
          "id": "lfo_destination",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            790,
            91,
            131,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            829,
            64,
            150,
            22
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "LFO Destination",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO Destination",
              "parameter_shortname": "LFO Destination",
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
              "parameter_order": 18,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Feedback",
                "Mix",
                "Pitch",
                "Rate",
                "Random Amount"
              ]
            }
          },
          "bgcolor": [
            0.105,
            0.13,
            0.145,
            1
          ],
          "elementcolor": [
            0.2,
            0.25,
            0.27,
            1
          ],
          "textcolor": [
            0.91,
            0.94,
            0.95,
            1
          ],
          "tricolor": [
            0.94,
            0.62,
            0.4,
            1
          ]
        }
      },
      {
        "box": {
          "id": "lfo_indicator",
          "maxclass": "live.slider",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            979,
            96,
            110,
            15
          ],
          "presentation": 0,
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 0,
          "floatoutput": 1,
          "orientation": 0,
          "size": 1,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "LFO Indicator",
              "parameter_shortname": "LFO Indicator",
              "parameter_mmin": -1,
              "parameter_mmax": 1,
              "parameter_initial": [
                0
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 0,
              "parameter_unitstyle": 0,
              "parameter_steps": 0,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 0,
              "parameter_order": 99,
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
          "id": "panic",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            1096,
            57,
            18,
            78
          ],
          "presentation": 0,
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 0,
          "mode": 0,
          "text": "!",
          "texton": "!",
          "rounded": 6,
          "activebgcolor": [
            0.4,
            0.08,
            0.08,
            1
          ],
          "activebgoncolor": [
            0.85,
            0.15,
            0.12,
            1
          ]
        }
      },
      {
        "box": {
          "id": "panic_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1088,
            140,
            34,
            17
          ],
          "presentation": 0,
          "text": "PANIC",
          "textjustification": 1,
          "fontsize": 8,
          "textcolor": [
            0.64,
            0.68,
            0.74,
            1
          ]
        }
      },
      {
        "box": {
          "id": "midiin",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            30,
            240,
            45,
            22
          ],
          "text": "midiin",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "core",
          "maxclass": "newobj",
          "text": "v8 3 1 @embed 1",
          "filename": "robo-midi-delay-v6-core.js",
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "patching_rect": [
            110,
            240,
            120,
            22
          ],
          "saved_object_attributes": {
            "parameter_enable": 0
          },
          "textfile": {
            "text": "/*\n * Robo MIDI Delay — embedded Max V8 core\n *\n * The original raw-MIDI parser, Max [pipe] scheduler, note ownership and panic\n * system are retained. JavaScript only plans events; one [pipe] times repeat\n * positions in Live-synchronised ticks and a second [pipe] applies any final\n * millisecond gate extension. A selected rate, gate and all generated pitches\n * are captured by each input voice, so later control/LFO changes are never\n * retroactive.\n *\n * Outlets:\n *   0: raw MIDI bytes for [midiout]\n *   1: scheduler commands: \"schedule <ticks> <event-id>\",\n *      \"schedule_ms <milliseconds> <event-id>\" or \"clear\"\n *   2: tagged UI updates\n */\n\nconst TICKS_PER_QUARTER = 480;\n// v6 retains the expanded, bounded tail range from v4.\nconst MAX_REPEATS = 64;\n\nconst STRAIGHT_RATES = [\n    { label: \"1/2\", ticks: 960 },\n    { label: \"1/4\", ticks: 480 },\n    { label: \"1/8\", ticks: 240 },\n    { label: \"1/16\", ticks: 120 },\n    { label: \"1/32\", ticks: 60 },\n    { label: \"1/64\", ticks: 30 },\n    { label: \"1/96\", ticks: 20 }\n];\n\n// Ordered from slowest to fastest so adjacent indices are always adjacent\n// musical durations. Dotted values are exactly 1.5 times their base value.\nconst DOTTED_RATES = [\n    { label: \"1/2.\", ticks: 1440 },\n    { label: \"1/2\", ticks: 960 },\n    { label: \"1/4.\", ticks: 720 },\n    { label: \"1/4\", ticks: 480 },\n    { label: \"1/8.\", ticks: 360 },\n    { label: \"1/8\", ticks: 240 },\n    { label: \"1/16.\", ticks: 180 },\n    { label: \"1/16\", ticks: 120 },\n    { label: \"1/32.\", ticks: 90 },\n    { label: \"1/32\", ticks: 60 },\n    { label: \"1/64.\", ticks: 45 },\n    { label: \"1/64\", ticks: 30 },\n    { label: \"1/96\", ticks: 20 }\n];\n\nconst LFO_SYNC_RATES = [\n    { label: \"8 bars\", bars: 8 },\n    { label: \"4 bars\", bars: 4 },\n    { label: \"2 bars\", bars: 2 },\n    { label: \"1 bar\", bars: 1 },\n    { label: \"1/2\", ticks: 960 },\n    { label: \"1/4\", ticks: 480 },\n    { label: \"1/8\", ticks: 240 },\n    { label: \"1/16\", ticks: 120 },\n    { label: \"1/32\", ticks: 60 },\n    { label: \"1/64\", ticks: 30 }\n];\n\nconst CHROMATIC_INTERVALS = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];\n\nlet rateNormalized = 0.5;\nlet dottedEnabled = false;\nlet feedbackPercent = 25;\nlet feedbackRandomEnabled = false;\nlet feedbackRandomAmountPercent = 100;\nlet feedbackWanderPoints = 10;\nlet mixPercent = 50;\nlet minimumGateMilliseconds = 30;\nlet velocityDecayPercent = 75;\n\nlet randomRateEnabled = false;\nlet randomAmountPercent = 0;\nlet randomWanderSteps = 0;\n\n// Fixed is the default so old Sets retain their previous pitch behaviour.\nlet pitchModeIndex = 1; // 0 Off, 1 Fixed, 2 Scale, 3 Random Scale\nlet pitchPerRepeat = 0;\nlet scaleStepPerRepeat = 1;\nlet pitchMinNote = 0;\nlet pitchMaxNote = 127;\nlet activeScaleIntervals = CHROMATIC_INTERVALS.slice();\n\nlet lfoEnabled = false;\nlet lfoShapeIndex = 0;\nlet lfoSyncEnabled = true;\nlet lfoRateNormalized = 0.6;\nlet lfoDepthPercent = 0;\nlet lfoDestinationIndex = 0;\nlet lfoPhase = 0;\nlet lfoBipolarValue = 0;\nlet lfoSampleHoldValue = 0;\nlet lfoCycleKey = null;\nlet lfoFreeEpochMs = null;\nlet timeSignatureNumerator = 4;\nlet timeSignatureDenominator = 4;\n\nlet randomState = 0x51F15EED;\n// A separate stream keeps note-triggered Feedback Random independent from\n// Rate Random and the LFO's Sample & Hold cycle.\nlet feedbackRandomState = 0x7A31C4D9;\nlet nextEventId = 1;\nconst pendingEvents = new Map();\nconst heldInputVoices = new Map();\nconst activeOutputNotes = new Map();\n\n// Notes are buffered until complete; non-note MIDI is passed through.\nlet runningStatus = 0;\nlet midiData = [];\nlet systemBytesRemaining = 0;\nlet inSysex = false;\n\nfunction clamp(value, low, high) {\n    return Math.min(high, Math.max(low, value));\n}\n\nfunction positiveModulo(value, modulus) {\n    return ((value % modulus) + modulus) % modulus;\n}\n\nfunction nextRandom() {\n    // xorshift32: deterministic, fast, bounded and repeatable in tests.\n    randomState ^= randomState << 13;\n    randomState ^= randomState >>> 17;\n    randomState ^= randomState << 5;\n    randomState >>>= 0;\n    return randomState / 4294967296;\n}\n\nfunction nextFeedbackRandom() {\n    feedbackRandomState ^= feedbackRandomState << 13;\n    feedbackRandomState ^= feedbackRandomState >>> 17;\n    feedbackRandomState ^= feedbackRandomState << 5;\n    feedbackRandomState >>>= 0;\n    return feedbackRandomState / 4294967296;\n}\n\nfunction set_seed(value) {\n    const next = Math.round(Number(value)) >>> 0;\n    randomState = next || 0x51F15EED;\n    feedbackRandomState = ((next ^ 0x7A31C4D9) >>> 0) || 0x7A31C4D9;\n}\n\nfunction rateTable() {\n    return dottedEnabled ? DOTTED_RATES : STRAIGHT_RATES;\n}\n\nfunction rateIndexFromNormalized(normalized, table) {\n    return Math.round(clamp(Number(normalized), 0, 1) * (table.length - 1));\n}\n\nfunction currentRate() {\n    const table = rateTable();\n    const index = rateIndexFromNormalized(rateNormalized, table);\n    return { label: table[index].label, ticks: table[index].ticks, index: index };\n}\n\nfunction updateRateLabel() {\n    outlet(2, \"rate_label\", currentRate().label);\n}\n\nfunction nearestRateIndexForTicks(table, targetTicks) {\n    let nearestIndex = 0;\n    let nearestDistance = Infinity;\n    for (let index = 0; index < table.length; index++) {\n        const distance = Math.abs(Math.log(table[index].ticks / targetTicks));\n        if (distance < nearestDistance) {\n            nearestDistance = distance;\n            nearestIndex = index;\n        }\n    }\n    return nearestIndex;\n}\n\nfunction lfoSyncRate() {\n    const index = rateIndexFromNormalized(lfoRateNormalized, LFO_SYNC_RATES);\n    return LFO_SYNC_RATES[index];\n}\n\nfunction lfoFrequencyHz() {\n    return 0.01 * Math.pow(2000, clamp(lfoRateNormalized, 0, 1));\n}\n\nfunction updateLfoRateLabel() {\n    if (lfoSyncEnabled) {\n        outlet(2, \"lfo_rate_label\", lfoSyncRate().label);\n    } else {\n        const hz = lfoFrequencyHz();\n        outlet(2, \"lfo_rate_label\", hz < 1 ? hz.toFixed(2) + \" Hz\" : hz.toFixed(1) + \" Hz\");\n    }\n}\n\nfunction repeatCount(effectiveFeedback) {\n    if (effectiveFeedback <= 0) return 0;\n    return Math.max(1, Math.ceil((effectiveFeedback / 100) * MAX_REPEATS));\n}\n\nfunction scaledVelocity(velocity, proportion) {\n    return clamp(Math.round(velocity * proportion), 0, 127);\n}\n\nfunction noteKey(channel, note) {\n    return channel + \":\" + note;\n}\n\nfunction queueFor(channel, note) {\n    const key = noteKey(channel, note);\n    if (!heldInputVoices.has(key)) heldInputVoices.set(key, []);\n    return heldInputVoices.get(key);\n}\n\nfunction outputMidi(status, data1, data2) {\n    if (data2 === undefined) outlet(0, status, data1);\n    else outlet(0, status, data1, data2);\n}\n\nfunction emitNoteOn(channel, note, velocity) {\n    if (velocity <= 0 || note < 0 || note > 127) return;\n    const key = noteKey(channel, note);\n    activeOutputNotes.set(key, (activeOutputNotes.get(key) || 0) + 1);\n    outputMidi(0x90 | channel, note, velocity);\n}\n\nfunction emitNoteOff(channel, note, releaseVelocity) {\n    const key = noteKey(channel, note);\n    const count = activeOutputNotes.get(key) || 0;\n    if (count <= 0) return;\n    if (count === 1) {\n        activeOutputNotes.delete(key);\n        outputMidi(0x80 | channel, note, clamp(releaseVelocity || 0, 0, 127));\n    } else {\n        activeOutputNotes.set(key, count - 1);\n    }\n}\n\nfunction scheduleEvent(delayTicks, event) {\n    const id = nextEventId++;\n    pendingEvents.set(id, event);\n    outlet(1, \"schedule\", Math.max(0, Math.round(delayTicks)), id);\n}\n\nfunction scheduleEventMilliseconds(delayMilliseconds, event) {\n    const id = nextEventId++;\n    pendingEvents.set(id, event);\n    outlet(1, \"schedule_ms\", Math.max(0, Number(delayMilliseconds) || 0), id);\n}\n\nfunction finishRepeatOff(repeat, releaseVelocity, requiredDurationMilliseconds) {\n    if (repeat.startedAtMilliseconds === null) {\n        // This is only expected when a zero-length input note makes the two\n        // tick-scheduled events coincide. The note-on will start the gate.\n        repeat.pendingOff = {\n            velocity: releaseVelocity,\n            durationMilliseconds: requiredDurationMilliseconds\n        };\n        return;\n    }\n\n    const elapsed = Math.max(0, Date.now() - repeat.startedAtMilliseconds);\n    const remaining = Math.max(0, requiredDurationMilliseconds - elapsed);\n    if (remaining > 0) {\n        scheduleEventMilliseconds(remaining, {\n            kind: \"off\",\n            channel: repeat.channel,\n            note: repeat.note,\n            velocity: releaseVelocity\n        });\n    } else {\n        emitNoteOff(repeat.channel, repeat.note, releaseVelocity);\n    }\n}\n\nfunction emit(id) {\n    const eventId = Math.round(Number(id));\n    const event = pendingEvents.get(eventId);\n    if (!event) return;\n    pendingEvents.delete(eventId);\n    if (event.kind === \"on\") {\n        if (event.repeat) {\n            event.repeat.startedAtMilliseconds = Date.now();\n            emitNoteOn(event.channel, event.note, event.velocity);\n            if (event.repeat.pendingOff) {\n                const pending = event.repeat.pendingOff;\n                event.repeat.pendingOff = null;\n                finishRepeatOff(event.repeat, pending.velocity, pending.durationMilliseconds);\n            }\n        } else emitNoteOn(event.channel, event.note, event.velocity);\n    } else if (event.kind === \"off\") {\n        emitNoteOff(event.channel, event.note, event.velocity);\n    } else if (event.kind === \"repeat_off_request\") {\n        finishRepeatOff(event.repeat, event.velocity, event.durationMilliseconds);\n    }\n}\n\nfunction feedbackForNewVoice() {\n    if (!feedbackRandomEnabled || feedbackRandomAmountPercent <= 0) return feedbackPercent;\n    if (nextFeedbackRandom() >= (feedbackRandomAmountPercent / 100)) return feedbackPercent;\n    const minimum = Math.max(0, feedbackPercent - feedbackWanderPoints);\n    const maximum = Math.min(100, feedbackPercent + feedbackWanderPoints);\n    return minimum + (nextFeedbackRandom() * (maximum - minimum));\n}\n\nfunction effectiveControlsForNewVoice(baseFeedback) {\n    const modulation = lfoEnabled ? lfoBipolarValue * (lfoDepthPercent / 100) : 0;\n    const controls = {\n        feedback: baseFeedback,\n        mix: mixPercent,\n        velocityDecay: velocityDecayPercent,\n        fixedPitch: pitchPerRepeat,\n        scaleStep: scaleStepPerRepeat,\n        rateIndexOffset: 0,\n        randomAmount: randomAmountPercent\n    };\n\n    if (lfoDestinationIndex === 0) controls.feedback = clamp(baseFeedback + (modulation * 100), 0, 100);\n    else if (lfoDestinationIndex === 1) controls.mix = clamp(mixPercent + (modulation * 100), 0, 100);\n    else if (lfoDestinationIndex === 2) {\n        if (pitchModeIndex === 1) controls.fixedPitch = clamp(Math.round(pitchPerRepeat + (modulation * 24)), -24, 24);\n        else if (pitchModeIndex === 2) controls.scaleStep = clamp(Math.round(scaleStepPerRepeat + (modulation * 8)), -8, 8);\n    } else if (lfoDestinationIndex === 3) controls.rateIndexOffset = modulation;\n    else if (lfoDestinationIndex === 4) controls.randomAmount = clamp(randomAmountPercent + (modulation * 100), 0, 100);\n    return controls;\n}\n\nfunction chooseRateForNewVoice(controls) {\n    const table = rateTable();\n    const baseIndex = rateIndexFromNormalized(rateNormalized, table);\n    const lastIndex = table.length - 1;\n    let selectedIndex = baseIndex;\n\n    if (randomRateEnabled && controls.randomAmount > 0 && nextRandom() < (controls.randomAmount / 100)) {\n        const low = Math.max(0, baseIndex - randomWanderSteps);\n        const high = Math.min(lastIndex, baseIndex + randomWanderSteps);\n        selectedIndex = low + Math.floor(nextRandom() * ((high - low) + 1));\n    }\n\n    selectedIndex = clamp(\n        Math.round(selectedIndex + (controls.rateIndexOffset * lastIndex)),\n        0,\n        lastIndex\n    );\n\n    const selected = table[selectedIndex];\n    return { label: selected.label, ticks: selected.ticks, index: selectedIndex };\n}\n\nfunction normalizedPitchRange() {\n    return {\n        minimum: Math.min(pitchMinNote, pitchMaxNote),\n        maximum: Math.max(pitchMinNote, pitchMaxNote)\n    };\n}\n\nfunction wrapPitchIntoRange(pitch, minimum, maximum) {\n    let wrapped = Math.round(pitch);\n    while (wrapped > maximum) wrapped -= 12;\n    while (wrapped < minimum) wrapped += 12;\n    if (wrapped < minimum || wrapped > maximum || wrapped < 0 || wrapped > 127) return null;\n    return wrapped;\n}\n\nfunction pitchIsInScale(pitch) {\n    return activeScaleIntervals.indexOf(positiveModulo(Math.round(pitch), 12)) >= 0;\n}\n\nfunction nearestScalePitch(pitch) {\n    const rounded = Math.round(pitch);\n    if (pitchIsInScale(rounded)) return rounded;\n    for (let distance = 1; distance <= 12; distance++) {\n        if (pitchIsInScale(rounded - distance)) return rounded - distance;\n        if (pitchIsInScale(rounded + distance)) return rounded + distance;\n    }\n    return rounded;\n}\n\nfunction moveByScaleDegrees(pitch, degreeOffset) {\n    let current = nearestScalePitch(pitch);\n    const direction = degreeOffset < 0 ? -1 : 1;\n    let remaining = Math.abs(Math.round(degreeOffset));\n    while (remaining > 0) {\n        current += direction;\n        if (pitchIsInScale(current)) remaining--;\n    }\n    return current;\n}\n\nfunction validScaleNotesInRange(minimum, maximum) {\n    const notes = [];\n    for (let note = Math.max(0, minimum); note <= Math.min(127, maximum); note++) {\n        if (pitchIsInScale(note)) notes.push(note);\n    }\n    return notes;\n}\n\nfunction repeatedPitch(inputNote, repeatIndex, controls, range) {\n    if (pitchModeIndex === 0) return inputNote;\n    if (pitchModeIndex === 1) {\n        return wrapPitchIntoRange(inputNote + (controls.fixedPitch * repeatIndex), range.minimum, range.maximum);\n    }\n    if (pitchModeIndex === 2) {\n        const scalePitch = moveByScaleDegrees(inputNote, controls.scaleStep * repeatIndex);\n        return wrapPitchIntoRange(scalePitch, range.minimum, range.maximum);\n    }\n    const choices = validScaleNotesInRange(range.minimum, range.maximum);\n    if (choices.length === 0) return null;\n    return choices[Math.floor(nextRandom() * choices.length)];\n}\n\nfunction handleNoteOn(channel, note, velocity) {\n    // Feedback Random is chosen only here. The optional LFO contribution is\n    // then sampled once as before, and the final value is captured by voice.\n    const controls = effectiveControlsForNewVoice(feedbackForNewVoice());\n    const selectedRate = chooseRateForNewVoice(controls);\n    const repeats = repeatCount(controls.feedback);\n    const dryVelocity = scaledVelocity(velocity, 1 - (controls.mix / 100));\n    const wetVelocity = scaledVelocity(velocity, controls.mix / 100);\n    const range = normalizedPitchRange();\n\n    const voice = {\n        channel: channel,\n        inputNote: note,\n        inputStartedAtMilliseconds: Date.now(),\n        minimumGateMilliseconds: minimumGateMilliseconds,\n        drySent: dryVelocity > 0,\n        selectedFeedback: controls.feedback,\n        selectedRate: selectedRate,\n        intervalTicks: selectedRate.ticks,\n        repeats: []\n    };\n\n    if (voice.drySent) emitNoteOn(channel, note, dryVelocity);\n    const decayAmount = controls.velocityDecay / 100;\n    if (wetVelocity > 0) {\n        for (let repeatIndex = 1; repeatIndex <= repeats; repeatIndex++) {\n            const repeatVelocity = Math.round(\n                wetVelocity * Math.pow(decayAmount, repeatIndex)\n            );\n            // Velocity Decay can end a voice before Feedback's potential\n            // repeat count. Never create a velocity-zero Note On.\n            if (repeatVelocity < 1) break;\n            const noteForRepeat = repeatedPitch(note, repeatIndex, controls, range);\n            if (noteForRepeat === null || noteForRepeat < 0 || noteForRepeat > 127) continue;\n            const delayTicks = selectedRate.ticks * repeatIndex;\n            const repeated = {\n                channel: channel,\n                note: noteForRepeat,\n                delayTicks: delayTicks,\n                startedAtMilliseconds: null,\n                pendingOff: null\n            };\n            voice.repeats.push(repeated);\n            scheduleEvent(delayTicks, {\n                kind: \"on\", channel: channel, note: noteForRepeat,\n                velocity: clamp(repeatVelocity, 1, 127), repeat: repeated\n            });\n        }\n    }\n    queueFor(channel, note).push(voice);\n}\n\nfunction handleNoteOff(channel, note, releaseVelocity) {\n    const key = noteKey(channel, note);\n    const voices = heldInputVoices.get(key);\n    if (!voices || voices.length === 0) return;\n\n    const voice = voices.shift();\n    if (voices.length === 0) heldInputVoices.delete(key);\n    if (voice.drySent) emitNoteOff(channel, note, releaseVelocity);\n    const originalDurationMilliseconds = Math.max(0, Date.now() - voice.inputStartedAtMilliseconds);\n    const requiredDurationMilliseconds = Math.max(\n        originalDurationMilliseconds,\n        voice.minimumGateMilliseconds\n    );\n    for (const repeated of voice.repeats) {\n        scheduleEvent(repeated.delayTicks, {\n            kind: \"repeat_off_request\",\n            repeat: repeated,\n            velocity: releaseVelocity,\n            durationMilliseconds: requiredDurationMilliseconds\n        });\n    }\n}\n\nfunction processChannelMessage(status, data) {\n    const kind = status & 0xF0;\n    const channel = status & 0x0F;\n    if (kind === 0x90 && data[1] > 0) handleNoteOn(channel, data[0], data[1]);\n    else if (kind === 0x80 || (kind === 0x90 && data[1] === 0)) {\n        handleNoteOff(channel, data[0], kind === 0x80 ? data[1] : 0);\n    } else outputMidi(status, data[0], data.length > 1 ? data[1] : undefined);\n}\n\nfunction channelMessageLength(status) {\n    const kind = status & 0xF0;\n    return (kind === 0xC0 || kind === 0xD0) ? 1 : 2;\n}\n\nfunction systemMessageLength(status) {\n    if (status === 0xF1 || status === 0xF3) return 1;\n    if (status === 0xF2) return 2;\n    return 0;\n}\n\nfunction msg_int(value) {\n    const byte = clamp(Math.round(Number(value)), 0, 255);\n    if (byte >= 0xF8) {\n        outlet(0, byte);\n        return;\n    }\n    if (inSysex) {\n        outlet(0, byte);\n        if (byte === 0xF7) inSysex = false;\n        return;\n    }\n    if (systemBytesRemaining > 0 && byte < 0x80) {\n        outlet(0, byte);\n        systemBytesRemaining--;\n        return;\n    }\n    if (byte >= 0x80) {\n        midiData = [];\n        if (byte >= 0xF0) {\n            runningStatus = 0;\n            outlet(0, byte);\n            if (byte === 0xF0) inSysex = true;\n            else systemBytesRemaining = systemMessageLength(byte);\n        } else runningStatus = byte;\n        return;\n    }\n    if (!runningStatus) {\n        outlet(0, byte);\n        return;\n    }\n    midiData.push(byte);\n    const needed = channelMessageLength(runningStatus);\n    if (midiData.length >= needed) {\n        processChannelMessage(runningStatus, midiData.slice(0, needed));\n        midiData = [];\n    }\n}\n\nfunction waveformValue(phase) {\n    if (lfoShapeIndex === 0) return Math.sin(phase * Math.PI * 2);\n    if (lfoShapeIndex === 1) return 1 - (4 * Math.abs(phase - 0.5));\n    if (lfoShapeIndex === 2) return (2 * phase) - 1;\n    if (lfoShapeIndex === 3) return 1 - (2 * phase);\n    if (lfoShapeIndex === 4) return phase < 0.5 ? 1 : -1;\n    return lfoSampleHoldValue;\n}\n\nfunction syncLfoIntervalTicks() {\n    const selected = lfoSyncRate();\n    if (selected.ticks) return selected.ticks;\n    const barTicks = timeSignatureNumerator * TICKS_PER_QUARTER * (4 / timeSignatureDenominator);\n    return Math.max(1, barTicks * selected.bars);\n}\n\nfunction updateSampleAndHold(cycleKey) {\n    if (lfoShapeIndex === 5 && cycleKey !== lfoCycleKey) {\n        lfoSampleHoldValue = (nextRandom() * 2) - 1;\n        // Presentation-only history uses the exact held value driving the LFO.\n        outlet(2, \"lfo_sample\", lfoSampleHoldValue);\n    }\n    lfoCycleKey = cycleKey;\n}\n\nfunction lfo_tick(rawTicks, optionalNowMs) {\n    if (lfoSyncEnabled) {\n        const interval = syncLfoIntervalTicks();\n        const ticks = Number(rawTicks) || 0;\n        const cycle = Math.floor(ticks / interval);\n        updateSampleAndHold(\"s:\" + cycle);\n        lfoPhase = positiveModulo(ticks, interval) / interval;\n    } else {\n        const supplied = Number(optionalNowMs);\n        const now = Number.isFinite(supplied) ? supplied : Date.now();\n        const frequency = lfoFrequencyHz();\n        if (lfoFreeEpochMs === null) {\n            // Anchor to wall-clock time. A delayed UI poll cannot accumulate\n            // phase error, and the current phase is preserved on mode entry.\n            lfoFreeEpochMs = now - ((lfoPhase / frequency) * 1000);\n        }\n        const totalCycles = Math.max(0, (now - lfoFreeEpochMs) / 1000) * frequency;\n        const cycle = Math.floor(totalCycles);\n        updateSampleAndHold(\"f:\" + cycle);\n        lfoPhase = positiveModulo(totalCycles, 1);\n    }\n    lfoBipolarValue = clamp(waveformValue(lfoPhase), -1, 1);\n    // Presentation-only data for the v2 waveform display. This does not feed\n    // back into MIDI generation or event scheduling.\n    outlet(2, \"lfo_phase\", lfoPhase);\n    outlet(2, \"lfo_value\", lfoEnabled ? lfoBipolarValue : 0);\n}\n\nfunction lfo_timesig(numerator, denominator) {\n    const nextNumerator = Math.round(Number(numerator));\n    const nextDenominator = Math.round(Number(denominator));\n    if (nextNumerator > 0) timeSignatureNumerator = nextNumerator;\n    if (nextDenominator > 0) timeSignatureDenominator = nextDenominator;\n}\n\nfunction rate(value) { rateNormalized = clamp(Number(value), 0, 1); updateRateLabel(); }\nfunction dotted(value) {\n    const nextEnabled = Number(value) >= 0.5;\n    if (nextEnabled === dottedEnabled) {\n        updateRateLabel();\n        return;\n    }\n    const previousTicks = currentRate().ticks;\n    dottedEnabled = nextEnabled;\n    const table = rateTable();\n    const nextIndex = nearestRateIndexForTicks(table, previousTicks);\n    rateNormalized = table.length > 1 ? nextIndex / (table.length - 1) : 0;\n    outlet(2, \"rate_control\", rateNormalized);\n    updateRateLabel();\n}\nfunction feedback(value) { feedbackPercent = clamp(Number(value), 0, 100); }\nfunction feedback_random(value) { feedbackRandomEnabled = Number(value) >= 0.5; }\nfunction feedback_random_amount(value) { feedbackRandomAmountPercent = clamp(Number(value), 0, 100); }\nfunction feedback_wander(value) { feedbackWanderPoints = clamp(Number(value), 0, 50); }\nfunction mix(value) { mixPercent = clamp(Number(value), 0, 100); }\nfunction minimum_gate(value) { minimumGateMilliseconds = clamp(Number(value), 1, 200); }\nfunction velocity_decay(value) { velocityDecayPercent = clamp(Number(value), 0, 100); }\nfunction random_rate(value) { randomRateEnabled = Number(value) >= 0.5; }\nfunction random_amount(value) { randomAmountPercent = clamp(Number(value), 0, 100); }\nfunction random_wander(value) { randomWanderSteps = clamp(Math.round(Number(value)), 0, 6); }\nfunction pitch_mode(value) { pitchModeIndex = clamp(Math.round(Number(value)), 0, 3); }\nfunction pitch(value) { pitchPerRepeat = clamp(Math.round(Number(value)), -24, 24); }\nfunction scale_step(value) { scaleStepPerRepeat = clamp(Math.round(Number(value)), -8, 8); }\nfunction pitch_min(value) { pitchMinNote = clamp(Math.round(Number(value)), 0, 127); updateScaleStatus(); }\nfunction pitch_max(value) { pitchMaxNote = clamp(Math.round(Number(value)), 0, 127); updateScaleStatus(); }\n\nfunction scale_intervals() {\n    const values = Array.prototype.slice.call(arguments);\n    const unique = [];\n    for (const value of values) {\n        const interval = positiveModulo(Math.round(Number(value)), 12);\n        if (Number.isFinite(interval) && unique.indexOf(interval) < 0) unique.push(interval);\n    }\n    unique.sort(function (a, b) { return a - b; });\n    activeScaleIntervals = unique.length > 0 ? unique : CHROMATIC_INTERVALS.slice();\n    updateScaleStatus();\n}\n\nfunction updateScaleStatus() {\n    const prefix = activeScaleIntervals.length === 12 ? \"LIVE: CHROMATIC\" : \"LIVE SCALE: \" + activeScaleIntervals.length + \" NOTES\";\n    outlet(2, \"scale_status\", pitchMinNote > pitchMaxNote ? prefix + \" • RANGE SWAPPED\" : prefix);\n}\n\nfunction lfo_on(value) {\n    lfoEnabled = Number(value) >= 0.5;\n    if (!lfoEnabled) outlet(2, \"lfo_value\", 0);\n}\nfunction lfo_shape(value) {\n    lfoShapeIndex = clamp(Math.round(Number(value)), 0, 5);\n    lfoCycleKey = null;\n    if (lfoShapeIndex === 5) {\n        lfoSampleHoldValue = (nextRandom() * 2) - 1;\n        outlet(2, \"lfo_sample\", lfoSampleHoldValue);\n    }\n}\nfunction lfo_sync(value) {\n    lfoSyncEnabled = Number(value) >= 0.5;\n    lfoFreeEpochMs = null;\n    lfoCycleKey = null;\n    updateLfoRateLabel();\n}\nfunction lfo_rate(value) {\n    lfoRateNormalized = clamp(Number(value), 0, 1);\n    lfoCycleKey = null;\n    lfoFreeEpochMs = null;\n    updateLfoRateLabel();\n}\nfunction lfo_depth(value) { lfoDepthPercent = clamp(Number(value), 0, 100); }\nfunction lfo_destination(value) { lfoDestinationIndex = clamp(Math.round(Number(value)), 0, 4); }\n\nfunction panic() {\n    outlet(1, \"clear\");\n    pendingEvents.clear();\n    heldInputVoices.clear();\n    for (const key of activeOutputNotes.keys()) {\n        const parts = key.split(\":\");\n        outputMidi(0x80 | Number(parts[0]), Number(parts[1]), 0);\n    }\n    activeOutputNotes.clear();\n    for (let channel = 0; channel < 16; channel++) {\n        outputMidi(0xB0 | channel, 120, 0);\n        outputMidi(0xB0 | channel, 123, 0);\n    }\n    runningStatus = 0;\n    midiData = [];\n    systemBytesRemaining = 0;\n    inSysex = false;\n}\n\nfunction loadbang() {\n    updateRateLabel();\n    updateLfoRateLabel();\n    updateScaleStatus();\n    outlet(2, \"lfo_phase\", 0);\n    outlet(2, \"lfo_value\", 0);\n}\n",
            "filename": "robo-midi-delay-v6-core.js",
            "flags": 1,
            "embed": 1,
            "autowatch": 0
          }
        }
      },
      {
        "box": {
          "id": "midiout",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            280,
            240,
            50,
            22
          ],
          "text": "midiout",
          "outlettype": []
        }
      },
      {
        "box": {
          "id": "schedule_route",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 4,
          "patching_rect": [
            110,
            280,
            210,
            22
          ],
          "text": "route schedule schedule_ms clear",
          "outlettype": [
            "",
            "",
            "",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "schedule_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            110,
            315,
            45,
            22
          ],
          "text": "t l l",
          "outlettype": [
            "list",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "ticks_unpack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            185,
            350,
            80,
            22
          ],
          "text": "unpack 0 0",
          "outlettype": [
            "int",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "id_unpack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            95,
            350,
            80,
            22
          ],
          "text": "unpack 0 0",
          "outlettype": [
            "int",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "ticks_message",
          "maxclass": "message",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            190,
            385,
            65,
            22
          ],
          "text": "$1 ticks",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "event_pipe",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            110,
            420,
            50,
            22
          ],
          "text": "pipe 0",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "ms_schedule_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            330,
            315,
            45,
            22
          ],
          "text": "t l l",
          "outlettype": [
            "list",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "ms_delay_unpack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            405,
            350,
            85,
            22
          ],
          "text": "unpack 0. 0",
          "outlettype": [
            "float",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "ms_id_unpack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            315,
            350,
            85,
            22
          ],
          "text": "unpack 0. 0",
          "outlettype": [
            "float",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "ms_event_pipe",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            330,
            420,
            55,
            22
          ],
          "text": "pipe 0.",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "emit_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            110,
            455,
            90,
            22
          ],
          "text": "prepend emit",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "clear_message",
          "maxclass": "message",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            500,
            315,
            40,
            22
          ],
          "text": "clear",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "ui_route",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 8,
          "patching_rect": [
            350,
            240,
            550,
            22
          ],
          "text": "route rate_label rate_control lfo_rate_label lfo_value lfo_phase scale_status lfo_sample",
          "outlettype": [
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
          "id": "rate_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            350,
            275,
            80,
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
          "id": "rate_control_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            440,
            275,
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
          "id": "lfo_rate_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            540,
            275,
            80,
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
          "id": "lfo_value_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            630,
            275,
            80,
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
          "id": "scale_status_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            720,
            275,
            80,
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
          "id": "rate_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            515,
            90,
            22
          ],
          "text": "prepend rate",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "dotted_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            115,
            515,
            100,
            22
          ],
          "text": "prepend dotted",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "feedback_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            220,
            515,
            110,
            22
          ],
          "text": "prepend feedback",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "feedback_random_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            220,
            480,
            175,
            22
          ],
          "text": "prepend feedback_random",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "feedback_random_amount_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            400,
            480,
            220,
            22
          ],
          "text": "prepend feedback_random_amount",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "feedback_wander_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            625,
            480,
            175,
            22
          ],
          "text": "prepend feedback_wander",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "mix_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            335,
            515,
            85,
            22
          ],
          "text": "prepend mix",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "random_rate_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            425,
            515,
            135,
            22
          ],
          "text": "prepend random_rate",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "random_amount_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            565,
            515,
            150,
            22
          ],
          "text": "prepend random_amount",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "random_wander_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            720,
            515,
            150,
            22
          ],
          "text": "prepend random_wander",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "pitch_mode_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            550,
            130,
            22
          ],
          "text": "prepend pitch_mode",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "pitch_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            155,
            550,
            90,
            22
          ],
          "text": "prepend pitch",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_step_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            250,
            550,
            130,
            22
          ],
          "text": "prepend scale_step",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "pitch_min_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            385,
            550,
            120,
            22
          ],
          "text": "prepend pitch_min",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "pitch_max_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            510,
            550,
            125,
            22
          ],
          "text": "prepend pitch_max",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_on_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            640,
            550,
            105,
            22
          ],
          "text": "prepend lfo_on",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_shape_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            750,
            550,
            125,
            22
          ],
          "text": "prepend lfo_shape",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_sync_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            880,
            550,
            120,
            22
          ],
          "text": "prepend lfo_sync",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_rate_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            585,
            120,
            22
          ],
          "text": "prepend lfo_rate",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_depth_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            145,
            585,
            125,
            22
          ],
          "text": "prepend lfo_depth",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_destination_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            275,
            585,
            165,
            22
          ],
          "text": "prepend lfo_destination",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "minimum_gate_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            720,
            585,
            155,
            22
          ],
          "text": "prepend minimum_gate",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "velocity_decay_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            880,
            585,
            165,
            22
          ],
          "text": "prepend velocity_decay",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "panic_message",
          "maxclass": "message",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            445,
            585,
            50,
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
          "id": "thisdevice",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            500,
            585,
            95,
            22
          ],
          "text": "live.thisdevice",
          "outlettype": [
            "bang",
            "int",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "disabled_select",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            600,
            585,
            45,
            22
          ],
          "text": "sel 0",
          "outlettype": [
            "bang",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "freebang",
          "maxclass": "newobj",
          "numinlets": 0,
          "numoutlets": 1,
          "patching_rect": [
            650,
            585,
            65,
            22
          ],
          "text": "freebang",
          "outlettype": [
            "bang"
          ]
        }
      },
      {
        "box": {
          "id": "lfo_load",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            630,
            75,
            22
          ],
          "text": "loadmess 1",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "lfo_metro",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            100,
            630,
            75,
            22
          ],
          "text": "qmetro 33",
          "outlettype": [
            "bang"
          ]
        }
      },
      {
        "box": {
          "id": "live_transport",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 9,
          "patching_rect": [
            180,
            630,
            65,
            22
          ],
          "text": "transport",
          "outlettype": [
            "int",
            "int",
            "int",
            "int",
            "float",
            "list",
            "int",
            "float",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "lfo_tick_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            250,
            630,
            120,
            22
          ],
          "text": "prepend lfo_tick",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_timesig_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            375,
            630,
            140,
            22
          ],
          "text": "prepend lfo_timesig",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_path_load",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            675,
            145,
            22
          ],
          "text": "loadmess path live_set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_path",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            170,
            675,
            70,
            22
          ],
          "text": "live.path",
          "outlettype": [
            "",
            "",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_path_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            245,
            675,
            45,
            22
          ],
          "text": "t b l",
          "outlettype": [
            "bang",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "scale_property",
          "maxclass": "message",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            295,
            675,
            145,
            22
          ],
          "text": "property scale_intervals",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_observer",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 2,
          "patching_rect": [
            445,
            675,
            90,
            22
          ],
          "text": "live.observer",
          "outlettype": [
            "",
            ""
          ],
          "saved_object_attributes": {
            "_persistence": 1
          }
        }
      },
      {
        "box": {
          "id": "scale_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            540,
            675,
            155,
            22
          ],
          "text": "prepend scale_intervals",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "timing_note",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            20,
            720,
            1050,
            50
          ],
          "text": "Repeat positions remain in Live-synchronised [pipe] ticks (480 PPQ). A separate millisecond [pipe] applies only the final Minimum Gate extension to generated note-offs. The LFO never reschedules pending notes. Scale intervals come from live_set scale_intervals.",
          "linecount": 2,
          "fontsize": 10
        }
      },
      {
        "box": {
          "id": "header_panel_v2",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            0,
            1170,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            1170,
            28
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.064,
            0.079,
            0.089,
            1
          ],
          "border": 0,
          "rounded": 9,
          "varname": "v6_header_panel_v2"
        }
      },
      {
        "box": {
          "id": "header_rule_v2",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            27,
            1170,
            1
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            27,
            1170,
            1
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.31,
            0.83,
            0.77,
            1
          ],
          "border": 0,
          "rounded": 9,
          "varname": "v6_header_rule_v2"
        }
      },
      {
        "box": {
          "id": "main_panel_v2",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            8,
            34,
            282,
            128
          ],
          "presentation": 1,
          "presentation_rect": [
            8,
            34,
            282,
            128
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.078,
            0.096,
            0.108,
            1
          ],
          "border": 0,
          "rounded": 9,
          "varname": "v6_main_panel_v2"
        }
      },
      {
        "box": {
          "id": "random_panel_v2",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            298,
            34,
            200,
            128
          ],
          "presentation": 1,
          "presentation_rect": [
            298,
            34,
            200,
            128
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.092,
            0.091,
            0.102,
            1
          ],
          "border": 0,
          "rounded": 9,
          "varname": "v6_random_panel_v2"
        }
      },
      {
        "box": {
          "id": "pitch_panel_v2",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            506,
            34,
            305,
            128
          ],
          "presentation": 1,
          "presentation_rect": [
            506,
            34,
            305,
            128
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.071,
            0.098,
            0.105,
            1
          ],
          "border": 0,
          "rounded": 9,
          "varname": "v6_pitch_panel_v2"
        }
      },
      {
        "box": {
          "id": "lfo_panel_v2",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            819,
            34,
            343,
            128
          ],
          "presentation": 1,
          "presentation_rect": [
            819,
            34,
            343,
            128
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.067,
            0.088,
            0.101,
            1
          ],
          "border": 0,
          "rounded": 9,
          "varname": "v6_lfo_panel_v2"
        }
      },
      {
        "box": {
          "id": "divider_main_random_v6",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            294,
            42,
            1,
            112
          ],
          "presentation": 1,
          "presentation_rect": [
            294,
            42,
            1,
            112
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.19,
            0.26,
            0.28,
            1
          ],
          "border": 0,
          "rounded": 0,
          "varname": "v6_divider_main_random_v6"
        }
      },
      {
        "box": {
          "id": "divider_random_pitch_v6",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            502,
            42,
            1,
            112
          ],
          "presentation": 1,
          "presentation_rect": [
            502,
            42,
            1,
            112
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.19,
            0.26,
            0.28,
            1
          ],
          "border": 0,
          "rounded": 0,
          "varname": "v6_divider_random_pitch_v6"
        }
      },
      {
        "box": {
          "id": "divider_pitch_lfo_v6",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            815,
            42,
            1,
            112
          ],
          "presentation": 1,
          "presentation_rect": [
            815,
            42,
            1,
            112
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.19,
            0.26,
            0.28,
            1
          ],
          "border": 0,
          "rounded": 0,
          "varname": "v6_divider_pitch_lfo_v6"
        }
      },
      {
        "box": {
          "id": "scope_hint_v2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            829,
            151,
            180,
            10
          ],
          "presentation": 1,
          "presentation_rect": [
            829,
            151,
            180,
            10
          ],
          "text": "BIPOLAR  ·  PHASE  ·  DEPTH",
          "fontsize": 8,
          "textjustification": 1,
          "textcolor": [
            0.54,
            0.61,
            0.64,
            1
          ],
          "varname": "v6_scope_hint_v2"
        }
      },
      {
        "box": {
          "id": "lfo_scope_v2",
          "maxclass": "jsui",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            900,
            300,
            336,
            87
          ],
          "presentation": 1,
          "presentation_rect": [
            829,
            91,
            180,
            58
          ],
          "filename": "robo-midi-delay-v6-lfo-ui.js",
          "border": 0,
          "ignoreclick": 1,
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "theme_toggle",
          "maxclass": "live.text",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            1043,
            4,
            109,
            23
          ],
          "presentation": 1,
          "presentation_rect": [
            1043,
            4,
            109,
            20
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "Theme",
          "mode": 1,
          "text": "THEME: DARK",
          "texton": "THEME: WHITE",
          "rounded": 6,
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Theme",
              "parameter_shortname": "Theme",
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
              "parameter_mappable": 0,
              "parameter_order": 19,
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
          "id": "theme_controller_v6",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            900,
            440,
            200,
            22
          ],
          "text": "js robo-midi-delay-v6-theme.js",
          "outlettype": [],
          "saved_object_attributes": {
            "filename": "robo-midi-delay-v6-theme.js",
            "parameter_enable": 0
          }
        }
      },
      {
        "box": {
          "id": "theme_prepend_v6",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            1110,
            440,
            105,
            22
          ],
          "text": "prepend theme",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_value_visual_v2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            900,
            410,
            95,
            22
          ],
          "text": "prepend value",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_phase_visual_v2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            1000,
            410,
            95,
            22
          ],
          "text": "prepend phase",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_shape_visual_v2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            1100,
            410,
            95,
            22
          ],
          "text": "prepend shape",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_depth_visual_v2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            1200,
            410,
            95,
            22
          ],
          "text": "prepend depth",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_active_visual_v2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            1300,
            410,
            95,
            22
          ],
          "text": "prepend active",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "lfo_sample_visual_v6",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            1400,
            410,
            105,
            22
          ],
          "text": "prepend sample",
          "outlettype": [
            ""
          ]
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "midiin",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            0
          ],
          "destination": [
            "midiout",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            1
          ],
          "destination": [
            "schedule_route",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            2
          ],
          "destination": [
            "ui_route",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_route",
            0
          ],
          "destination": [
            "schedule_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_trigger",
            1
          ],
          "destination": [
            "ticks_unpack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ticks_unpack",
            0
          ],
          "destination": [
            "ticks_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ticks_message",
            0
          ],
          "destination": [
            "event_pipe",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_trigger",
            0
          ],
          "destination": [
            "id_unpack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "id_unpack",
            1
          ],
          "destination": [
            "event_pipe",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "event_pipe",
            0
          ],
          "destination": [
            "emit_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "emit_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_route",
            1
          ],
          "destination": [
            "ms_schedule_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ms_schedule_trigger",
            1
          ],
          "destination": [
            "ms_delay_unpack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ms_delay_unpack",
            0
          ],
          "destination": [
            "ms_event_pipe",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ms_schedule_trigger",
            0
          ],
          "destination": [
            "ms_id_unpack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ms_id_unpack",
            1
          ],
          "destination": [
            "ms_event_pipe",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ms_event_pipe",
            0
          ],
          "destination": [
            "emit_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_route",
            2
          ],
          "destination": [
            "clear_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "clear_message",
            0
          ],
          "destination": [
            "event_pipe",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "clear_message",
            0
          ],
          "destination": [
            "ms_event_pipe",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            0
          ],
          "destination": [
            "rate_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rate_set",
            0
          ],
          "destination": [
            "rate_value",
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
            "rate_control_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rate_control_set",
            0
          ],
          "destination": [
            "rate_dial",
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
            "lfo_rate_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_rate_set",
            0
          ],
          "destination": [
            "lfo_rate_value",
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
            "lfo_value_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_value_set",
            0
          ],
          "destination": [
            "lfo_indicator",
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
            "scale_status_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_status_set",
            0
          ],
          "destination": [
            "scale_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rate_dial",
            0
          ],
          "destination": [
            "rate_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rate_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dotted",
            0
          ],
          "destination": [
            "dotted_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dotted_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_dial",
            0
          ],
          "destination": [
            "feedback_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_random",
            0
          ],
          "destination": [
            "feedback_random_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_random_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_random_amount",
            0
          ],
          "destination": [
            "feedback_random_amount_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_random_amount_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_wander",
            0
          ],
          "destination": [
            "feedback_wander_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "feedback_wander_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mix_dial",
            0
          ],
          "destination": [
            "mix_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mix_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "minimum_gate",
            0
          ],
          "destination": [
            "minimum_gate_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "minimum_gate_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "velocity_decay",
            0
          ],
          "destination": [
            "velocity_decay_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "velocity_decay_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "random_rate",
            0
          ],
          "destination": [
            "random_rate_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "random_rate_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "random_amount",
            0
          ],
          "destination": [
            "random_amount_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "random_amount_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "random_wander",
            0
          ],
          "destination": [
            "random_wander_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "random_wander_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_mode",
            0
          ],
          "destination": [
            "pitch_mode_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_mode_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_dial",
            0
          ],
          "destination": [
            "pitch_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_step",
            0
          ],
          "destination": [
            "scale_step_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_step_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_min",
            0
          ],
          "destination": [
            "pitch_min_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_min_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_max",
            0
          ],
          "destination": [
            "pitch_max_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pitch_max_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_on",
            0
          ],
          "destination": [
            "lfo_on_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_on_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_shape",
            0
          ],
          "destination": [
            "lfo_shape_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_shape_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_sync",
            0
          ],
          "destination": [
            "lfo_sync_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_sync_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_rate",
            0
          ],
          "destination": [
            "lfo_rate_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_rate_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_depth",
            0
          ],
          "destination": [
            "lfo_depth_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_depth_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_destination",
            0
          ],
          "destination": [
            "lfo_destination_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_destination_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "panic",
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
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "thisdevice",
            1
          ],
          "destination": [
            "disabled_select",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "disabled_select",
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
            "freebang",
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
            "lfo_load",
            0
          ],
          "destination": [
            "lfo_metro",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_metro",
            0
          ],
          "destination": [
            "live_transport",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "live_transport",
            7
          ],
          "destination": [
            "lfo_tick_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_tick_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "live_transport",
            5
          ],
          "destination": [
            "lfo_timesig_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_timesig_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path_load",
            0
          ],
          "destination": [
            "scale_path",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path",
            0
          ],
          "destination": [
            "scale_path_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path_trigger",
            1
          ],
          "destination": [
            "scale_observer",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path_trigger",
            0
          ],
          "destination": [
            "scale_property",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_property",
            0
          ],
          "destination": [
            "scale_observer",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_observer",
            0
          ],
          "destination": [
            "scale_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_prepend",
            0
          ],
          "destination": [
            "core",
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
            "lfo_value_visual_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_value_visual_v2",
            0
          ],
          "destination": [
            "lfo_scope_v2",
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
            "lfo_phase_visual_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_phase_visual_v2",
            0
          ],
          "destination": [
            "lfo_scope_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_shape",
            0
          ],
          "destination": [
            "lfo_shape_visual_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_shape_visual_v2",
            0
          ],
          "destination": [
            "lfo_scope_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_depth",
            0
          ],
          "destination": [
            "lfo_depth_visual_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_depth_visual_v2",
            0
          ],
          "destination": [
            "lfo_scope_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_on",
            0
          ],
          "destination": [
            "lfo_active_visual_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_active_visual_v2",
            0
          ],
          "destination": [
            "lfo_scope_v2",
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
            "lfo_sample_visual_v6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfo_sample_visual_v6",
            0
          ],
          "destination": [
            "lfo_scope_v2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "theme_toggle",
            0
          ],
          "destination": [
            "theme_controller_v6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "theme_toggle",
            0
          ],
          "destination": [
            "theme_prepend_v6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "theme_prepend_v6",
            0
          ],
          "destination": [
            "lfo_scope_v2",
            0
          ]
        }
      }
    ],
    "parameters": {
      "parameterbanks": {},
      "inherited_shortname": 1,
      "rate_dial": [
        "Rate",
        "Rate",
        0
      ],
      "dotted": [
        "Dotted",
        "Dotted",
        0
      ],
      "feedback_dial": [
        "Feedback",
        "Feedback",
        0
      ],
      "mix_dial": [
        "Mix",
        "Mix",
        0
      ],
      "feedback_random": [
        "Feedback Random",
        "Feedback Random",
        0
      ],
      "feedback_random_amount": [
        "Feedback Random Amount",
        "Feedback Random Amount",
        0
      ],
      "feedback_wander": [
        "Feedback Wander",
        "Feedback Wander",
        0
      ],
      "random_rate": [
        "Random Rate",
        "Random Rate",
        0
      ],
      "random_amount": [
        "Random Amount",
        "Random Amount",
        0
      ],
      "random_wander": [
        "Rate Wander",
        "Rate Wander",
        0
      ],
      "pitch_mode": [
        "Pitch Mode",
        "Pitch Mode",
        0
      ],
      "pitch_dial": [
        "Pitch",
        "Pitch",
        0
      ],
      "scale_step": [
        "Scale Step",
        "Scale Step",
        0
      ],
      "pitch_min": [
        "Pitch Min",
        "Pitch Min",
        0
      ],
      "pitch_max": [
        "Pitch Max",
        "Pitch Max",
        0
      ],
      "lfo_on": [
        "LFO On",
        "LFO On",
        0
      ],
      "lfo_shape": [
        "LFO Shape",
        "LFO Shape",
        0
      ],
      "lfo_rate": [
        "LFO Rate",
        "LFO Rate",
        0
      ],
      "lfo_sync": [
        "LFO Sync",
        "LFO Sync",
        0
      ],
      "lfo_depth": [
        "LFO Depth",
        "LFO Depth",
        0
      ],
      "lfo_destination": [
        "LFO Destination",
        "LFO Destination",
        0
      ],
      "theme_toggle": [
        "Theme",
        "Theme",
        0
      ],
      "minimum_gate": [
        "Minimum Gate",
        "Minimum Gate",
        0
      ],
      "velocity_decay": [
        "Velocity Decay",
        "Velocity Decay",
        0
      ]
    },
    "dependency_cache": [
      {
        "name": "robo-midi-delay-v6-lfo-ui.js",
        "bootpath": ".",
        "patcherrelativepath": ".",
        "type": "TEXT",
        "implicit": 1
      },
      {
        "name": "robo-midi-delay-v6-theme.js",
        "bootpath": ".",
        "patcherrelativepath": ".",
        "type": "TEXT",
        "implicit": 1
      }
    ],
    "autosave": 0,
    "project": {
      "version": 1,
      "creationdate": 1789974493,
      "modificationdate": 1789974493,
      "viewrect": [
        0,
        0,
        300,
        500
      ],
      "autoorganize": 1,
      "hideprojectwindow": 1,
      "showdependencies": 1,
      "autolocalize": 0,
      "contents": {
        "patchers": {}
      },
      "layout": {},
      "searchpath": {},
      "detailsvisible": 0,
      "amxdtype": 1835887981,
      "readonly": 0,
      "devpathtype": 0,
      "devpath": ".",
      "sortmode": 0,
      "viewmode": 0
    }
  }
}
