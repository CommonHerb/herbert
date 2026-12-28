BUILD   := build

# --- Guard scanner -----------------------------------------------------
# tools/scan.herb checks BOOTSTRAP-ALLOWLIST against the tracked files. Like every
# Herbert program here, the committed seed builds it (the rule beside the hosted
# apps, below), so make check needs no C compiler.
SCANNER := $(BUILD)/scan
TRACKED := $(BUILD)/tracked.txt
scan_SOURCES := lib/linux.herb lib/text.herb tools/scan.herb
# Makes what the compiler carries of stack/core.herb and of the collector (the rule
# compiler-source, below).
core-text_SOURCES := tools/core_text.herb
# The scanner's own checks, written in Herbert (checks/scans.herb): it runs the
# scanner on lists it makes, in a folder of its own under the one given here.
scans_SOURCES := lib/linux.herb lib/text.herb lib/folder.herb lib/child.herb checks/scans.herb

# The source of a program made of these files, for the compiler's standard input: each
# behind a line that names it, the program's own last (docs/LANGUAGE.md, section 8).
parted = for file in $(1); do printf '%s\n' "-- part: $$file"; cat "$$file"; done

.PHONY: all check reseed verify-local clean

# The everyday library (lib/README.md), and the examples written on it.
EVERYDAY := linux text sha256 files program random csv clock terminal json
WEB := net hash aead curves certs dns inflate wire tls http web feeds server
PICTURES := inflate canvas png
SOUND := sound wav
EVERYDAY_APPS := election snake countdown prompter overdue
WEB_APPS := feedsheet weather headlines signup
PICTURES_APPS := chart
SOUND_APPS := chime

all: $(SCANNER)

check: $(SCANNER) $(BUILD)/scans compiler-source-check
	@$(BUILD)/scans "$(CURDIR)/$(SCANNER)" "$${TMPDIR:-/tmp}"
	@git ls-files > $(TRACKED)
	@./$(SCANNER) $(TRACKED)

# The checks written in Herbert (checks/). The committed seed builds the runner,
# and the runner holds a compiler (the seed, or COMPILER=/absolute/path) to
# every case in the files below: it must rebuild itself byte for byte, and each
# program must give its answer. With SAME=/absolute/path, a copy of that second
# compiler made executable (so the committed seed may be named) also builds
# every case that is not refused, and its program must be the first's byte for
# byte (run --same); with SAME unset, build/same is a copy of the seed that is
# never run. VERIFYING.md says what a case is.
ANSWERS := checks/rebuild.cases checks/first.cases checks/language.cases checks/loops.cases checks/types.cases checks/numbers.cases checks/decimals.cases checks/nothing.cases checks/functions.cases checks/words.cases checks/parts.cases checks/messages.cases checks/libraries.cases checks/rundown.cases checks/sound.cases checks/fragments.cases checks/memory.cases checks/memory_long.cases checks/planted.cases
.PHONY: answers
answers:
	@work=$$(mktemp -d "$${TMPDIR:-/tmp}/herbert-answers.XXXXXX") && mkdir "$$work/build" "$$work/run" && \
	  (cd bootstrap/seed && sha256sum -c --quiet gen1.seed.sha256) && \
	  cp bootstrap/seed/gen1.seed "$$work/build/seed" && chmod u+x "$$work/build/seed" && \
	  cp "$${SAME:-$$work/build/seed}" "$$work/build/same" && chmod u+x "$$work/build/same" && \
	  { $(call parted,$(run_SOURCES)); } > "$$work/build/run.herb" && \
	  (cd "$$work/build" && ./seed < run.herb > marker 2> errors) && chmod u+x "$$work/build/a.out" && \
	  "$$work/build/a.out" $${SAME:+--same "$$work/build/same"} "$${COMPILER:-$$work/build/seed}" "$$work/run" "$(CURDIR)" $(addprefix $(CURDIR)/,$(ANSWERS)) && \
	  rm -rf "$${work:?}" || { echo "answers: FAILED; what it left is in $$work" >&2; exit 1; }

