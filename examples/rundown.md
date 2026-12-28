# Rundown

A broadcast news rundown for one person at one computer, in the line of ENPS and iNEWS, written in Herbert.
No server, no logins, nothing to set up.

**Start it** on an X11 or XWayland desktop. From the top of this checkout, run
`./build/forge rundown && ./build/rundown`. With the Herbert command installed, you can also run
`herbert build examples/rundown/rundown.herb` and then `./rundown`. The first time
it makes `Rundowns/Practice Show at Six.txt` in your home and opens that made-up half hour to try things on.
After that it opens the show you worked on last. F1 shows every key, and the line at the foot says what the keys do where you are.

**The screen.** On top, never out of sight: the show, its totals, OVER or UNDER as a red or green block, the clock.
Under that the whole show as one coloured line. Then the grid, and below it the script of the chosen row, its read
time, and what to float to get off on time. An amber ring is a row that is not written yet; NOT WRITTEN on top counts
them. F3 puts the whole show on the screen at once. EST is the length you type, READ what the script works out to, in
amber when the two are five seconds apart; ACTUAL is what it ran on the air (ENPS calls READ "Actual"). FRONT is when a
row will start as things stand, BACK when it must.

**Resize the window** by dragging an edge or corner, or maximize it. It opens at 1760 × 960, smaller if needed
to fit the screen. You can go down to 820 × 500. All the grid columns stay available. The script wraps to fit
without adding line breaks to the file. Drag the bar between the grid and script to give either more room.

In a small window the letters may shrink, then return to your chosen size as you enlarge it. The menus still
have the commands when the shortcut buttons disappear. The float suggestions stay beside the script.
Widen the window for the reading speed controls and the larger READ and EST figures. Resizing ends a drag
and closes an open menu. You can keep typing in the same cell or script.

**Try this first.**
1. Ctrl+N, type `bridge toll vosot mara 45`, Enter. A row is one line, and Enter opens the next; an empty line ends.
   `break 2:30` is a break. In a new show (Ctrl+Shift+N) just type: the cursor stands on its first empty row.
2. Type a number on any row: that is its length. `45` is :45, `130` is 2:10, `1:30` is 1:30. + and - are five seconds.
3. Enter goes into the script, Esc comes back. A cue in [brackets] is not read, and `[SOT :12]` counts twelve seconds;
   so does `[SOT IN 4:12 OUT 4:24]`.
4. F4 floats a row. Ctrl+click chooses several, Ctrl+G the whole story. When the show is over, the lower right offers what to float and
   what that leaves: one click. When a tag alone does it, the tag stands first and its package stays in the show.
   Type a time in a break's BACK cell and the break must hit it. Here `610` means 6:10. Each block then says
   HEAVY or LIGHT, and the offers are for the first one that is heavy.
5. Shift+F5 rehearses at any hour, the clock at ten seconds to air. Space takes each row, Shift+Space takes a wrong
   Space back, and the times of a rehearsal are not kept. F5 is the real thing. The rundown stays where you are at work
   while the show runs; Esc goes to the row that is on.

**Your work.** Nothing asks to be saved. Every key is kept at once, and each show is one plain text file in
`~/Rundowns` that Notes can open and change. `Earlier copies` there holds each show as it was before you sat down to
it, as it was here when another program wrote over it, and the script of every row you deleted; `As aired` holds the
page of each show as it ran. If the disk is full or the folder refuses, a red bar on top says so, and what of your words
is safe.

**What it does not do.** No prompter, no printing (Show > Write a sheet to print makes a text page), no wires, no
second user. Try copying and pasting with the other programs on your desktop.
