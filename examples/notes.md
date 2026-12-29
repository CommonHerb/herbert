# Herbert Notes

A small plain-text editor written in Herbert. It uses our Linux/X11 support
and bitmap lettering, with Linux and the desktop providing the host services.
The resulting program links no foreign language runtime or graphics library.

```sh
./build/forge notes
./build/notes ~/my-notes.txt
./build/notes ~/ideas.txt ~/shopping.txt ~/today.txt
```

Keep notes outside a code checkout. Notes writes recovery and rescue
copies beside each document (see Session recovery below).

## Working with tabs

Without a path Notes opens `notes.txt` in the current directory. Give it
several paths to open them together, with the first one in front. A missing
file starts empty and is created only when you save. If Notes cannot open
a path at launch, it stops before opening the window and leaves every file
unchanged.

- **Ctrl+O** opens a path field at the top. Type a file name after the folder
  or edit the path, then press **Enter**. Notes opens a new tab or switches
  to the one already open, even if you have unsaved edits. A refused path
  stays in the field for correction. **Escape** cancels.
- **Ctrl+N** starts an untitled tab. **Ctrl+S** asks for a new file name
  the first time. Choose a name that is free both on disk and in this window.
  Until then the tab uses the folder it started in for recovery and rescue
  copies. Saving in a different folder leaves any earlier copy in place.
- **Ctrl+Tab** goes to the next tab and **Ctrl+Shift+Tab** to the previous
  one, wrapping at either end. With two or more tabs you can also **click
  a tab** at the top. The underline marks the active tab and a `*` marks
  unsaved edits. Click the arrows to reach tabs beyond the strip.
- **Ctrl+S** saves the active tab. **Ctrl+W** closes it. Closing the last
  tab closes the window. **Ctrl+Q** or the window close button checks all
  tabs for unsaved changes, asking about each unsaved tab in turn.

Each tab keeps its own cursor, selection, scroll position, undo and redo
history, last search, file permissions and recovery copy. A switch closes
the current input field. The clipboard works across tabs. Each window
holds up to 16 tabs to bound the memory reserved for text and history.

The Open and Save as fields start in the current document's folder. Relative
paths start from the directory where you launched Notes. If the folder name
cannot be displayed as UTF-8 the field starts empty. Backspace removes one
whole character. Ctrl+V and Ctrl+Shift+U work here too.

## Text and editing

An existing file must contain
at most 4,194,304 bytes (4 MiB) of valid UTF-8, TAB, and either LF or CRLF newlines.
The original UTF-8 bytes and newline style are preserved when saving, making
rescue copies and checkpointing recovery. Enter inserts a newline in that same
style. A file without newlines (including an empty document) uses LF. No trailing
newline is added and text is never normalized or silently replaced.
Malformed UTF-8, C0/DEL/C1 controls (except TAB and supported newlines), mixed
LF/CRLF endings, bare CR and larger files are refused before editing unchanged.

Notes draws its own bitmap letters. It can display **Łódź, Český, Ștefan,
Αθήνα, Київ and Љубљана**, along with currency, editorial and mathematical
signs such as € ‰ † ≈ ∞ → ✓. Box-drawing lines meet across cells. Supported
combining accents look the same as their precomposed forms. For example, a
`c` followed by a caron looks like `č`. The original bytes still matter for Find.

