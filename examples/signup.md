# Herbert signup

A sign-up sheet that people fill in on their phones, and that a spreadsheet opens.

```sh
./build/forge signup
./build/signup christmas.csv 8080 Thursday Friday Saturday
```

Choose a port from 1024 to 65535, or use `0` to let Linux pick one. The program prints the address to open on a phone on the same network. Who signs up gives a name, ticks the days and may
leave a note. Each day that was ticked is a row of the file, which is written anew at every sign-up:

```text
day,name,note
Thursday,Di,after 5
Saturday,Di,after 5
```

Who leaves the name out, or ticks no day, is asked for it and nothing is written. When the file is there already, the
program goes on with what is in it. The sheet takes 500 rows, a name 80 letters and a note 200. A spreadsheet works out
what begins with `=`, `+`, `-` or `@`. A name or a note that begins so gets a `'` in front, so that nobody can send you a
formula. Everybody on the same network can open the page, sign up and read who did. Nothing on
the way is encrypted. When a phone finds nothing at the address, this computer's firewall must let the port in from the
home network.
