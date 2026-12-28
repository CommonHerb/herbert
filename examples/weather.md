# Herbert weather

A station observation and a forecast from the US weather service, as sentences to read on the air.

```sh
./build/forge weather
./build/weather https://api.weather.gov/stations/KNYC/observations/latest https://api.weather.gov/gridpoints/OKX/33,37/forecast
./build/weather examples/weather_now.json examples/weather_forecast.json
```

In New York the saved files give these lines. The time is that of the clock where you are.

```text
It was 48 degrees and mostly cloudy at Mercer County Airport at 5:53 PM.
Tonight: chance light snow, with a low near 31 and a 40 percent chance of rain or snow.
Wednesday: mostly sunny, with a high near 44.
```

Give the latest observation first and the forecast second. Each can be an address beginning with
`https://` or `http://`, or a saved file. The two example files use the format of `api.weather.gov`
(`/stations/STATION/observations/latest` and `/gridpoints/OFFICE/X,Y/forecast`).
[web.page_json](../lib/README.md#webherb) allows 30 seconds per address and reports a failure by name.
Only HTTPS checks the site's identity and encrypts the connection.

What the station did not
measure is `null` there and is left out of the sentence, and so is an empty word for the sky. The observation is in
Celsius, 8.9 here, and is turned into whole degrees Fahrenheit in one rounding, a half going up: 2.4999999 is 36.49999982
and so 36. That holds for a number with up to 16 places behind its point. One with more is first rounded to 16. At 922.3373
degrees and more, above zero or below, it is no weather and stops the program.

`./build/forge player` holds the program to the page above, to one without a word for the sky, to degrees close under a half, and to that limit.
