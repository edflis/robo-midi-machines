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
      60,
      1600,
      670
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
    "description": "Robo Cello Generator v4 floating editor with finite Generate Ahead and true bounded Continuous generation.",
    "digest": "Transport-driven rolling generation with committed movement protection and performer-facing labels.",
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
            1600,
            670
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            1600,
            670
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
            1600,
            46
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            1600,
            46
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
            45,
            1600,
            1
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            45,
            1600,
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
            11,
            194,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            12,
            11,
            194,
            24
          ],
          "text": "ROBO CELLO GENERATOR  /  v4",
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
            1320,
            15,
            265,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            1320,
            15,
            265,
            18
          ],
          "text": "Eight Mechanical Cello Voices",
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
            214,
            15,
            72,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            214,
            15,
            72,
            24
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
            412,
            19,
            76,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            412,
            19,
            76,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Generate Length",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Generate Length",
              "parameter_shortname": "Generate Length",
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
              "parameter_order": 1,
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
            496,
            19,
            100,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            496,
            19,
            100,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "State Order",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "State Order",
              "parameter_shortname": "State Order",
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
              "parameter_order": 2,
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
            604,
            19,
            92,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            604,
            19,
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
              "parameter_mmax": 4,
              "parameter_initial": [
                3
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
                "1 bar",
                "2 bars",
                "4 bars",
                "8 bars",
                "16 bars"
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
            704,
            15,
            56,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            704,
            15,
            56,
            24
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
            770,
            7,
            220,
            32
          ],
          "presentation": 1,
          "presentation_rect": [
            770,
            7,
            220,
            32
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
          "id": "state_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            500,
            54,
            264,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            500,
            54,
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
            508,
            59,
            100,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            59,
            100,
            14
          ],
          "text": "State Controls",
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
            613,
            59,
            143,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            613,
            59,
            143,
            14
          ],
          "text": "Editing State 1",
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
            508,
            81,
            78,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            81,
            78,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Length",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Length",
              "parameter_shortname": "Length",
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
            508,
            103,
            78,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            103,
            78,
            13
          ],
          "text": "Length",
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
            593,
            81,
            50,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            593,
            81,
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
            589,
            103,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            589,
            103,
            58,
            13
          ],
          "text": "Activity",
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
            650,
            81,
            50,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            650,
            81,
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
            646,
            103,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            646,
            103,
            58,
            13
          ],
          "text": "Pitch Wander",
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
            707,
            81,
            49,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            707,
            81,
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
            703,
            103,
            57,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            703,
            103,
            57,
            13
          ],
          "text": "Spread",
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
            508,
            129,
            50,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            129,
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
            504,
            151,
            58,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            504,
            151,
            58,
            13
          ],
          "text": "Chaos",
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
            565,
            129,
            61,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            565,
            129,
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
            562,
            151,
            67,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            562,
            151,
            67,
            13
          ],
          "text": "Harmony Bias",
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
            633,
            128,
            55,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            633,
            128,
            55,
            22
          ],
          "outlettype": [
            "",
            ""
          ],
          "parameter_enable": 1,
          "varname": "State Lock",
          "mode": 1,
          "text": "LOCK",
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
            694,
            128,
            62,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            694,
            128,
            62,
            22
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "NEW VOICING",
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
            509,
            173,
            245,
            60
          ],
          "presentation": 1,
          "presentation_rect": [
            509,
            173,
            245,
            60
          ],
          "text": "Activity sets how often each cello moves. Pitch Wander controls movement distance.\nSpread separates voices. Lock preserves the displayed eight-note voicing.",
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
            772,
            54,
            238,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            772,
            54,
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
            780,
            59,
            222,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            59,
            222,
            14
          ],
          "text": "Harmony and Pitch Range",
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
            780,
            81,
            110,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            81,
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
            897,
            81,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            897,
            81,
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
            951,
            81,
            51,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            951,
            81,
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
            780,
            103,
            110,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            103,
            110,
            13
          ],
          "text": "Harmony Source",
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
            897,
            103,
            48,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            897,
            103,
            48,
            13
          ],
          "text": "Root",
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
            951,
            103,
            51,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            951,
            103,
            51,
            13
          ],
          "text": "Scale",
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
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            780,
            129,
            52,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            129,
            52,
            20
          ],
          "outlettype": [
            "",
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
              "parameter_type": 2,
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
              "parameter_speedlim": 0,
              "parameter_enum": [
                "C-2",
                "C#-2",
                "D-2",
                "D#-2",
                "E-2",
                "F-2",
                "F#-2",
                "G-2",
                "G#-2",
                "A-2",
                "A#-2",
                "B-2",
                "C-1",
                "C#-1",
                "D-1",
                "D#-1",
                "E-1",
                "F-1",
                "F#-1",
                "G-1",
                "G#-1",
                "A-1",
                "A#-1",
                "B-1",
                "C0",
                "C#0",
                "D0",
                "D#0",
                "E0",
                "F0",
                "F#0",
                "G0",
                "G#0",
                "A0",
                "A#0",
                "B0",
                "C1",
                "C#1",
                "D1",
                "D#1",
                "E1",
                "F1",
                "F#1",
                "G1",
                "G#1",
                "A1",
                "A#1",
                "B1",
                "C2",
                "C#2",
                "D2",
                "D#2",
                "E2",
                "F2",
                "F#2",
                "G2",
                "G#2",
                "A2",
                "A#2",
                "B2",
                "C3",
                "C#3",
                "D3",
                "D#3",
                "E3",
                "F3",
                "F#3",
                "G3",
                "G#3",
                "A3",
                "A#3",
                "B3",
                "C4",
                "C#4",
                "D4",
                "D#4",
                "E4",
                "F4",
                "F#4",
                "G4",
                "G#4",
                "A4",
                "A#4",
                "B4",
                "C5",
                "C#5",
                "D5",
                "D#5",
                "E5",
                "F5",
                "F#5",
                "G5",
                "G#5",
                "A5",
                "A#5",
                "B5",
                "C6",
                "C#6",
                "D6",
                "D#6",
                "E6",
                "F6",
                "F#6",
                "G6",
                "G#6",
                "A6",
                "A#6",
                "B6",
                "C7",
                "C#7",
                "D7",
                "D#7",
                "E7",
                "F7",
                "F#7",
                "G7",
                "G#7",
                "A7",
                "A#7",
                "B7",
                "C8",
                "C#8",
                "D8",
                "D#8",
                "E8",
                "F8",
                "F#8",
                "G8"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "high_note",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            839,
            129,
            52,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            839,
            129,
            52,
            20
          ],
          "outlettype": [
            "",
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
              "parameter_type": 2,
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
              "parameter_speedlim": 0,
              "parameter_enum": [
                "C-2",
                "C#-2",
                "D-2",
                "D#-2",
                "E-2",
                "F-2",
                "F#-2",
                "G-2",
                "G#-2",
                "A-2",
                "A#-2",
                "B-2",
                "C-1",
                "C#-1",
                "D-1",
                "D#-1",
                "E-1",
                "F-1",
                "F#-1",
                "G-1",
                "G#-1",
                "A-1",
                "A#-1",
                "B-1",
                "C0",
                "C#0",
                "D0",
                "D#0",
                "E0",
                "F0",
                "F#0",
                "G0",
                "G#0",
                "A0",
                "A#0",
                "B0",
                "C1",
                "C#1",
                "D1",
                "D#1",
                "E1",
                "F1",
                "F#1",
                "G1",
                "G#1",
                "A1",
                "A#1",
                "B1",
                "C2",
                "C#2",
                "D2",
                "D#2",
                "E2",
                "F2",
                "F#2",
                "G2",
                "G#2",
                "A2",
                "A#2",
                "B2",
                "C3",
                "C#3",
                "D3",
                "D#3",
                "E3",
                "F3",
                "F#3",
                "G3",
                "G#3",
                "A3",
                "A#3",
                "B3",
                "C4",
                "C#4",
                "D4",
                "D#4",
                "E4",
                "F4",
                "F#4",
                "G4",
                "G#4",
                "A4",
                "A#4",
                "B4",
                "C5",
                "C#5",
                "D5",
                "D#5",
                "E5",
                "F5",
                "F#5",
                "G5",
                "G#5",
                "A5",
                "A#5",
                "B5",
                "C6",
                "C#6",
                "D6",
                "D#6",
                "E6",
                "F6",
                "F#6",
                "G6",
                "G#6",
                "A6",
                "A#6",
                "B6",
                "C7",
                "C#7",
                "D7",
                "D#7",
                "E7",
                "F7",
                "F#7",
                "G7",
                "G#7",
                "A7",
                "A#7",
                "B7",
                "C8",
                "C#8",
                "D8",
                "D#8",
                "E8",
                "F8",
                "F#8",
                "G8"
              ]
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
            898,
            129,
            67,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            898,
            129,
            67,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Full Travel Time",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Full Travel Time",
              "parameter_shortname": "Full Travel Time",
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
            776,
            151,
            60,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            776,
            151,
            60,
            13
          ],
          "text": "Low Note",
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
            835,
            151,
            60,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            835,
            151,
            60,
            13
          ],
          "text": "High Note",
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
            894,
            151,
            108,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            894,
            151,
            108,
            13
          ],
          "text": "Full Travel Time",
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
            780,
            175,
            222,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            175,
            222,
            16
          ],
          "text": "Scale Source: Local fallback",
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
            780,
            196,
            222,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            196,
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
            780,
            215,
            222,
            28
          ],
          "presentation": 1,
          "presentation_rect": [
            780,
            215,
            222,
            28
          ],
          "text": "Travel time follows Full Travel Time and the direction factors.",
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
            1018,
            54,
            244,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            1018,
            54,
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
            1026,
            59,
            228,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            1026,
            59,
            228,
            14
          ],
          "text": "Dynamics",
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
            1026,
            81,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1026,
            81,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure",
              "parameter_shortname": "Pressure",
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
            1081,
            81,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1081,
            81,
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
            1136,
            81,
            52,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1136,
            81,
            52,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Attack",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Attack",
              "parameter_shortname": "Attack",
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
            1195,
            81,
            59,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1195,
            81,
            59,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Release",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Release",
              "parameter_shortname": "Release",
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
            1022,
            103,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1022,
            103,
            56,
            13
          ],
          "text": "Pressure",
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
            1077,
            103,
            56,
            25
          ],
          "presentation": 1,
          "presentation_rect": [
            1077,
            103,
            56,
            25
          ],
          "text": "Pressure\nWander",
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
            1132,
            103,
            60,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1132,
            103,
            60,
            13
          ],
          "text": "Attack",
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
            1191,
            103,
            67,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1191,
            103,
            67,
            13
          ],
          "text": "Release",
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
            1026,
            129,
            62,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1026,
            129,
            62,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure Detail",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure Detail",
              "parameter_shortname": "Pressure Detail",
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
                "Low",
                "Medium",
                "High"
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
            1095,
            129,
            70,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1095,
            129,
            70,
            20
          ],
          "outlettype": [
            "",
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Pressure While Moving",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Pressure While Moving",
              "parameter_shortname": "Pressure While Moving",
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
                "Off"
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
            1172,
            129,
            38,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1172,
            129,
            38,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Minimum Pressure",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Minimum Pressure",
              "parameter_shortname": "Minimum Pressure",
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
            1216,
            129,
            38,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1216,
            129,
            38,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Maximum Pressure",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Maximum Pressure",
              "parameter_shortname": "Maximum Pressure",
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
            1022,
            151,
            70,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1022,
            151,
            70,
            13
          ],
          "text": "Pressure Detail",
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
            1091,
            151,
            78,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1091,
            151,
            78,
            13
          ],
          "text": "While Moving",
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
            1168,
            151,
            46,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1168,
            151,
            46,
            13
          ],
          "text": "Minimum",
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
            1212,
            151,
            46,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1212,
            151,
            46,
            13
          ],
          "text": "Maximum",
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
            1026,
            178,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1026,
            178,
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
            1081,
            178,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1081,
            178,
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
            1136,
            178,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1136,
            178,
            48,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Bow Speed",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Bow Speed",
              "parameter_shortname": "Bow Speed",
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
            1191,
            178,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1191,
            178,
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
            1022,
            200,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1022,
            200,
            56,
            13
          ],
          "text": "Curve",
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
            1077,
            200,
            56,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            1077,
            200,
            56,
            22
          ],
          "text": "Bow Speed\nCC",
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
            1132,
            200,
            56,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1132,
            200,
            56,
            13
          ],
          "text": "Bow Speed",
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
            1187,
            200,
            56,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            1187,
            200,
            56,
            22
          ],
          "text": "Bow Speed\nWander",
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
            1026,
            223,
            228,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            1026,
            223,
            228,
            14
          ],
          "text": "Bow Speed: Off",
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
            1270,
            54,
            262,
            196
          ],
          "presentation": 1,
          "presentation_rect": [
            1270,
            54,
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
            1278,
            59,
            244,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            1278,
            59,
            244,
            14
          ],
          "text": "Advanced and Safety",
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
            1278,
            81,
            112,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1278,
            81,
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
                "Note Movement",
                "Controller Trigger (Unavailable)"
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
            1397,
            81,
            54,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1397,
            81,
            54,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Up Travel Factor",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Up Travel Factor",
              "parameter_shortname": "Up Travel Factor",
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
            1458,
            81,
            54,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1458,
            81,
            54,
            20
          ],
          "outlettype": [
            "",
            "float"
          ],
          "parameter_enable": 1,
          "varname": "Down Travel Factor",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Down Travel Factor",
              "parameter_shortname": "Down Travel Factor",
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
            1278,
            103,
            112,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1278,
            103,
            112,
            13
          ],
          "text": "Position Mode",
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
            1390,
            103,
            68,
            25
          ],
          "presentation": 1,
          "presentation_rect": [
            1390,
            103,
            68,
            25
          ],
          "text": "Up Travel\nFactor",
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
            1452,
            103,
            68,
            25
          ],
          "presentation": 1,
          "presentation_rect": [
            1452,
            103,
            68,
            25
          ],
          "text": "Down Travel\nFactor",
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
          "id": "warnings",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1278,
            183,
            108,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            1278,
            183,
            108,
            18
          ],
          "text": "Warnings: 0",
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
            1278,
            206,
            246,
            30
          ],
          "presentation": 1,
          "presentation_rect": [
            1278,
            206,
            246,
            30
          ],
          "text": "Mode: Generate Ahead • Lookahead disabled",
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
            500,
            258,
            346,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            500,
            258,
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
            508,
            263,
            160,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            263,
            160,
            14
          ],
          "text": "Pressure Envelope",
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
            508,
            284,
            330,
            103
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            284,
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
            508,
            394,
            100,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            394,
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
            614,
            395,
            224,
            21
          ],
          "presentation": 1,
          "presentation_rect": [
            614,
            395,
            224,
            21
          ],
          "text": "Draw the pressure shape, then choose Apply Envelope.",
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
            854,
            258,
            264,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            854,
            258,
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
            862,
            263,
            160,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            862,
            263,
            160,
            14
          ],
          "text": "Weighted Transitions • States 1–8",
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
            862,
            285,
            248,
            78
          ],
          "presentation": 1,
          "presentation_rect": [
            862,
            285,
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
            862,
            370,
            248,
            42
          ],
          "presentation": 1,
          "presentation_rect": [
            862,
            370,
            248,
            42
          ],
          "text": "Used only with Weighted state order. Each value sets the selected state's preference for the corresponding next state.",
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
            1126,
            258,
            264,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            1126,
            258,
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
            1134,
            263,
            160,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            1134,
            263,
            160,
            14
          ],
          "text": "Cello MIDI Channels",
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
            1134,
            285,
            248,
            78
          ],
          "presentation": 1,
          "presentation_rect": [
            1134,
            285,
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
            1134,
            370,
            248,
            42
          ],
          "presentation": 1,
          "presentation_rect": [
            1134,
            370,
            248,
            42
          ],
          "text": "Each cello sends notes, pressure, bow speed, and vibrato on its assigned MIDI channel.",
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
            500,
            432,
            366,
            166
          ],
          "presentation": 1,
          "presentation_rect": [
            500,
            432,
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
            508,
            437,
            170,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            437,
            170,
            14
          ],
          "text": "Voice Debug • Current → Destination",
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
            508,
            457,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            457,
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
            508,
            473,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            473,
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
            508,
            489,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            489,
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
            508,
            505,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            505,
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
            508,
            521,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            521,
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
            508,
            537,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            537,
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
            508,
            553,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            553,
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
            508,
            569,
            350,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            508,
            569,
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
          "text": "presentation 1, window size 60 60 1660 730, window flags float, window flags grow, window flags zoom, window flags close, window exec, front, topmost 1, clean",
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
      },
      {
        "box": {
          "id": "ring_panel_v3",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            8,
            54,
            484,
            430
          ],
          "presentation": 1,
          "presentation_rect": [
            8,
            54,
            484,
            430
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
          "id": "ring_group_v3",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            59,
            210,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            59,
            210,
            14
          ],
          "text": "State Ring • Select a State",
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
          "id": "state_ring_v3",
          "maxclass": "v8ui",
          "filename": "robo_cello_state_ring_v3.js",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "parameter_enable": 0,
          "patching_rect": [
            16,
            76,
            468,
            400
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            76,
            468,
            400
          ],
          "textfile": {
            "text": "/* Robo Cello Generator v3 — dynamic 2–16 state ring (embedded v8ui). */\n\nautowatch = 0;\ninlets = 1;\noutlets = 1;\n\nmgraphics.init();\nmgraphics.relative_coords = 0;\nmgraphics.autofill = 0;\n\nvar stateCount = 8;\nvar activeState = -1;\nvar selectedState = 0;\nvar displayMode = 1; // 0 number, 1 voicing, 2 root/harmony\nvar states = [];\nvar nodeCenters = [];\nvar NOTE_NAMES = [\"C\", \"C#\", \"D\", \"D#\", \"E\", \"F\", \"F#\", \"G\", \"G#\", \"A\", \"A#\", \"B\"];\n\nvar palette = {\n    background: [0.035, 0.043, 0.052, 1],\n    ring: [0.21, 0.82, 0.78, 0.20],\n    node: [0.09, 0.105, 0.125, 1],\n    selected: [0.18, 0.29, 0.34, 1],\n    active: [0.21, 0.82, 0.78, 1],\n    activeText: [0.025, 0.045, 0.05, 1],\n    text: [0.92, 0.94, 0.96, 1],\n    muted: [0.57, 0.63, 0.68, 1],\n    amber: [0.98, 0.66, 0.24, 1],\n    lock: [0.96, 0.38, 0.34, 1]\n};\n\nfunction clamp(value, low, high) {\n    return Math.min(high, Math.max(low, Number(value) || 0));\n}\n\nfunction ensureStates() {\n    while (states.length < stateCount) states.push({ locked: false, notes: [] });\n    if (states.length > stateCount) states.length = stateCount;\n}\n\nfunction noteName(note) {\n    var value = Math.max(0, Math.min(127, Math.round(Number(note) || 0)));\n    return NOTE_NAMES[value % 12] + (Math.floor(value / 12) - 2);\n}\n\nfunction count(value) {\n    stateCount = Math.max(2, Math.min(16, Math.round(Number(value) || 8)));\n    if (selectedState >= stateCount) selectedState = stateCount - 1;\n    if (activeState >= stateCount) activeState = -1;\n    ensureStates();\n    mgraphics.redraw();\n}\n\nfunction active(value) {\n    activeState = Math.round(Number(value));\n    if (activeState < 0 || activeState >= stateCount) activeState = -1;\n    mgraphics.redraw();\n}\n\nfunction selected(value) {\n    selectedState = Math.max(0, Math.min(stateCount - 1, Math.round(Number(value) || 0)));\n    mgraphics.redraw();\n}\n\nfunction mode(value) {\n    displayMode = Math.max(0, Math.min(2, Math.round(Number(value) || 0)));\n    mgraphics.redraw();\n}\n\nfunction state(index, locked) {\n    var stateIndex = Math.round(Number(index));\n    if (stateIndex < 0 || stateIndex >= 16) return;\n    while (states.length <= stateIndex) states.push({ locked: false, notes: [] });\n    var notes = Array.prototype.slice.call(arguments, 2)\n        .map(function (value) { return Math.round(Number(value)); })\n        .filter(function (value) { return value >= 0 && value <= 127; });\n    states[stateIndex] = { locked: Number(locked) >= 0.5, notes: notes.slice(0, 8) };\n    mgraphics.redraw();\n}\n\nfunction clear() {\n    states = [];\n    ensureStates();\n    mgraphics.redraw();\n}\n\nfunction useColor(color, alpha) {\n    mgraphics.set_source_rgba(color[0], color[1], color[2], alpha === undefined ? color[3] : alpha);\n}\n\nfunction centeredText(text, x, y, size, color, weight) {\n    mgraphics.select_font_face(\"Ableton Sans\", 0, weight || 0);\n    mgraphics.set_font_size(size);\n    useColor(color);\n    var extent = mgraphics.text_measure(String(text));\n    mgraphics.move_to(x - (extent[0] * 0.5), y + (extent[1] * 0.34));\n    mgraphics.show_text(String(text));\n}\n\nfunction compactVoicing(notes, dense) {\n    if (!notes || notes.length === 0) return [\"will generate\"];\n    if (dense) {\n        var lowest = noteName(Math.min.apply(null, notes));\n        var highest = noteName(Math.max.apply(null, notes));\n        return [lowest + \"…\" + highest];\n    }\n    var named = notes.map(noteName);\n    return [named.slice(0, 4).join(\" \"), named.slice(4, 8).join(\" \")];\n}\n\nfunction harmonySummary(notes) {\n    if (!notes || notes.length === 0) return [\"unvoiced\"];\n    var lowest = Math.min.apply(null, notes);\n    var pcs = [];\n    for (var i = 0; i < notes.length; i++) {\n        var pc = ((notes[i] % 12) + 12) % 12;\n        if (pcs.indexOf(pc) < 0) pcs.push(pc);\n    }\n    pcs.sort(function (a, b) { return a - b; });\n    var pitchNames = pcs.slice(0, 4).map(function (pc) { return NOTE_NAMES[pc]; }).join(\" \");\n    return [\"LOW \" + noteName(lowest), pitchNames + (pcs.length > 4 ? \" +\" : \"\")];\n}\n\nfunction paint() {\n    ensureStates();\n    var width = box.rect[2] - box.rect[0];\n    var height = box.rect[3] - box.rect[1];\n    var centerX = width * 0.5;\n    var centerY = height * 0.51;\n    var dense = stateCount > 10;\n    var radius = Math.min(width, height) * (dense ? 0.39 : 0.36);\n    var nodeRadius = dense ? Math.max(20, Math.min(29, 195 / stateCount)) : Math.max(29, Math.min(44, 275 / stateCount));\n    nodeCenters = [];\n\n    useColor(palette.background);\n    mgraphics.rectangle(0, 0, width, height);\n    mgraphics.fill();\n\n    mgraphics.set_line_width(1.5);\n    useColor(palette.ring);\n    mgraphics.arc(centerX, centerY, radius, 0, Math.PI * 2);\n    mgraphics.stroke();\n\n    centeredText(\"MUSICAL STATES\", centerX, centerY - 13, 11, palette.muted, 1);\n    centeredText(String(stateCount), centerX, centerY + 12, 26, palette.amber, 1);\n\n    for (var index = 0; index < stateCount; index++) {\n        var angle = (-Math.PI * 0.5) + ((Math.PI * 2 * index) / stateCount);\n        var x = centerX + (Math.cos(angle) * radius);\n        var y = centerY + (Math.sin(angle) * radius);\n        nodeCenters.push([x, y, nodeRadius]);\n        var item = states[index] || { locked: false, notes: [] };\n        var isActive = index === activeState;\n        var isSelected = index === selectedState;\n\n        useColor(isActive ? palette.active : (isSelected ? palette.selected : palette.node));\n        mgraphics.arc(x, y, nodeRadius, 0, Math.PI * 2);\n        mgraphics.fill();\n\n        mgraphics.set_line_width(isSelected ? 2.5 : 1);\n        useColor(item.locked ? palette.lock : (isActive ? palette.activeText : palette.ring), item.locked ? 1 : 0.85);\n        mgraphics.arc(x, y, nodeRadius - 1, 0, Math.PI * 2);\n        mgraphics.stroke();\n\n        var textColor = isActive ? palette.activeText : palette.text;\n        centeredText(String(index + 1), x, y - (dense ? 6 : 13), dense ? 9 : 11, textColor, 1);\n\n        if (displayMode === 0) {\n            centeredText(item.locked ? \"LOCK\" : \"OPEN\", x, y + (dense ? 7 : 8), dense ? 6.5 : 8, item.locked ? palette.lock : palette.muted, 1);\n        } else {\n            var summary = displayMode === 1 ? compactVoicing(item.notes, dense) : harmonySummary(item.notes);\n            if (dense) {\n                centeredText(summary[0], x, y + 7, 6.3, item.notes.length ? textColor : palette.muted, 0);\n            } else {\n                centeredText(summary[0], x, y + 3, 6.8, item.notes.length ? textColor : palette.muted, 0);\n                if (summary.length > 1) centeredText(summary[1], x, y + 13, 6.8, item.notes.length ? textColor : palette.muted, 0);\n            }\n        }\n\n        if (item.locked) {\n            useColor(palette.lock);\n            mgraphics.rectangle(x + nodeRadius - 10, y - nodeRadius + 4, 5, 5);\n            mgraphics.fill();\n        }\n    }\n}\n\nfunction onclick(x, y) {\n    for (var index = 0; index < nodeCenters.length; index++) {\n        var node = nodeCenters[index];\n        var dx = x - node[0];\n        var dy = y - node[1];\n        if ((dx * dx) + (dy * dy) <= node[2] * node[2]) {\n            selectedState = index;\n            outlet(0, index);\n            mgraphics.redraw();\n            return;\n        }\n    }\n}\nonclick.local = 1;\n\nfunction onresize() {\n    mgraphics.redraw();\n}\nonresize.local = 1;\n",
            "filename": "robo_cello_state_ring_v3.js",
            "flags": 1,
            "embed": 1,
            "autowatch": 0
          }
        }
      },
      {
        "box": {
          "id": "selected_voicing_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            8,
            492,
            484,
            162
          ],
          "presentation": 1,
          "presentation_rect": [
            8,
            492,
            484,
            162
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
          "id": "selected_voicing_title",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            499,
            160,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            499,
            160,
            15
          ],
          "text": "Selected State Voicing",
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
          "id": "selected_state_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            184,
            499,
            298,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            184,
            499,
            298,
            15
          ],
          "text": "Unlocked • Regenerates on Entry",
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
          "id": "selected_voice1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            524,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            524,
            224,
            22
          ],
          "text": "Cello 1  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            552,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            552,
            224,
            22
          ],
          "text": "Cello 2  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice3",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            580,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            580,
            224,
            22
          ],
          "text": "Cello 3  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice4",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            16,
            608,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            16,
            608,
            224,
            22
          ],
          "text": "Cello 4  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice5",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            252,
            524,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            252,
            524,
            224,
            22
          ],
          "text": "Cello 5  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice6",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            252,
            552,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            252,
            552,
            224,
            22
          ],
          "text": "Cello 6  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice7",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            252,
            580,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            252,
            580,
            224,
            22
          ],
          "text": "Cello 7  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "selected_voice8",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            252,
            608,
            224,
            22
          ],
          "presentation": 1,
          "presentation_rect": [
            252,
            608,
            224,
            22
          ],
          "text": "Cello 8  →  —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "musical_state_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            874,
            432,
            658,
            102
          ],
          "presentation": 1,
          "presentation_rect": [
            874,
            432,
            658,
            102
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
          "id": "musical_current_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            884,
            440,
            132,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            440,
            132,
            17
          ],
          "text": "Current State —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
          "fontface": 1,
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
          "id": "current_summary",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            884,
            460,
            638,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            460,
            638,
            18
          ],
          "text": "—",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "musical_next_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            884,
            485,
            132,
            17
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            485,
            132,
            17
          ],
          "text": "Next State —",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "next_summary",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            884,
            505,
            638,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            505,
            638,
            18
          ],
          "text": "—",
          "fontname": "Ableton Sans",
          "fontsize": 11,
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
          "id": "musical_countdown",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1400,
            440,
            120,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            1400,
            440,
            120,
            15
          ],
          "text": "Next change: —",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 2,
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
          "id": "musical_sequence",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1210,
            485,
            310,
            15
          ],
          "presentation": 1,
          "presentation_rect": [
            1210,
            485,
            310,
            15
          ],
          "text": "Buffer: Not generated",
          "fontname": "Ableton Sans",
          "fontsize": 8,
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
          "id": "vibrato_panel",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            874,
            542,
            658,
            112
          ],
          "presentation": 1,
          "presentation_rect": [
            874,
            542,
            658,
            112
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
          "id": "vibrato_group",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            884,
            549,
            180,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            549,
            180,
            14
          ],
          "text": "Dynamics • Vibrato",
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
          "id": "vibrato_rate",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            884,
            574,
            64,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            884,
            574,
            64,
            20
          ],
          "parameter_enable": 1,
          "varname": "Vibrato Rate",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Vibrato Rate",
              "parameter_shortname": "Vibrato Rate",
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
              "parameter_order": 40,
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
          "id": "vibrato_depth",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            960,
            574,
            64,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            960,
            574,
            64,
            20
          ],
          "parameter_enable": 1,
          "varname": "Vibrato Depth",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Vibrato Depth",
              "parameter_shortname": "Vibrato Depth",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                32
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 41,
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
          "id": "vibrato_rate_wander",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            1036,
            574,
            72,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1036,
            574,
            72,
            20
          ],
          "parameter_enable": 1,
          "varname": "Vibrato Rate Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Vibrato Rate Wander",
              "parameter_shortname": "Vibrato Rate Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                6
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 42,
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
          "id": "vibrato_depth_wander",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            1120,
            574,
            72,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1120,
            574,
            72,
            20
          ],
          "parameter_enable": 1,
          "varname": "Vibrato Depth Wander",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Vibrato Depth Wander",
              "parameter_shortname": "Vibrato Depth Wander",
              "parameter_mmin": 0,
              "parameter_mmax": 127,
              "parameter_initial": [
                6
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 128,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 43,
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
          "id": "vibrato_rate_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            880,
            596,
            72,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            880,
            596,
            72,
            13
          ],
          "text": "Vibrato Rate",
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
          "id": "vibrato_depth_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            956,
            596,
            72,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            956,
            596,
            72,
            13
          ],
          "text": "Vibrato Depth",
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
          "id": "vibrato_rate_wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1032,
            596,
            80,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1032,
            596,
            80,
            13
          ],
          "text": "Rate Wander",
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
          "id": "vibrato_depth_wander_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1116,
            596,
            80,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1116,
            596,
            80,
            13
          ],
          "text": "Depth Wander",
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
          "id": "vibrato_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1210,
            575,
            310,
            18
          ],
          "presentation": 1,
          "presentation_rect": [
            1210,
            575,
            310,
            18
          ],
          "text": "Vibrato Output • Rate Off • Depth Off",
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
          "id": "vibrato_help",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1210,
            602,
            310,
            32
          ],
          "presentation": 1,
          "presentation_rect": [
            1210,
            602,
            310,
            32
          ],
          "text": "Each cello receives independently varied values at state arrival.\nOutput remains off until controller numbers are assigned above.",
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
          "id": "state_count",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            1045,
            19,
            48,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1045,
            19,
            48,
            20
          ],
          "parameter_enable": 1,
          "varname": "State Count",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "State Count",
              "parameter_shortname": "State Count",
              "parameter_mmin": 2,
              "parameter_mmax": 16,
              "parameter_initial": [
                8
              ],
              "parameter_initial_enable": 1,
              "parameter_type": 1,
              "parameter_unitstyle": 0,
              "parameter_steps": 15,
              "parameter_exponent": 1,
              "parameter_invisible": 0,
              "parameter_mappable": 1,
              "parameter_order": 38,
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
          "id": "state_count_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            995,
            4,
            98,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            995,
            4,
            98,
            13
          ],
          "text": "State Count",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 1,
          "textjustification": 2,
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
          "id": "ring_display",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "float"
          ],
          "patching_rect": [
            1102,
            19,
            128,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1102,
            19,
            128,
            20
          ],
          "parameter_enable": 1,
          "varname": "Ring Display",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Ring Display",
              "parameter_shortname": "Ring Display",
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
              "parameter_order": 39,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "State Number",
                "Voicing Summary",
                "Root / Harmony"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "ring_display_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1102,
            4,
            128,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1102,
            4,
            128,
            13
          ],
          "text": "Ring Display",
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
          "id": "vibrato_rate_cc",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            1288,
            129,
            62,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1288,
            129,
            62,
            20
          ],
          "parameter_enable": 1,
          "varname": "Vibrato Rate CC",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Vibrato Rate CC",
              "parameter_shortname": "Vibrato Rate CC",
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
              "parameter_order": 44,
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
          "id": "vibrato_depth_cc",
          "maxclass": "live.numbox",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "float"
          ],
          "patching_rect": [
            1360,
            129,
            62,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            1360,
            129,
            62,
            20
          ],
          "parameter_enable": 1,
          "varname": "Vibrato Depth CC",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Vibrato Depth CC",
              "parameter_shortname": "Vibrato Depth CC",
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
              "parameter_order": 45,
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
          "id": "vibrato_rate_cc_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1284,
            151,
            70,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1284,
            151,
            70,
            13
          ],
          "text": "Rate CC",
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
          "id": "vibrato_depth_cc_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1356,
            151,
            70,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            1356,
            151,
            70,
            13
          ],
          "text": "Depth CC",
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
          "id": "vibrato_cc_notice",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            1278,
            165,
            246,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            1278,
            165,
            246,
            16
          ],
          "text": "-1 means Off • MIDI is sent only when a controller is assigned",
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
          "text": "route status warnings current_state next_state countdown sequence selected_label harmony_status range_status bow_status state_length_ui activity_ui wander_ui spread_ui chaos_ui harmony_bias_ui lock_ui weights_ui channels_ui debug1 debug2 debug3 debug4 debug5 debug6 debug7 debug8 state_count_ui ring_mode_ui weights_size weights_label ring_count ring_active ring_selected ring_mode ring_state selected_state_status selected_voice1 selected_voice2 selected_voice3 selected_voice4 selected_voice5 selected_voice6 selected_voice7 selected_voice8 current_summary next_summary vibrato_status generation_mode_ui lookahead_ui lookahead_active generation_length_active mode_status",
          "numinlets": 1,
          "numoutlets": 54,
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
          ],
          "patching_rect": [
            65,
            500,
            1200,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            70,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_warnings",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            185,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_current_state",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            300,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_next_state",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            415,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_countdown",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            530,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_sequence",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            645,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_label",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            760,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_harmony_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            875,
            540,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_range_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            70,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_bow_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            185,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_state_length_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            300,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_activity_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            415,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_wander_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            530,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_spread_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            645,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_chaos_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            760,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_harmony_bias_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            875,
            568,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_lock_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            70,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_weights_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            185,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_channels_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            300,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug1",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            415,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug2",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            530,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug3",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            645,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug4",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            760,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug5",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            875,
            596,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug6",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            70,
            624,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug7",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            185,
            624,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_debug8",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            300,
            624,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_state_count_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            415,
            624,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_ring_mode_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            530,
            624,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_state_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            530,
            652,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_weights_label",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            760,
            624,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice1",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            645,
            652,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice2",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            760,
            652,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice3",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            875,
            652,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice4",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            70,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice5",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            185,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice6",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            300,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice7",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            415,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_selected_voice8",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            530,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_current_summary",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            645,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_next_summary",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            760,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_vibrato_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            875,
            680,
            105,
            22
          ]
        }
      },
      {
        "box": {
          "id": "weights_size_prepend",
          "maxclass": "newobj",
          "text": "prepend size",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            930,
            680,
            100,
            22
          ]
        }
      },
      {
        "box": {
          "id": "ring_ring_count_prepend",
          "maxclass": "newobj",
          "text": "prepend count",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1000,
            762,
            120,
            22
          ]
        }
      },
      {
        "box": {
          "id": "ring_ring_active_prepend",
          "maxclass": "newobj",
          "text": "prepend active",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1000,
            764,
            120,
            22
          ]
        }
      },
      {
        "box": {
          "id": "ring_ring_selected_prepend",
          "maxclass": "newobj",
          "text": "prepend selected",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1000,
            766,
            120,
            22
          ]
        }
      },
      {
        "box": {
          "id": "ring_ring_mode_prepend",
          "maxclass": "newobj",
          "text": "prepend mode",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1000,
            768,
            120,
            22
          ]
        }
      },
      {
        "box": {
          "id": "ring_ring_state_prepend",
          "maxclass": "newobj",
          "text": "prepend state",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1000,
            770,
            120,
            22
          ]
        }
      },
      {
        "box": {
          "id": "ring_select_prepend",
          "maxclass": "newobj",
          "text": "prepend select_state",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20,
            1080,
            140,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_state_count",
          "maxclass": "newobj",
          "text": "prepend state_count",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1103,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_ring_display",
          "maxclass": "newobj",
          "text": "prepend ring_display",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1105,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_vibrato_rate",
          "maxclass": "newobj",
          "text": "prepend vibrato_rate",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1107,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_vibrato_depth",
          "maxclass": "newobj",
          "text": "prepend vibrato_depth",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1109,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_vibrato_rate_wander",
          "maxclass": "newobj",
          "text": "prepend vibrato_rate_wander",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1111,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_vibrato_depth_wander",
          "maxclass": "newobj",
          "text": "prepend vibrato_depth_wander",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1113,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_vibrato_rate_cc",
          "maxclass": "newobj",
          "text": "prepend vibrato_rate_cc",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1115,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_vibrato_depth_cc",
          "maxclass": "newobj",
          "text": "prepend vibrato_depth_cc",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180,
            1117,
            170,
            22
          ]
        }
      },
      {
        "box": {
          "id": "generation_mode",
          "maxclass": "live.menu",
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "float"
          ],
          "patching_rect": [
            294,
            19,
            110,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            294,
            19,
            110,
            20
          ],
          "parameter_enable": 1,
          "varname": "Mode",
          "saved_attribute_attributes": {
            "valueof": {
              "parameter_longname": "Mode",
              "parameter_shortname": "Mode",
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
              "parameter_order": 0,
              "parameter_modmode": 0,
              "parameter_linknames": 1,
              "parameter_info": "",
              "parameter_units": "",
              "parameter_speedlim": 0,
              "parameter_enum": [
                "Generate Ahead",
                "Continuous"
              ]
            }
          }
        }
      },
      {
        "box": {
          "id": "generation_mode_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            294,
            4,
            110,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            294,
            4,
            110,
            13
          ],
          "text": "Mode",
          "fontname": "Ableton Sans",
          "fontsize": 8,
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
          "id": "generation_length_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            412,
            4,
            76,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            412,
            4,
            76,
            13
          ],
          "text": "Generate Length",
          "fontname": "Ableton Sans",
          "fontsize": 8,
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
          "id": "sequence_mode_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            496,
            4,
            100,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            496,
            4,
            100,
            13
          ],
          "text": "State Order",
          "fontname": "Ableton Sans",
          "fontsize": 8,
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
          "id": "lookahead_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            604,
            4,
            92,
            13
          ],
          "presentation": 1,
          "presentation_rect": [
            604,
            4,
            92,
            13
          ],
          "text": "Lookahead",
          "fontname": "Ableton Sans",
          "fontsize": 8,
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
          "id": "set_generation_mode_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            224,
            1220,
            90,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_lookahead_ui",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            227,
            1220,
            90,
            22
          ]
        }
      },
      {
        "box": {
          "id": "set_mode_status",
          "maxclass": "newobj",
          "text": "prepend set",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            236,
            1220,
            90,
            22
          ]
        }
      },
      {
        "box": {
          "id": "active_lookahead_active",
          "maxclass": "newobj",
          "text": "prepend active",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            570,
            1220,
            100,
            22
          ]
        }
      },
      {
        "box": {
          "id": "active_generation_length_active",
          "maxclass": "newobj",
          "text": "prepend active",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            573,
            1220,
            100,
            22
          ]
        }
      },
      {
        "box": {
          "id": "prepend_generation_mode",
          "maxclass": "newobj",
          "text": "prepend generation_mode",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20,
            1200,
            160,
            22
          ]
        }
      }
    ],
    "lines": [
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
      },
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
            "musical_current_label",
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
            "musical_next_label",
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
            "musical_countdown",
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
            "musical_sequence",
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
            20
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
            21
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
            22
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
            23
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
            24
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
            25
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
            26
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
            "ui_route",
            27
          ],
          "destination": [
            "set_state_count_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_state_count_ui",
            0
          ],
          "destination": [
            "state_count",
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
            "set_ring_mode_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_ring_mode_ui",
            0
          ],
          "destination": [
            "ring_display",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            36
          ],
          "destination": [
            "set_selected_state_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_state_status",
            0
          ],
          "destination": [
            "selected_state_status",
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
            "set_weights_label",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_weights_label",
            0
          ],
          "destination": [
            "weights_group",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            37
          ],
          "destination": [
            "set_selected_voice1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice1",
            0
          ],
          "destination": [
            "selected_voice1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            38
          ],
          "destination": [
            "set_selected_voice2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice2",
            0
          ],
          "destination": [
            "selected_voice2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            39
          ],
          "destination": [
            "set_selected_voice3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice3",
            0
          ],
          "destination": [
            "selected_voice3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            40
          ],
          "destination": [
            "set_selected_voice4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice4",
            0
          ],
          "destination": [
            "selected_voice4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            41
          ],
          "destination": [
            "set_selected_voice5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice5",
            0
          ],
          "destination": [
            "selected_voice5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            42
          ],
          "destination": [
            "set_selected_voice6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice6",
            0
          ],
          "destination": [
            "selected_voice6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            43
          ],
          "destination": [
            "set_selected_voice7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice7",
            0
          ],
          "destination": [
            "selected_voice7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            44
          ],
          "destination": [
            "set_selected_voice8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_selected_voice8",
            0
          ],
          "destination": [
            "selected_voice8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            45
          ],
          "destination": [
            "set_current_summary",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_current_summary",
            0
          ],
          "destination": [
            "current_summary",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            46
          ],
          "destination": [
            "set_next_summary",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_next_summary",
            0
          ],
          "destination": [
            "next_summary",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            47
          ],
          "destination": [
            "set_vibrato_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_vibrato_status",
            0
          ],
          "destination": [
            "vibrato_status",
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
            "weights_size_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "weights_size_prepend",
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
            31
          ],
          "destination": [
            "ring_ring_count_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ring_ring_count_prepend",
            0
          ],
          "destination": [
            "state_ring_v3",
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
            "ring_ring_active_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ring_ring_active_prepend",
            0
          ],
          "destination": [
            "state_ring_v3",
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
            "ring_ring_selected_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ring_ring_selected_prepend",
            0
          ],
          "destination": [
            "state_ring_v3",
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
            "ring_ring_mode_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ring_ring_mode_prepend",
            0
          ],
          "destination": [
            "state_ring_v3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            35
          ],
          "destination": [
            "ring_ring_state_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ring_ring_state_prepend",
            0
          ],
          "destination": [
            "state_ring_v3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "state_ring_v3",
            0
          ],
          "destination": [
            "ring_select_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ring_select_prepend",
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
            "state_count",
            0
          ],
          "destination": [
            "prepend_state_count",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_state_count",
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
            "ring_display",
            0
          ],
          "destination": [
            "prepend_ring_display",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_ring_display",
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
            "vibrato_rate",
            0
          ],
          "destination": [
            "prepend_vibrato_rate",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_vibrato_rate",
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
            "vibrato_depth",
            0
          ],
          "destination": [
            "prepend_vibrato_depth",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_vibrato_depth",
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
            "vibrato_rate_wander",
            0
          ],
          "destination": [
            "prepend_vibrato_rate_wander",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_vibrato_rate_wander",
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
            "vibrato_depth_wander",
            0
          ],
          "destination": [
            "prepend_vibrato_depth_wander",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_vibrato_depth_wander",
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
            "vibrato_rate_cc",
            0
          ],
          "destination": [
            "prepend_vibrato_rate_cc",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_vibrato_rate_cc",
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
            "vibrato_depth_cc",
            0
          ],
          "destination": [
            "prepend_vibrato_depth_cc",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_vibrato_depth_cc",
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
            "ui_route",
            48
          ],
          "destination": [
            "set_generation_mode_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_generation_mode_ui",
            0
          ],
          "destination": [
            "generation_mode",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            49
          ],
          "destination": [
            "set_lookahead_ui",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_lookahead_ui",
            0
          ],
          "destination": [
            "lookahead",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            52
          ],
          "destination": [
            "set_mode_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "set_mode_status",
            0
          ],
          "destination": [
            "mode_notice",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            50
          ],
          "destination": [
            "active_lookahead_active",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "active_lookahead_active",
            0
          ],
          "destination": [
            "lookahead",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ui_route",
            51
          ],
          "destination": [
            "active_generation_length_active",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "active_generation_length_active",
            0
          ],
          "destination": [
            "generation_length",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "generation_mode",
            0
          ],
          "destination": [
            "prepend_generation_mode",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "prepend_generation_mode",
            0
          ],
          "destination": [
            "editor_outlet",
            0
          ]
        }
      }
    ],
    "parameters": {
      "parameterbanks": {},
      "inherited_shortname": 1,
      "generation_length": [
        "Generate Length",
        "Generate Length",
        0
      ],
      "sequence_mode": [
        "State Order",
        "State Order",
        0
      ],
      "lookahead": [
        "Lookahead",
        "Lookahead",
        0
      ],
      "state_length": [
        "Length",
        "Length",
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
        "Full Travel Time",
        "Full Travel Time",
        0
      ],
      "pressure_base": [
        "Pressure",
        "Pressure",
        0
      ],
      "pressure_wander": [
        "Pressure Wander",
        "Pressure Wander",
        0
      ],
      "pressure_attack": [
        "Attack",
        "Attack",
        0
      ],
      "pressure_release": [
        "Release",
        "Release",
        0
      ],
      "pressure_resolution": [
        "Pressure Detail",
        "Pressure Detail",
        0
      ],
      "pressure_move": [
        "Pressure While Moving",
        "Pressure While Moving",
        0
      ],
      "pressure_min": [
        "Minimum Pressure",
        "Minimum Pressure",
        0
      ],
      "pressure_max": [
        "Maximum Pressure",
        "Maximum Pressure",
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
        "Bow Speed",
        "Bow Speed",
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
        "Up Travel Factor",
        "Up Travel Factor",
        0
      ],
      "travel_down": [
        "Down Travel Factor",
        "Down Travel Factor",
        0
      ],
      "state_count": [
        "State Count",
        "State Count",
        0
      ],
      "ring_display": [
        "Ring Display",
        "Ring Display",
        0
      ],
      "vibrato_rate": [
        "Vibrato Rate",
        "Vibrato Rate",
        0
      ],
      "vibrato_depth": [
        "Vibrato Depth",
        "Vibrato Depth",
        0
      ],
      "vibrato_rate_wander": [
        "Vibrato Rate Wander",
        "Vibrato Rate Wander",
        0
      ],
      "vibrato_depth_wander": [
        "Vibrato Depth Wander",
        "Vibrato Depth Wander",
        0
      ],
      "vibrato_rate_cc": [
        "Vibrato Rate CC",
        "Vibrato Rate CC",
        0
      ],
      "vibrato_depth_cc": [
        "Vibrato Depth CC",
        "Vibrato Depth CC",
        0
      ],
      "generation_mode": [
        "Mode",
        "Mode",
        0
      ]
    },
    "dependency_cache": [],
    "autosave": 0
  }
}
