# Chat

Leave one Linux computer running Chat. Open its page to send a note, a link or a few lines of code to
your other computers. A MacBook or iPhone needs only a browser. Linux can use the page or the terminal.
The page uses no scripts and loads everything from the computer running Chat.

## Try it on one computer

From the Herbert folder on an x86-64 Linux computer, run

```sh
./build/forge chat
./build/chat serve 127.0.0.1:8090 ~/desk-chat.json
```

Leave that terminal open. On **that same computer**, open `http://127.0.0.1:8090/` in a browser.
Change **From** to your name, type a message and press **Send**. The newest message is first, with
the date and time on the computer running the room. **Refresh** gets new messages. Reloading the page
after a send is safe.

Bookmark the page after sending. The address ends in something like `/?from=Ben`, so the next time you
open that bookmark your name is filled in. You can use a different bookmark on each device.

Press **Ctrl-C** in the first terminal to stop Chat. Use the same command and file to pick up where
you left off.

## Let the other computers in

Use a home network you trust. **HTTP carries the messages, room key and browser cookie in plain text.**
Someone on the way can read or change them. Use a key just for this room. A key typed on a command line
can also show up in command history and the list of running programs. Keep passwords and private
documents out of the room. Do not forward the port through your router.

1. On the Linux computer that will host the room, find its IPv4 address in the settings for the
   connected Wi-Fi or wired network. Suppose gulpin has `192.168.1.20`.
2. Stop the trial room with **Ctrl-C**. In the following command, replace the example address with
   gulpin’s address and `your-room-word` with a word of your own.

   ```sh
   ./build/chat serve 192.168.1.20:8090 ~/desk-chat.json --name gulpin --key your-room-word
   ```

3. On the same network, open `http://192.168.1.20:8090/` on your phone or MacBook, using the same
   address as in step 2. Enter the key and press **Join**. A browser cookie keeps you in until the
   cookie is cleared or Chat restarts. The key stays out of the address and the history file.

If the page does not open, check that the server is still running, both devices are on the same
network, and the firewall allows that port from the home network. A guest Wi-Fi network may keep its
devices apart. Use a port from 1024 to 65535. If one is busy, change it in both the command and the
browser address.

- `--name gulpin` sets the starting name. Without it, the name is `Guest`. Anyone who joins can change
  the name they send under.
- `--key WORD` takes one word of up to 128 UTF-8 bytes, without spaces or control characters.
- `--allow 192.168.1.21,192.168.1.22` lets only those two IPv4 addresses in. Give the addresses of
  the devices that will visit, including the host if you want to visit from there too. Check the list
  if your router gives a device a new address.
- With both options a visitor needs **both** a listed address and the key. With neither, anyone on the
  home network who can reach the room can read and post. The server listens only at the address given.
  The special address `0.0.0.0` listens on all interfaces. Use the host’s actual address to visit.

## From a Linux terminal

Build Chat with `./build/forge chat` on the other Linux computer too. For the room above, on noggin you could run

```sh
./build/chat send http://192.168.1.20:8090 --from noggin --key your-room-word "Ready for the next clip"
printf 'First line\nSecond line\n' | ./build/chat send http://192.168.1.20:8090 --from noggin --key your-room-word -
./build/chat read http://192.168.1.20:8090 --key your-room-word --last 2
```

Leave out `--key your-room-word` for a room without a key. A successful send is quiet. A single
`-` reads standard input to its end. Put `--` before a quoted message that starts with a dash.
You can use the computer’s name in place of its IPv4 address if your network knows that name.

`read` prints the saved messages in order, oldest first. `--last 2` gives only the last two.
For example, if both arrived at 9:05 in the morning, you would see

```text
[09:05] noggin: Ready for the next clip
[09:05] noggin: First line
Second line
```

`./build/chat --help` or `-h` prints the commands. Success returns 0, a bad command or invalid
message returns 2, and a connection, access or file problem returns 1. If the connection breaks
during a send, read the room before trying again. The message might already be there.

## What stays in the file

Choose a new file in a private folder. Chat creates it and saves the latest **500 messages** as JSON.
Each send replaces the file in one step before Chat confirms the send. A full room drops the oldest
message. Use one server per file and stop it before moving or editing the file. If Chat reports that
the file changed, check the file before restarting. If it cannot read an existing room, it leaves the
file alone. Choose another name to start fresh.

Names take up to 40 bytes on one line. Messages take up to 4,096 bytes. A letter with an accent or an
emoji may use several bytes. Chat checks these limits in UTF-8, trims spaces, tabs and line breaks at
the ends, and refuses a blank name or message. Tabs and line breaks inside a message stay. A browser’s
paired carriage return and newline count as one line break. Other control characters and text direction
overrides are refused. Links and code appear as text you can copy.

## For scripts

Use the same host and port. In a room with a key, send the HTTP header `X-Chat-Key: your-room-word`
on every request. A missing or wrong key gets 403.

- `GET /messages.json` gives a JSON list, oldest first. Save the last `id` and ask for
  `GET /messages.json?after=17` to get only retained messages numbered above 17. An empty list
  means there are none. Numbers keep increasing across restarts.
- `POST /send` takes `application/json` or `application/x-www-form-urlencoded` with a content length.
  Send `{"from":"noggin","message":"Tea & toast"}` or `from=noggin&message=Tea+%26+toast` in the
  body. Leave out `from` to use the room’s starting name. A successful post returns
  `303 See Other` with `Location: /?from=noggin`. A bad message gets 400.

One entry in the list looks like this.

```json
{"id":17,"time":"2026-12-28 09:05:00","from":"noggin","message":"Tea & toast"}
```