# The stress compilers: this checkout's compiler with checks/heap_stress.herb in place of
# stack/heap_pace.herb, so that its programs collect at every request for memory while they
# are small and overwrite what they free; and one with checks/heap_tight.herb, whose blocks
# follow one another in a room as in any program. For each, the committed seed builds the first
# compiler; that one builds the second, whose own run is under the same pace then; the second
# must rebuild itself byte for byte and give the cases their answers, but for those marked
# exact (run --stress); the second pace goes over the six files that make most. A value that
# the collector gives up too early shows here, and nowhere else for certain. A quarter of an
# hour, and up to twice that on a busy computer: so it is no part of verify-local, and a job of
# its own in CI. stress-part, about a minute, is: the same two compilers over the cases that
# were written for the collector, but for the long ones. All of it stays in build/stress or
# build/stress-part, the runner's folders too, until make clean.
.PHONY: stress stress-part
stress: heap_stress_CASES := $(filter-out checks/rebuild.cases,$(ANSWERS))
stress: heap_tight_CASES := $(addprefix checks/,memory.cases memory_long.cases functions.cases words.cases types.cases nothing.cases loops.cases)
stress-part: heap_stress_CASES := checks/memory.cases checks/functions.cases
stress-part: heap_tight_CASES := checks/memory.cases checks/functions.cases
stress stress-part: compiler-source-check $(BUILD)/run
	@set -eu; for pace in heap_stress heap_tight; do \
	  dir=$(BUILD)/$@/$$pace; mkdir -p $$dir; \
	  cat stack/heap.herb checks/$$pace.herb | $(BUILD)/core-text > $$dir/heap_text.herb; \
	  cat $(patsubst %/heap_text.herb,$$dir/heap_text.herb,$(COMPILER_SOURCES)) > $$dir/source.herb; \
	  cp bootstrap/seed/gen1.seed $$dir/compiler0; \
	  (cd $$dir; for n in 0 1 2; do \
	    chmod u+x compiler$$n; ./compiler$$n < source.herb > marker; mv a.out compiler$$((n + 1)); \
	  done; cmp compiler2 compiler3); \
	  case $$pace in \
	    heap_stress) cases="$(addprefix $(CURDIR)/,$(heap_stress_CASES))";; \
	    *) cases="$(addprefix $(CURDIR)/,$(heap_tight_CASES))";; \
	  esac; \
	  work=$$(mktemp -d "$(CURDIR)/$$dir/work.XXXXXX"); \
	  $(BUILD)/run --stress "$(CURDIR)/$$dir/compiler2" "$$work" "$(CURDIR)" $$cases || \
	    { echo "$@: FAILED with checks/$$pace.herb; what it left is in $$work" >&2; exit 1; }; \
	done

# The window checks, written in Herbert (checks/hands.herb). The committed seed
# builds Notes, Rundown, Scope, Maze, First steps, the check and its stand-in; the check
# starts a display nobody sees (Xvfb, a host tool as the desktop's own display
# server is), opens the programs on it and presses their keys. It makes its own
# folder under the one given here and, when every check passes, removes from it
# what it made, name by name. VERIFYING.md says what it holds the programs to.
.PHONY: hands
hands: notes scope maze first-steps rundown $(BUILD)/hands $(BUILD)/stand-in
	@$(BUILD)/hands "$(CURDIR)/$(BUILD)/notes" "$(CURDIR)/$(BUILD)/scope" "$(CURDIR)/$(BUILD)/maze" "$(CURDIR)/$(BUILD)/first-steps" "$(CURDIR)/$(BUILD)/rundown" "$(CURDIR)/$(BUILD)/stand-in" "$${TMPDIR:-/tmp}"

# Scope's helper's checks, written in Herbert (checks/helper.herb). The committed
# seed builds the helper and the check; the check starts the helper on this
# computer only (addresses in 127.77.0.0/16, ports 47700 to 47799), in a folder
# it makes under the one given here and removes again when every check passes.
# VERIFYING.md says what it holds the helper to.
.PHONY: helper
helper: $(BUILD)/scope-helper $(BUILD)/helper
	@$(BUILD)/helper "$(CURDIR)/$(BUILD)/scope-helper" "$${TMPDIR:-/tmp}"

# Calls made by the publisher, the two saves and Scope's helper, watched in
# the check's own children. All connections stay on this computer.
.PHONY: syscalls
syscalls: $(BUILD)/scope-helper $(BUILD)/syscalls
	@$(BUILD)/syscalls "$(CURDIR)" "$(CURDIR)/$(BUILD)/scope-helper" "$${TMPDIR:-/tmp}"

# Offline examples and the committed table. The official files stay local
# to whoever runs build/unicode-tables with them (docs/UNICODE.md).
.PHONY: unicode
unicode: $(BUILD)/unicode-tables $(BUILD)/unicode
	@$(BUILD)/unicode "$(CURDIR)/$(BUILD)/unicode-tables" "$(CURDIR)" "$${TMPDIR:-/tmp}"

# Election, Snake and the smaller examples as a person meets them, written in
# Herbert (checks/player.herb). The committed seed builds them and the check; the
# check asks Linux for a terminal of its own, starts them on it with arguments,
# plays Snake by its arrow keys until it scores, and looks at how each leaves
# the terminal. Scope is here for the sizes it prints, which need no window. It
# writes nothing on the disk. VERIFYING.md says what it holds them to.
.PHONY: player
player: $(EVERYDAY_APPS) $(WEB_APPS) $(PICTURES_APPS) $(SOUND_APPS) scope $(BUILD)/player
	@$(BUILD)/player "$(CURDIR)/$(BUILD)" "$(CURDIR)/examples"

# The seed maker's checks, written in Herbert (checks/seeds.herb). The committed
# seed builds the seed maker, the check runner, the check and a stand-in
# compiler; the check runs the seed maker on small checkouts of its own, in a
# folder it makes under the one given here and takes away again when every
# check passes, and never writes in this checkout. VERIFYING.md says what it
# holds the seed maker to.
.PHONY: seeds
seeds: $(BUILD)/seeds $(BUILD)/reseed $(BUILD)/run $(BUILD)/seed-stand-in
	@$(BUILD)/seeds "$(CURDIR)/$(BUILD)/reseed" "$(CURDIR)/$(BUILD)/run" "$(CURDIR)/$(BUILD)/seed-stand-in" "$(CURDIR)" "$${TMPDIR:-/tmp}"