A cluster that Notes cannot draw, such as a Chinese character, an Arabic
letter, an emoji or an unsupported combination of accents, takes one boxed
marker. Its bytes remain intact. The footer shows `Boxed glyphs unavailable`
when such a cluster is visible, or just `Boxed` in a narrow window.
See the [full list of bitmap letters and marks](../docs/UNICODE.md#bitmap-letters).

Direct Latin-1 and Unicode keysyms from the first two desktop keymap columns
insert their characters. **Ctrl+Shift+U**, up to six hexadecimal digits, then
**Enter or Space** inserts a Unicode scalar (for example `141` for Ł, `3a9` for Ω,
`416` for Ж or `2014` for an em dash). Backspace removes a hex digit. Escape cancels without editing.
This also works while searching. Compose/IME and full XKB layouts are not
implemented.

Type to insert text. Left/Right move across whole grapheme clusters; Up/Down move one screen row
(see Word wrap below); Home/End move within a screen row;
Ctrl+Home/End move to the beginning/end of the document.
**Ctrl+G goes to a line:** type its number, then Enter (0 means the
first line; a number past the last line goes to the end of the text; Escape
cancels). The view scrolls up and down to follow the cursor,
never past where Ctrl+End stops (the last row at the bottom).
**The scroll wheel** moves the view three screen rows a notch. Shift+wheel
does the same. Nothing scrolls sideways.

**The scroll bar** appears on the right when the text takes more than one
screen. The size of its handle shows how much of the text fits, counting
wrapped rows. The handle stays at least 24 pixels tall so you can grab it.
Drag it up or down, or click above or below it to jump to that part of the
document. Release the button to stop dragging.

Both ways of scrolling leave the cursor and selection in place, even when
they go out of view. The last stop is the same as Ctrl+End. Switching
tabs preserves this view. The next editing or movement key brings the
cursor back into view. A click in the text lands on the row you see
and the view follows the cursor again.

The Tab key advances to the next four-column stop. Backspace/Delete remove a whole grapheme cluster, so accents and joined emoji
are not split into broken fragments.
**Ctrl+Z undoes; Ctrl+Y or Ctrl+Shift+Z redoes.** History retains up to 256 edits and 8,388,608 bytes of inserted/deleted text in
fixed storage, enough for one replace of a whole document. Large edits can evict older complete history records sooner;
a replace is kept or evicted whole. Navigation is not an edit. A new edit after
undo drops the redo branch; the oldest edits fall off the bounded history.
History remains available after saving. Undo/redo conservatively marks the
document unsaved, even when it returns to the saved bytes.

**Word wrap.** The window opens at 900 by 600 pixels (70 columns by 21 rows).
You can make it larger or shrink it to 600 by 360. Word wrap is always on
and adjusts as you resize. Page Up and Page Down move one page, the number
of visible rows minus one (20 screen rows at the default height).

A line wider than the window goes on over further screen rows. It breaks
after the last space or tab that fits, keeping that blank at the end of the
row. A word wider than the window breaks after the last character that fits,
never inside a character's accents or a joined emoji. A space that starts at
the right edge, or a tab whose stop lies
past it, hangs past the edge, drawn as nothing, and the row then ends: typing a
space after a word that fills a row
moves the cursor on to the next row instead of pulling the word down, and a line
that ends with such a blank gets an empty last row for the cursor. Wrapping is
only how the text is shown: the file's bytes, saving, undo, recovery copies and
line numbers are unchanged. Where a line wraps, the cursor shows at the start of
the lower row. Up and Down move one screen row and keep the column the cursor
had when they began; Home goes to the start of the screen row, and End to its
last place: the end of the line on a line's last row, otherwise just before the
row's last character (its trailing blank, or the last letter of a word broken at
the edge), so typing after End adds to the row's last word. A tab on a wrapped
row's later rows runs to the next four-column stop counted from that row's start.
The footer's Line and Column are the file's. Column counts from the start of the
line, tabs to the line's own four-column stops, so on a wrapped line's later rows
it is not the cursor's place on the screen, and a tab there can sit at another
stop on the screen than its Column says.

**Selecting.** Shift with a movement key (arrows, Home/End, Page Up/Down,
Ctrl+Home/End) selects from where the selection started, and Ctrl+A selects
everything. The selection is highlighted. A movement key without Shift drops it,
Left and Right first going to its start or end, and the first Escape drops it
without closing Notes. Typing, Enter, Tab, Unicode entry and Ctrl+V replace the
selection; Backspace and Delete remove it. **Ctrl+X cuts, Ctrl+C copies and Ctrl+V
pastes**; a cut, a paste or a typed replacement is one undo step.

