# Herbert headlines

The newest stories of your news feeds on a phone, each to be tapped and read. The program runs on your computer; a phone
on the same home or office network shows its page, which looks again by itself once a minute.

```sh
./build/forge headlines
./build/headlines 8080 https://feeds.npr.org/1001/rss.xml https://feeds.bbci.co.uk/news/rss.xml
```

It prints the address to open:

```text
open http://192.168.1.20:8080 on your phone
if it finds nothing: this computer's firewall must let port 8080 in from the home network
```

Choose a port from 1024 to 65535, or give `0` to let Linux pick a free port. Then give the feeds in any of the three
ways that feeds are written: RSS, Atom or JSON Feed. Each is read anew every five minutes. When one cannot be had, the
page says why and goes on showing the stories it had last:

```text
Not up to date: the site answered 503: it has a fault of its own, or is out of order for now
```

A phone waits while the program reads a feed. It gives each feed five seconds and allows up to 4 MiB
for the download and another 4 MiB for the unpacked text. It reuses the same web client. Herbert can
reclaim the previous stories once the new ones take their place.

A feed is a stranger's words. The page shows them letter for letter, a title cut after 200 of them, and makes a link only
of an address that begins with `http://` or `https://`. Nothing between the computer and the phone is encrypted: anybody on the same network can read it.