# The herbert command: build/herbert, with the compiler beside it (a copy of the committed
# seed) and lib/ too, which is where it looks for them (tools/herbert.herb). make install
# puts the three in PREFIX/lib/herbert, and PREFIX/bin/herbert as a link to the command;
# PREFIX is the .local of whoever types it unless they say otherwise. The files of lib/ that
# it puts there are listed in PREFIX/lib/herbert/installed, each with its checksum: by that list
# make uninstall takes them away, and the next make install before it puts its own there. That
# list, herbert and compiler are replaced and taken away whatever is in them. Any other file
# that is not in the list, or is no longer what the list says, is somebody's own: it stays and
# is named; and when it has the name of a file of the library, make install changes nothing.
# PREFIX/bin and PREFIX/lib stay. Neither touches a herbert that is not such a link, nor a
# folder that is one, and install no lib/herbert that no such link leads to.
PREFIX ?= $(HOME)/.local
LIBRARY := $(sort $(wildcard lib/*.herb))
# In PREFIX/lib/herbert: the files of the list that are as it says; and all else that is there, which
# neither goes on without: when a folder there cannot be listed, find says why, and nothing is changed.
ours = if test -f installed; then grep -xE '[0-9a-f]{64}  lib/[A-Za-z0-9_]+\.herb' installed | LC_ALL=C sha256sum -c 2>/dev/null | sed -n 's/: OK$$//p'; fi
others = all=$$(find . -mindepth 1 -maxdepth 1 ! -name lib ! -name herbert ! -name compiler ! -name installed && { test ! -d lib || find ./lib -mindepth 1 -maxdepth 1; }) && printf '%s\n' "$$all" | sed 's|^\./||' | grep -vxF -e "$$($(ours))" | LC_ALL=C sort
unlist = $(ours) | while read -r file; do rm -f -- "$$file"; done
cannot_list = { printf '%s: what is in %s cannot be listed; nothing is changed\n' $(1) "$$home" >&2; exit 1; }
named = while IFS= read -r file; do printf '  %s/%s\n' "$$home" "$$file"; done
.PHONY: herbert install uninstall
herbert: $(BUILD)/herbert
	@cp bootstrap/seed/gen1.seed $(BUILD)/compiler.new && chmod 755 $(BUILD)/compiler.new && mv $(BUILD)/compiler.new $(BUILD)/compiler
	@ln -sfn ../lib $(BUILD)/lib

install: herbert
	@set -eu; command="$(PREFIX)/bin/herbert"; home="$(PREFIX)/lib/herbert"; \
	  if { test -e "$$command" || test -h "$$command"; } && test "$$(readlink "$$command")" != ../lib/herbert/herbert; then \
	    printf 'install: %s is there already and is not this one; nothing is changed\n' "$$command" >&2; exit 1; \
	  fi; \
	  if { test ! -h "$$command" && test -e "$$home"; } || test -h "$$home" || test -h "$$home/lib"; then \
	    printf 'install: %s is there already, and is not what make install puts there; nothing is changed. Look in that folder, and delete it when nothing in it is yours\n' "$$home" >&2; exit 1; \
	  fi; \
	  own=$$(test ! -e "$$home" || { cd "$$home" && $(others); }) || $(call cannot_list,install); \
	  taken=$$(printf '%s\n' $(LIBRARY) | grep -xF -e "$$own" || :); \
	  if test -n "$$taken"; then \
	    { printf 'install: nothing is changed. These have the name of a file of the library, and are not as make install puts them there; move each to another place, and type make install again:\n'; \
	      printf '%s\n' "$$taken" | $(named); } >&2; exit 1; \
	  fi; \
	  mkdir -p "$(PREFIX)/bin" "$$home/lib"; \
	  (cd "$$home" && $(unlist)); \
	  sha256sum $(LIBRARY) > "$$home/installed"; \
	  install -m 755 $(BUILD)/herbert $(BUILD)/compiler "$$home"; \
	  install -m 644 $(LIBRARY) "$$home/lib"; \
	  ln -sfn ../lib/herbert/herbert "$$command"; \
	  if test -n "$$own"; then \
	    { printf 'install: these are not from make install, and stay:\n'; printf '%s\n' "$$own" | $(named); } >&2; \
	  fi; \
	  case ":$${PATH:-}:" in \
	    *":$(PREFIX)/bin:"*) printf 'herbert is %s\n' "$$command";; \
	    *) printf 'herbert is %s; to type it by its name alone, put %s in PATH\n' "$$command" "$(PREFIX)/bin";; \
	  esac

uninstall:
	@set -eu; command="$(PREFIX)/bin/herbert"; home="$(PREFIX)/lib/herbert"; \
	  if test "$$(readlink "$$command")" != ../lib/herbert/herbert || test -h "$$home" || test -h "$$home/lib"; then \
	    printf 'uninstall: %s is not a herbert that make install put there; nothing is changed\n' "$$command" >&2; exit 1; \
	  fi; \
	  own=$$(cd "$$home" && $(others)) || $(call cannot_list,uninstall); \
	  (cd "$$home" && { $(unlist); rm -f -- herbert compiler installed; }); \
	  rm -f -- "$$command"; \
	  rmdir -- "$$home/lib" "$$home" 2>/dev/null || :; \
	  if test -d "$$home"; then \
	    { printf 'uninstall: these are not from make install, or somebody has changed them, and they stay; delete each that you do not need:\n'; (cd "$$home" && $(others)) | $(named); } >&2; \
	  fi

# The command's checks, written in Herbert (checks/herbert.herb): what a person can
# type, each thing that can be wrong, that nothing is written over but a program and
# nothing left behind, that each example builds by its name alone, and make install and make
# uninstall, all in a folder that it makes under the one given here and takes away again
# when every check passes.
.PHONY: command
command: herbert $(BUILD)/command
	@$(BUILD)/command "$(CURDIR)/$(BUILD)/herbert" "$(CURDIR)/$(BUILD)/compiler" "$(CURDIR)" "$$(command -v $(MAKE_COMMAND))" "$${TMPDIR:-/tmp}"

# The beginner's book's checks, written in Herbert (checks/learn.herb): every
# named box, command, result, refusal, conversation and drawn page in
# docs/LEARN.md, run in order on a private terminal and a hidden display (Xvfb),
# in a folder it makes under the one given here and removes when every check passes.
.PHONY: learn
learn: herbert $(BUILD)/learn
	@$(BUILD)/learn "$(CURDIR)/$(BUILD)/herbert" "$(CURDIR)/$(BUILD)/compiler" "$(CURDIR)" "$${TMPDIR:-/tmp}"

# The compiler's command-line checks, written in Herbert (checks/cli.herb).
# The committed seed builds the check and the runner. The check starts the
# compiler (a copy of the seed, or COMPILER=/absolute/path) itself, in each
# state the runner never sets up: an old a.out, a link or a folder in its
# place, standard input closed, a folder or a pipe, standard output closed or
# full, a folder it cannot read or write in, a file-size or memory limit. It
# also runs the runner over planted cases with a stand-in compiler (the check
# itself, run with no arguments), and with a copy of it as a second compiler
# (run --same); and it runs this make's answers target once, with a copy of
# it as SAME, which must fail with every program compared differing, and its
# program target on the first program lib/README.md shows (the make is named
# last here, by MAKE_COMMAND, so that make -n does not run this line). It works in a folder it makes under the one given here and removes
# it when every check passes. About a minute: one planted compile waits out
# the runner's 60 seconds. VERIFYING.md says what it holds the compiler to.
.PHONY: cli
cli: $(BUILD)/cli $(BUILD)/run
	@cd bootstrap/seed && sha256sum -c --quiet gen1.seed.sha256
	@cp bootstrap/seed/gen1.seed $(BUILD)/cli-seed && chmod u+x $(BUILD)/cli-seed
	@$(BUILD)/cli "$${COMPILER:-$(CURDIR)/$(BUILD)/cli-seed}" "$(CURDIR)/$(BUILD)/run" "$(CURDIR)" "$${TMPDIR:-/tmp}" "$$(command -v $(MAKE_COMMAND))"

# Developer builds use the same committed compiler, which is given the support units and
# the program as one source made of files. Values travel via environment
# variables so source/output paths with spaces never become shell syntax.
.PHONY: program
program: SHELL := /bin/bash
# Do not recursively expand user filenames as Make expressions, including via
# Make's automatic export of command-line variables.
unexport SOURCE SUPPORT OUTPUT
program: export PROGRAM_SOURCE = $(value SOURCE)
program: export PROGRAM_SUPPORT = $(value SUPPORT)
program: export PROGRAM_EVERYDAY = $(EVERYDAY)
program: export PROGRAM_WEB = $(EVERYDAY) $(WEB)
program: export PROGRAM_PICTURES = $(EVERYDAY) $(PICTURES)
program: export PROGRAM_SOUND = $(EVERYDAY) $(SOUND)
program: export PROGRAM_OUTPUT = $(if $(value OUTPUT),$(value OUTPUT),build/program)
program:
	@set -euo pipefail; set -f; \
	  die() { printf 'program: %s\n' "$$*" >&2; exit 1; }; \
	  canonical_path() { \
	    local path; path=$$(realpath "$$@" && printf '.') || return; path=$${path%$$'\n.'}; \
	    [[ "$$path" != *$$'\t'* && "$$path" != *$$'\n'* ]] || die 'paths containing tabs/newlines are unsupported'; \
	    printf '%s' "$$path"; \
	  }; \
	  root=$$(canonical_path -e .); \
	  for path in "$$PROGRAM_SOURCE" "$$PROGRAM_OUTPUT" "$$root"; do \
	    [[ "$$path" != *$$'\t'* && "$$path" != *$$'\n'* ]] || die 'paths containing tabs/newlines are unsupported'; \
	  done; \
	  [[ -n "$$PROGRAM_SOURCE" ]] || die 'use make program SOURCE=path [SUPPORT="linux ..."] [OUTPUT=build/program]'; \
	  [[ -f "$$PROGRAM_SOURCE" && -r "$$PROGRAM_SOURCE" ]] || die "source is not a readable file: $$PROGRAM_SOURCE"; \
	  source=$$(canonical_path -e -- "$$PROGRAM_SOURCE"); \
	  [[ ! -L "$$PROGRAM_OUTPUT" && ! -d "$$PROGRAM_OUTPUT" ]] || die 'output must not be a symlink or directory'; \
	  output=$$(canonical_path -m -- "$$PROGRAM_OUTPUT"); \
	  [[ "$$output" != "$$source" && ! "$$output" -ef "$$source" ]] || die 'output would replace the source'; \
	  git_dir=$$(git rev-parse --absolute-git-dir && printf '.'); git_dir=$${git_dir%$$'\n.'}; \
	  git_dir=$$(canonical_path -e -- "$$git_dir"); \
	  common_dir=$$(git rev-parse --git-common-dir && printf '.'); common_dir=$${common_dir%$$'\n.'}; \
	  common_dir=$$(canonical_path -e -- "$$common_dir"); \
	  for protected in "$$root/.git" "$$git_dir" "$$common_dir"; do \
	    [[ "$$output" != "$$protected" && "$$output" != "$$protected/"* ]] || die 'output would replace repository metadata'; \
	  done; \
	  [[ ! "$$output" -ef "$$root/bootstrap/seed/gen1.seed" ]] || die 'output would replace the seed'; \
	  if [[ "$$output" == "$$root/"* ]]; then \
	    relative=$${output#"$$root/"}; \
	    if git --literal-pathspecs ls-files --error-unmatch -- "$$relative" >/dev/null 2>&1; then die 'output would replace a tracked project file'; \
	    else status=$$?; [[ "$$status" -eq 1 ]] || die 'cannot establish tracked-file protection'; fi; \
	  fi; \
	  units=(); support=" $$PROGRAM_SUPPORT "; \
	  if [[ "$$PROGRAM_SUPPORT" == web ]]; then support=" $$PROGRAM_WEB "; fi; \
	  if [[ "$$PROGRAM_SUPPORT" == pictures ]]; then support=" $$PROGRAM_PICTURES "; fi; \
	  if [[ "$$PROGRAM_SUPPORT" == sound ]]; then support=" $$PROGRAM_SOUND "; fi; \
	  for alias in $${support/ everyday / $$PROGRAM_EVERYDAY }; do \
	    [[ "$$alias" =~ ^[a-zA-Z0-9_]+$$ && -f "$$root/lib/$$alias.herb" ]] || die "unknown support alias: $$alias"; \
	    units+=("$$root/lib/$$alias.herb"); \
	  done; \
	  units+=("$$source"); \
	  for unit in "$${units[@]}"; do \
	    [[ "$$unit" != *$$'\t'* && "$$unit" != *$$'\n'* ]] || die 'source paths containing tabs/newlines are unsupported'; \
	    [[ "$$output" != "$$unit" && ! "$$output" -ef "$$unit" ]] || die 'output would replace an input source'; \
	  done; \
	  mkdir -p -- "$$(dirname -- "$$output")"; \
	  work=$$(mktemp -d "$$(dirname -- "$$output")/.herbert-build.XXXXXXXX"); \
	  trap 'status=$$?; printf "program build evidence: %s\n" "$$work" >&2; exit "$$status"' EXIT; \
	  cp -- bootstrap/seed/gen1.seed "$$work/compiler"; \
	  want=$$(awk '{print $$1}' bootstrap/seed/gen1.seed.sha256); \
	  got=$$(sha256sum "$$work/compiler" | awk '{print $$1}'); \
	  [[ "$$got" == "$$want" ]] || die 'committed seed checksum mismatch'; \
	  printf '%s\n' "$$got" > "$$work/compiler.sha256"; \
	  chmod u+x "$$work/compiler"; \
	  : > "$$work/source.herb"; \
	  for unit in "$${units[@]}"; do \
	    printf '%s\n' "-- part: $$unit" >> "$$work/source.herb"; \
	    cat -- "$$unit" >> "$$work/source.herb"; \
	    [[ "$$(tail -c1 "$$work/source.herb" | od -An -tx1 | tr -d ' \n')" == 0a ]] || printf '\n' >> "$$work/source.herb"; \
	  done; \
	  if (cd "$$work" && ./compiler < source.herb > compiler.stdout 2> compiler.stderr); then status=0; else status=$$?; fi; \
	  printf '%s\n' "$$status" > "$$work/compiler.status"; \
	  if [[ "$$status" -ne 0 ]]; then \
	    cat "$$work/compiler.stderr" >&2; \
	    (( $${#units[@]} > 1 )) || printf 'No library was given with it. If this program uses one, add SUPPORT=everyday.\n' >&2; \
	    die "compiler exited with status $$status"; \
	  fi; \
	  printf '0\n' > "$$work/expected.stdout"; \
	  cmp -s "$$work/expected.stdout" "$$work/compiler.stdout" && [[ ! -s "$$work/compiler.stderr" ]] || die 'compiler success must have stdout 0+LF and empty stderr'; \
	  [[ -f "$$work/a.out" && "$$(head -c4 "$$work/a.out" | od -An -tx1 | tr -d ' \n')" == 7f454c46 ]] || die 'compiler did not publish an ELF image'; \
	  sha256sum "$$work/a.out" > "$$work/image.sha256"; \
	  cp -- "$$work/a.out" "$$work/publish"; chmod u+x "$$work/publish"; \
	  mv -T -- "$$work/publish" "$$output"; \
	  printf 'Built %s\n' "$$output"

# Native Linux desktop checkpoint. These .herb library units and the program are given
# as one source to the committed Herbert seed, and to nothing else. No host compiler,
# graphics library, runtime, or launcher is linked into the resulting executable.
DESKTOP_LIBS := lib/linux.herb lib/x11.herb lib/pixel_text.herb
first-steps_SOURCES := $(DESKTOP_LIBS) examples/first_steps.herb
maze_SOURCES := $(DESKTOP_LIBS) lib/grid_map.herb examples/maze.herb
notes_SOURCES := $(DESKTOP_LIBS) lib/x11_clipboard.herb lib/utf8.herb lib/unicode_tables.herb lib/unicode_grapheme.herb lib/unicode_display.herb lib/file_io.herb lib/text_buffer.herb lib/session_recovery.herb examples/notes.herb
rundown_SOURCES := $(DESKTOP_LIBS) lib/x11_clipboard.herb lib/utf8.herb lib/unicode_tables.herb lib/unicode_grapheme.herb lib/unicode_display.herb lib/text_buffer.herb lib/text.herb lib/clock.herb lib/file_io.herb examples/rundown/letters.herb examples/rundown/panes.herb examples/rundown/show.herb examples/rundown/keep.herb examples/rundown/sample.herb examples/rundown/desk.herb examples/rundown/rundown.herb
scope_SOURCES := $(DESKTOP_LIBS) lib/text.herb lib/net.herb lib/figures.herb examples/scope.herb
scope-helper_SOURCES := lib/linux.herb lib/text.herb lib/net.herb lib/figures.herb examples/scope_helper.herb
knock_SOURCES := lib/linux.herb lib/text.herb lib/net.herb examples/knock.herb
EVERYDAY_LIBS := $(EVERYDAY:%=lib/%.herb)
WEB_LIBS := $(EVERYDAY_LIBS) $(WEB:%=lib/%.herb)
PICTURES_LIBS := $(EVERYDAY_LIBS) $(PICTURES:%=lib/%.herb)
SOUND_LIBS := $(EVERYDAY_LIBS) $(SOUND:%=lib/%.herb)
$(foreach app,$(EVERYDAY_APPS),$(eval $(app)_SOURCES := $(EVERYDAY_LIBS) examples/$(app).herb))
$(foreach app,$(WEB_APPS),$(eval $(app)_SOURCES := $(WEB_LIBS) examples/$(app).herb))
$(foreach app,$(PICTURES_APPS),$(eval $(app)_SOURCES := $(PICTURES_LIBS) examples/$(app).herb))
$(foreach app,$(SOUND_APPS),$(eval $(app)_SOURCES := $(SOUND_LIBS) examples/$(app).herb))
player_SOURCES := $(EVERYDAY_LIBS) checks/player.herb
hands_SOURCES := lib/linux.herb lib/text.herb lib/x11.herb checks/hands.herb
stand-in_SOURCES := lib/linux.herb lib/x11.herb checks/stand_in.herb
SEED_LIBS := lib/linux.herb lib/text.herb lib/sha256.herb lib/folder.herb lib/child.herb
run_SOURCES := lib/linux.herb lib/text.herb checks/run.herb
reseed_SOURCES := $(SEED_LIBS) tools/reseed.herb
seeds_SOURCES := $(SEED_LIBS) checks/seeds.herb
seed-stand-in_SOURCES := lib/linux.herb lib/text.herb checks/seed_stand_in.herb
cli_SOURCES := lib/linux.herb lib/text.herb lib/folder.herb checks/cli.herb
herbert_SOURCES := $(EVERYDAY_LIBS) lib/folder.herb lib/child.herb tools/herbert.herb
command_SOURCES := $(EVERYDAY_LIBS) lib/folder.herb lib/child.herb lib/fault.herb checks/herbert.herb
learn_SOURCES := lib/linux.herb lib/text.herb lib/sha256.herb lib/files.herb lib/folder.herb lib/child.herb lib/stage.herb checks/learn.herb
helper_SOURCES := lib/linux.herb lib/text.herb lib/net.herb lib/figures.herb lib/fault.herb checks/helper.herb
syscalls_SOURCES := lib/linux.herb lib/text.herb lib/sha256.herb lib/files.herb lib/folder.herb lib/child.herb lib/net.herb checks/syscalls.herb
unicode-tables_SOURCES := lib/linux.herb lib/text.herb lib/sha256.herb lib/files.herb lib/utf8.herb lib/unicode_tables.herb lib/unicode_grapheme.herb lib/text_buffer.herb $(BUILD)/unicode-tables.herb
unicode_SOURCES := lib/linux.herb lib/text.herb lib/sha256.herb lib/files.herb lib/folder.herb lib/child.herb checks/unicode.herb
.PHONY: first-steps maze notes rundown scope scope-helper knock $(EVERYDAY_APPS) $(WEB_APPS) $(PICTURES_APPS) $(SOUND_APPS) hosted-apps
first-steps: $(BUILD)/first-steps
maze: $(BUILD)/maze
notes: $(BUILD)/notes
rundown: $(BUILD)/rundown
scope: $(BUILD)/scope
scope-helper: $(BUILD)/scope-helper
knock: $(BUILD)/knock
$(EVERYDAY_APPS) $(WEB_APPS) $(PICTURES_APPS) $(SOUND_APPS): %: $(BUILD)/%
hosted-apps: first-steps maze notes rundown scope scope-helper knock $(EVERYDAY_APPS) $(WEB_APPS) $(PICTURES_APPS) $(SOUND_APPS)

$(BUILD)/first-steps: $(first-steps_SOURCES)
$(BUILD)/maze: $(maze_SOURCES)
$(BUILD)/notes: $(notes_SOURCES)
$(BUILD)/rundown: $(rundown_SOURCES)
$(BUILD)/scope: $(scope_SOURCES)
$(BUILD)/scope-helper: $(scope-helper_SOURCES)
$(BUILD)/knock: $(knock_SOURCES)
$(EVERYDAY_APPS:%=$(BUILD)/%): $(BUILD)/%: $(EVERYDAY_LIBS) examples/%.herb
$(WEB_APPS:%=$(BUILD)/%): $(BUILD)/%: $(WEB_LIBS) examples/%.herb
$(PICTURES_APPS:%=$(BUILD)/%): $(BUILD)/%: $(PICTURES_LIBS) examples/%.herb
$(SOUND_APPS:%=$(BUILD)/%): $(BUILD)/%: $(SOUND_LIBS) examples/%.herb
$(BUILD)/player: $(player_SOURCES)
$(BUILD)/hands: $(hands_SOURCES)
$(BUILD)/stand-in: $(stand-in_SOURCES)
$(BUILD)/run: $(run_SOURCES)
$(BUILD)/reseed: $(reseed_SOURCES)
$(BUILD)/seeds: $(seeds_SOURCES)
$(BUILD)/seed-stand-in: $(seed-stand-in_SOURCES)
$(BUILD)/cli: $(cli_SOURCES)
$(BUILD)/helper: $(helper_SOURCES)
$(BUILD)/syscalls: $(syscalls_SOURCES)
# The main file needs a part name distinct from lib/unicode_tables.herb.
$(BUILD)/unicode-tables.herb: tools/unicode_tables.herb
	@mkdir -p $(BUILD)
	@cp $< $@
$(BUILD)/unicode-tables: $(unicode-tables_SOURCES)
$(BUILD)/unicode: $(unicode_SOURCES)
$(BUILD)/herbert: $(herbert_SOURCES)
$(BUILD)/command: $(command_SOURCES)
$(BUILD)/learn: $(learn_SOURCES)
$(BUILD)/scans: $(scans_SOURCES)
$(BUILD)/core-text: $(core-text_SOURCES)
$(SCANNER): $(scan_SOURCES)
$(BUILD)/first-steps $(BUILD)/maze $(BUILD)/notes $(BUILD)/rundown $(BUILD)/scope $(BUILD)/scope-helper $(BUILD)/knock $(EVERYDAY_APPS:%=$(BUILD)/%) $(WEB_APPS:%=$(BUILD)/%) $(PICTURES_APPS:%=$(BUILD)/%) $(SOUND_APPS:%=$(BUILD)/%) $(BUILD)/player $(BUILD)/hands $(BUILD)/stand-in $(BUILD)/run $(BUILD)/reseed $(BUILD)/seeds $(BUILD)/seed-stand-in $(BUILD)/cli $(BUILD)/helper $(BUILD)/syscalls $(BUILD)/unicode-tables $(BUILD)/unicode $(BUILD)/herbert $(BUILD)/command $(BUILD)/learn $(BUILD)/scans $(BUILD)/core-text $(SCANNER): bootstrap/seed/gen1.seed bootstrap/seed/gen1.seed.sha256
	@cd bootstrap/seed && sha256sum -c gen1.seed.sha256
	@set -eu; \
	  mkdir -p $@-work; \
	  $(call parted,$($(notdir $@)_SOURCES)) > $@-work/source.herb; \
	  cp bootstrap/seed/gen1.seed $@-work/compiler; \
	  chmod u+x $@-work/compiler; \
	  (cd $@-work && ./compiler < source.herb > compiler.stdout 2> compiler.stderr) || { cat $@-work/compiler.stderr >&2; exit 1; }; \
	  printf '0\n' > $@-work/expected.stdout; \
	  cmp $@-work/expected.stdout $@-work/compiler.stdout; \
	  test ! -s $@-work/compiler.stderr; \
	  chmod u+x $@-work/a.out; \
	  mv $@-work/a.out $@

# One authoring location per stage; the tracked assembled file is what the
# seed maker, make answers and make cli compile as the compiler's source.
COMPILER_SOURCES := stack/compiler/frontend_vm.herb \
                    stack/compiler/names.herb \
                    stack/compiler/types_and_inference.herb \
                    stack/compiler/core.herb \
                    stack/compiler/core_text.herb \
                    stack/compiler/metadata.herb \
                    stack/compiler/hosted_emitter.herb \
                    stack/compiler/heap_text.herb \
                    stack/compiler/decimals.herb \
                    stack/compiler/routes.herb \
                    stack/compiler/explain.herb \
                    stack/compiler/driver.herb
.PHONY: compiler-source compiler-source-check compiler-source-membership
compiler-source-membership:
	@set -eu; \
	  work=$$(mktemp -d "$${TMPDIR:-/tmp}/herbert-source-check.XXXXXXXX"); \
	  printf '%s\n' $(COMPILER_SOURCES) | LC_ALL=C sort > "$$work/declared"; \
	  if ! find stack/compiler \( -name '*.herb' -o -type l \) > "$$work/present.raw"; then \
	    printf 'Cannot list compiler stages; evidence retained: %s\n' "$$work" >&2; exit 1; \
	  fi; \
	  LC_ALL=C sort "$$work/present.raw" > "$$work/present"; \
	  if ! cmp -s "$$work/declared" "$$work/present"; then \
	    printf 'Compiler stage membership differs (missing, duplicate or unlisted unit); inspect: %s\n' "$$work" >&2; exit 1; \
	  fi; \
	  for unit in $(COMPILER_SOURCES); do \
	    if test ! -f "$$unit" || test -L "$$unit"; then \
	      printf 'Compiler stage must be a regular non-symlink file: %s; evidence: %s\n' "$$unit" "$$work" >&2; exit 1; \
	    fi; \
	  done; \
	  rm -- "$$work/declared" "$$work/present" "$$work/present.raw"; rmdir "$$work"

compiler-source-check: compiler-source-membership $(BUILD)/core-text
	@$(BUILD)/core-text < stack/core.herb > $(BUILD)/core_text.herb
	@cmp $(BUILD)/core_text.herb stack/compiler/core_text.herb || { echo "stack/compiler/core_text.herb is not what stack/core.herb makes: run make compiler-source" >&2; exit 1; }
	@cat stack/heap.herb stack/heap_pace.herb | $(BUILD)/core-text > $(BUILD)/heap_text.herb
	@cmp $(BUILD)/heap_text.herb stack/compiler/heap_text.herb || { echo "stack/compiler/heap_text.herb is not what stack/heap.herb and stack/heap_pace.herb make: run make compiler-source" >&2; exit 1; }
	@set -eu; \
	  combined=$$(mktemp "$${TMPDIR:-/tmp}/herbert-source-check.XXXXXXXX"); \
	  if ! cat $(COMPILER_SOURCES) > "$$combined"; then \
	    printf 'Cannot compose compiler source; candidate retained: %s\n' "$$combined" >&2; exit 1; \
	  fi; \
	  if ! cmp -s "$$combined" stack/native_compile_fragment.herb; then \
	    printf 'Compiler composition differs. Inspect stage AND assembled edits before make compiler-source; it retains the previous assembled file. Candidate: %s\n' "$$combined" >&2; exit 1; \
	  fi; \
	  rm -- "$$combined"; \
	  printf 'PASS: compiler source composition is byte-exact\n'

compiler-source: compiler-source-membership $(BUILD)/core-text
	@$(BUILD)/core-text < stack/core.herb > $(BUILD)/core_text.herb
	@cp $(BUILD)/core_text.herb stack/compiler/core_text.herb
	@cat stack/heap.herb stack/heap_pace.herb | $(BUILD)/core-text > $(BUILD)/heap_text.herb
	@cp $(BUILD)/heap_text.herb stack/compiler/heap_text.herb
	@set -eu; \
	  work=$$(mktemp -d stack/.compiler-source.XXXXXXXX); \
	  printf 'Compiler assembly work/evidence: %s\n' "$$work"; \
	  cat $(COMPILER_SOURCES) > "$$work/source.herb"; \
	  if cmp -s "$$work/source.herb" stack/native_compile_fragment.herb; then \
	    rm -- "$$work/source.herb"; rmdir "$$work"; \
	    printf 'Compiler source already current.\n'; exit 0; \
	  fi; \
	  previous=0; \
	  if test -f stack/native_compile_fragment.herb; then \
	    cp -p -- stack/native_compile_fragment.herb "$$work/previous.herb"; previous=1; \
	  fi; \
	  chmod 644 "$$work/source.herb"; \
	  mv -T -- "$$work/source.herb" stack/native_compile_fragment.herb; \
	  if test "$$previous" -eq 1; then \
	    printf 'Assembled compiler; previous source retained in %s.\n' "$$work"; \
	  else printf 'Assembled new compiler source; no previous file existed.\n'; fi; \
	  printf 'Qualify and reseed after substantive changes.\n'

# reseed: make the seed again after the compiler's source changed. The seed maker
# is the Herbert program tools/reseed.herb, built like the check runner by the
# committed seed. It has that seed build the new compiler, requires the new
# compiler to rebuild itself byte for byte and to give its answer to every case
# of make answers outside checks/rebuild.cases (whose one case, building the
# committed seed, a new compiler cannot pass), and only then replaces the seed
# and its checksum.
# bootstrap/seed/README.md says when to run it; make verify-local follows it.
reseed: compiler-source-check $(BUILD)/reseed $(BUILD)/run
	@$(BUILD)/reseed "$(CURDIR)" "$(CURDIR)/$(BUILD)/run" "$${TMPDIR:-/tmp}" $(addprefix $(CURDIR)/,$(filter-out checks/rebuild.cases,$(ANSWERS)))

# Every check but make stress, all written in Herbert; VERIFYING.md says what each holds.
verify-local: check answers stress-part cli command learn hands seeds helper syscalls unicode player

clean:
	rm -rf $(BUILD)