**The mouse.** A single left click in the text places the cursor at the nearest
character boundary on the screen row clicked. Drag to select, or Shift+click
to extend the selection. A single click below the last row goes to the end
of the text.

**Double-click** to select a word. Letters A–Z and a–z, digits, `_` and
non-ASCII characters other than white space run together as a word. A space
or tab selects the whole run of spaces and tabs. Other marks, like a comma,
select just one character. Accents and joined emoji stay with their character.
Beyond the end of a line you get its last word, run of blanks or mark.
An empty line gives no selection. Hold the second click and drag to extend
the selection in whole units, in either direction.

**Triple-click** to select a whole line, including all its wrapped rows and
the newline at its end if it has one. Hold the third click and drag to
select whole lines. A fourth click starts over as a single click. Each
press must be within 400 milliseconds and six pixels horizontally and
vertically of the previous one, without Shift.

When selecting text, hold the pointer above or below the text to keep
extending the selection past the screen. It scrolls one screen row
every 50 ms while the button is held. Dragging to the side reaches the start or the last place of the
row. Resizing or hiding the window, or opening Open, Find, Go to line, Unicode entry or the close prompt, ends a
drag, including a scroll bar drag. You can scroll while Find is open.
Other prompts ignore clicks in the document and the wheel. A close
confirmation also blocks switching tabs. The wheel waits until you let go
of a drag. Keys, clicks and wheel notches are handled in order.

**The clipboard is the desktop's.** Ctrl+C and Ctrl+X offer the selection to other
applications, with LF newlines, and Ctrl+V pastes from whichever application
copied last. Pasted text follows the rules for opening a file: valid UTF-8, TAB
and LF or CRLF newlines in any mix, each newline then following the document's
own style when saved. Text with other control characters, a bare CR or invalid
UTF-8 is refused whole, as is text over 65,504 bytes or more than the document
has room for. A copy or cut of more than 65,536 bytes is refused, and the
selection stays. If no application offers text, or the one that does fails to
answer within two seconds, the footer says so and nothing changes; an answer
that comes later is not taken for the next paste. Before pasting its own copy,
Notes asks the X server whether that copy still holds the clipboard. If the
server has not answered within two seconds, the paste asks the clipboard's
owner as any paste does: if Notes' copy has lost the clipboard, the real
owner's text is pasted when it answers, and if no answer comes within the next
two seconds, as when Notes still holds the clipboard and cannot answer itself
while it waits, the footer says the owner did not answer in time. While a paste
waits, for the server or for the owner, Notes' input queue filling (256 waiting
key presses) ends the wait at once: nothing is pasted, whether or not the owner
has answered, and the footer says the owner did not answer in time. Nothing
typed is lost. As with any
X11 application, copied text stays available while Notes is running; whether it
outlives Notes depends on the desktop. Ctrl+V also pastes into the Open and Find
fields when the text is one line without tabs that fits; one trailing newline
is dropped, and other text is refused whole.

## Finding text

Press **Ctrl+F** and type in the Find bar at the bottom. Notes selects
the first match at or after the cursor as you type. The footer shows
your position, for example `Match 2 of 5`, or `Not found`.

- **Enter** or **F3** selects the next match. **Shift+Enter** or
  **Shift+F3** selects the previous one. Both directions wrap around.
- **Escape** closes Find and leaves the match selected. You can now
  copy it, type to replace it, or press Escape again to drop the selection.
  Clicking in the document also returns to editing at the point you click.
- **F3** and **Shift+F3** still work after you close Find. With no previous
  search in this tab, F3 opens Find.

Find accepts up to 64 UTF-8 bytes on one line. It counts overlapping
matches, so searching for `aa` in `aaa` finds two. Spelling, case and
the exact bytes matter. Matches must start and end on whole character
boundaries, including combining accents and joined emoji. Searching
leaves the text and undo history unchanged.

## Saving and closing

