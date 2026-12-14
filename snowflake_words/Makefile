# =====================================================================
#  Makefile — render the snowflake word art to STL / PNG
# =====================================================================
#
#  Run inside this folder, or as `make -C snowflake_words ...`:
#
#    make text="Holidays"                    -> Holidays.stl
#    make text="Holidays" arms="random"      -> Holidays.stl, varied arm counts
#    make text="Holidays" seed=7             -> Holidays.stl, arrangement for seed 7
#    make text="HI" cell=10 min_width=1.0    -> HI.stl
#    make png text="Holidays"                -> Holidays.png (top view)
#    make                                    -> snowflake_words.stl at .scad defaults
#    make clean                              -> remove generated *.stl / *.png
#
#  Knobs mirror the .scad settings (`text` maps to `word`); knobs you do
#  not pass keep the .scad default. Values are typed for you: plain
#  numbers and true/false pass through bare, anything else (e.g. the word
#  random) is quoted for openscad. The .scad ECHO lines (word, seed, flake
#  count, bed size) print on every render — pin an arrangement by keeping
#  its seed. STL/PNG are named after `text`
#  (spaces become underscores); use A-Z, 0-9 and spaces in `text`.
# =====================================================================

OPENSCAD ?= openscad
SCAD     := snowflake_words.scad

# knobs forwarded to the .scad when set (command line or environment)
KNOBS := seed arms branch_min branch_max branch_angle branch_len
KNOBS += length_taper sub_prob max_depth flake_fill min_width link_width
KNOBS += cell char_gap thickness centered

empty  :=
space  := $(empty) $(empty)

# non-empty when $(1) can pass bare to openscad: true/false or a plain number
# (make's $(if) sees "0" as true, so this returns y / nothing, never 0 / 1)
is_plain = $(if $(filter true false,$(1)),y,$(if $(filter 1,$(shell printf %s '$(1)' | grep -Ec '^-?[0-9]+([.][0-9]+)?$$')),y,))

# quote string values so openscad parses them as strings, not identifiers
esc = $(if $(call is_plain,$(1)),$(1),"$(1)")

DEFS := $(if $(text),-D 'word=$(call esc,$(text))') $(foreach k,$(KNOBS),$(if $(value $(k)),-D '$(k)=$(call esc,$(value $(k)))'))

OUT := $(if $(text),$(subst $(space),_,$(text)),snowflake_words)

.PHONY: all stl png clean

all: stl

stl:
	$(OPENSCAD) --render $(DEFS) -o $(OUT).stl $(SCAD)

png:
	$(OPENSCAD) --render --projection=o --viewall --autocenter --imgsize=1600,400 $(DEFS) -o $(OUT).png $(SCAD)

clean:
	rm -f *.stl *.png