With no selection or prompt, Escape asks to quit the window like Ctrl+Q.
For each tab with unsaved changes, Notes shows the file and asks before
closing. **Y** closes just that tab without saving. When quitting, Notes
then shows the next unsaved tab. **Escape** cancels the remaining close
requests. **Ctrl+S** saves the current document and returns to editing.
If the save fails, the question stays open. On an untitled tab Ctrl+S
takes you to the Save as field, where you can choose a name or cancel.
**Ctrl+Shift+S** makes a rescue copy and leaves the choice to you.

Notes keeps a confirmed recovery copy. If recovery is incomplete, the
prompt warns that edits will be discarded. If a save of an unedited
document was unconfirmed, the prompt says so and warns that no recovery
copy exists. Holding a close key cannot confirm discard.

**A read-only file is not saved over.** A file whose owner write permission is
off (0444, 0400 or 0464, say) shows `read-only` beside Saved/UNSAVED in the
status line. Ctrl+S on it writes nothing and says so in the footer. While
`read-only` shows, the sentence shown after an edit, the close prompt and the
line below it (from the moment the prompt opens) name Ctrl+Shift+S, which still
saves a copy beside it. The usual list of keys on the bottom line still lists
Ctrl+S, which refuses to overwrite a read-only file.
There is no key to override this: to overwrite the file, make it writable and
press Ctrl+S again. A new file, not yet on disk, is never read-only.

Each Ctrl+S reads the file's status again (with one exception, below):
`read-only` follows the permission the file had when it opened until the next
Ctrl+S, and after that the one the last Ctrl+S found, also when that Ctrl+S
found something else wrong with the file (a second hard link, another owner, a
symbolic link, a folder or another kind of file put at its name); a Ctrl+S that
finds the file gone, or cannot read its status at all (its folder cannot be
searched, an input/output error), leaves the mark as it was. A Ctrl+S that finds
something wrong other than a change by another program (the file gone, a second
hard link, another owner, something other than an ordinary file at its name, a
status it could not read) writes nothing and gives that refusal's own sentence
(below), whether or not `read-only` shows. Otherwise, when the mark, as that
Ctrl+S leaves it, shows `read-only`, Ctrl+S refuses as read-only. A file made
read-only while it is open is refused at the next Ctrl+S like one that opened
read-only, and a save after a change of permission keeps the new permission. A
permission changed and changed back counts as a change by another program
(below), at every Ctrl+S until the file is given a different permission (which
is then taken, as above): Notes cannot tell it from another program's edit that
kept the file's size and put its modification time back, so it refuses both,
with the sentence that names permissions (or, while `read-only` shows, as
read-only). So does a permission changed together with the file's size,
modification time, group or identity on disk (another file put at its name),
again as read-only when the permission it found is read-only; a file given a
second hard link or another owner is refused as such files always are (below),
read-only or not.

The limit: another program's edit that keeps the file's size and modification
time and comes with a permission change is not seen. If another program rewrites
the file in place at the same size and puts its modification time back, or
changes only its extended attributes, and the permission changes too (before or
after that edit), the next Ctrl+S takes the new permission: if the owner may
write, that Ctrl+S saves over the other program's work; if not, it refuses as
read-only, and the first Ctrl+S after the file is made writable saves over it.

The exception: when a save was written but the check of the file just written
failed (the footer says "Written; sync/verification failed"; a failed sync alone
is not this case), the next Ctrl+S first checks the file against what that save
wrote and does not read the permission again. A permission changed meanwhile is
then refused as a change by another program, without `read-only`, at every
Ctrl+S until the file has the permission that save gave it again; then Ctrl+S
confirms that save and saves.

**A refused save says why** when the reason is one you can act on: another
program changed the file (or its permissions, as above) since it was opened,
there is no permission to write in its folder (or the file belongs to another
account), or the file was deleted or moved. While `read-only` shows (as that
Ctrl+S leaves the mark), a file deleted or moved, one that belongs to another
account and one whose folder cannot be searched are still said so; a change by
another program, and a folder that can be searched but not written in, are
refused as read-only instead (above). A new file whose folder was removed before
its first save keeps the general sentence and its error number, since it was
never on disk. A rescue refused for want of permission in the folder says so
too. Any other failure keeps the general sentence and its error number, a Ctrl+S
that could not read the file's status for a reason other than permission
included (an input/output error gives 5); none of these refusals replaces the
file. While the close prompt is pending, a refused save or rescue gives its
reason (in short; the general rescue failure's sentence is short already) and
keeps the instruction of the prompt that is up in that prompt's own words
(recovery kept, recovery incomplete so Y discards edits, or a save unconfirmed
with no recovery copy); the line below says the same, then what Ctrl+S does, or
on a read-only file that Ctrl+Shift+S saves a copy. Y and Escape work as before.

**Ctrl+Shift+S saves a rescue copy** in the same directory, named
`herbert-rescue-<process>-<number>.txt`. The footer shows the exact resulting
basename. This works even when another program changed the original and normal
save refuses to overwrite it. Existing rescue files are never overwritten.
The original document stays open with its dirty/conflict state unchanged;
the rescue does not silently switch which file Ctrl+S targets. After a confirmed
rescue, you can close the original, explicitly discard its in-memory edits, and
open the named rescue file. The command also works from the dirty-close prompt. A published rescue leaves
Find and cancels pending hexadecimal entry so its sibling filename is visible;
the last search query remains available with F3.
A rescue is private (0600) and uses the same write/sync/atomic-publication steps.
Failure before publication leaves no rescue file and retains your edits; a
directory-sync failure is reported as a published but unconfirmed copy.

The footer shows cursor position, on-disk byte count, LF/CRLF style, unsaved
state, read-only and save errors. CRLF counts as two on-disk bytes, so inserting a newline
requires two free bytes in a CRLF document.
Text, serialization, grapheme boundaries and history use bounded buffers,
allocated when a tab opens and reused through edits and saves. At capacity,
insertion stops with a message. Deletion and saving remain available.

Saving writes a new, exclusively created temporary file in the same directory,
syncs its contents and permissions, closes it, then atomically renames it over
the explicitly opened filename and syncs the directory. Pre-publication failure
leaves the previous file intact and retains your edits. A failure after rename
is reported separately as written but not durably confirmed. A missing target
is published with Linux's no-replace rename, so a file created by someone else
while you edit is not overwritten. Ordinary detected external edits are refused.
A change of the file's permission alone, made while it is open, is not an edit:
the next Ctrl+S takes it as it is, together with any change the file's status
does not show; a permission changed and changed back, and one changed after a
save whose check failed, are refused instead (see read-only files above).

Final symlinks, directories, devices, FIFOs, multiply hardlinked files and files
owned by another account are refused. Existing ordinary permission bits, as
they are at the save, are preserved; a new file is private (0600). ACLs, extended attributes, ownership,
special permission bits and hardlink identity are not preserved by replacement.
Use this editor for ordinary notes that do not depend on that metadata.
Parent-directory symlinks are resolved once when opened; subsequent operations
use that opened directory. There is no multi-editor lock: another writer can
race the final conflict check and rename. A crash can leave an owned
`.herbert-save-*.tmp` file beside the document.

Current limits include gaps in font and keyboard coverage. There is
no compose/IME, primary selection (middle-click paste), drag-and-drop,
general save-as dialog or file browser. Two windows on one file do not
know of each other, and nothing locks the file. When one saves, the other's next
Ctrl+S is refused, saying another program changed the file (or, for a file new in
both, the general sentence and 17), and its Ctrl+Shift+S still saves a copy of its
edits beside the file. The header shows the start of the path and the Open
field shows its end. At the default width each shows up to 130 characters.
Widen the window to see more of a path, a message or the list of shortcuts.
Notes always uses the full path for file
operations. Each edit moves the text after the cursor in one block and
re-marks the character boundaries of the edited lines. Each batch of edits
writes the whole recovery copy and counts the screen rows again for the
scroll bar. Counting also happens on opening a file and when the number of
columns changes. This can take a moment on a large file. Notes remembers
the start of every 128th screen row so dragging and blinking need no recount.
The first move to the far end of a 4 MiB line walks its screen rows once
(about 60 ms); later moves and drawing start from rows Notes remembers, for four
lines at a time, and a long line keeps its rows while short lines come and go
around it. An edit in a long line makes the next move past the edit walk from
the rows before it again. Changing the Find text counts matches across
the document, which can take a moment in a large file. Repeating a search
from a match only scans as far as the next one. The bitmap letters have no descenders, so g, p, q
and y sit on the baseline. There is no desktop launcher or install step; start
Notes from a terminal.

## Session recovery

At the first edit in each tab, Notes creates a private sibling directory
named `.herbert-notes-<process>-<number>` (0700). The window shows its
relative path. Notes writes `recovery.txt` (0600) there **before displaying
the edited frame** or switching away from the tab. Each write uses a new
exclusive temporary file, file sync, atomic publication and directory sync.
The directory holding the session is also synced after the first checkpoint.
Existing session names are skipped, never reused. Editing allocates no new
history, search, or recovery buffers.

After an editor crash or display failure, open that snapshot explicitly:

```sh
./build/notes /path/to/.herbert-notes-12345-1/recovery.txt
```

It opens as a **separate document**. Saving it never automatically restores or
overwrites the original, which may have changed elsewhere. Compare the two and
choose what to keep. A newly edited recovery document gets its own session copy.

**Copies remain after successful save, normal exit, and deliberate discard.**
Remove the named session directory yourself when you no longer need it. There
is no cleanup timer or automatic deletion. Each edited session retains one
snapshot of at most 4 MiB; interrupted saves can also leave a temporary file.
These private files contain your text and continue to use disk space until you
remove them. Tabs you never edit create no copy.

**Opening a file beside earlier copies says so.** When a file opens, at launch or
with Ctrl+O, Notes looks in its folder for `.herbert-notes-*` session folders (a
symbolic link or a plain file with such a name is not counted). If there are none,
the line under the path is as before. If there are some, that line says how many
and names the newest, by when it was last written, as the path to open
(`.herbert-notes-12345-1/recovery.txt`); at the first edit the recovery line takes
its place as before. Only that newest folder's `recovery.txt` is read, once and at
most 4 MiB, and when its bytes differ from the file just opened (a file not yet
on disk counts as empty) the line is amber, still says how many, and says that the
newest differs from this file: `Recovery copies beside this file (2). The newest
differs from this file. Open .herbert-notes-12345-1/recovery.txt`. A session
folder does not record which file it was for, so the copy of another file in the
same folder, this window's own included, counts too and, when it is the newest, is
the one compared. An older copy is never read, so one that differs is only
counted. A copy that cannot be read (no permission, over 4 MiB) is counted but not
called different, and a folder name too long for the line is cut at the line's
end.

A failed checkpoint leaves an amber recovery warning in the window; editing,
normal save and manual rescue remain available. A new edit or Ctrl+S retries. If directory creation succeeded but opening or
validating it failed, retries reuse that same candidate; they do not create
a fresh empty directory on every edit. A restrictive umask or filesystem that
cannot supply a private 0700 directory causes a visible recovery refusal.
Pre-publication failure retains the previous snapshot. A sync failure after
publication is explicitly uncertain. Do not rely on recovery while that warning
is present. External changes to the session file are refused using the same
conflict checks as ordinary saves. Directory operations use held descriptors;
renaming a containing directory can therefore leave the displayed path stale.
There is no protection against a malicious writer running as your own account.

Recovery covers completed, acknowledged input batches, not keystrokes still in
flight when a process dies. Close commands also attempt any pending checkpoint before confirmation or
exit. Synchronous checkpoint writes are bounded to 4 MiB, but the host
filesystem's sync latency is not bounded; slow storage can delay input/display.
This is session recovery, not a replacement for explicitly saving a document.
Idle Notes waits for input, expose, or the next 500 ms cursor blink instead of
presenting the window at 60 Hz.

New documents, rescue copies, and the first recovery checkpoint require Linux
no-replace rename support from the filesystem. If it is unavailable, publication fails without overwriting
an existing name; the editor retains the text and reports the failure.
