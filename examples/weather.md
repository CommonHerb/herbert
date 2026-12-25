# Herbert weather

Two files of the US weather service, as sentences to read on the air.

```sh
make weather
./build/weather examples/weather_now.json examples/weather_forecast.json
```

In New York it prints this. The time is that of the clock where you are.

```text
It was 48 degrees and mostly cloudy at Mercer County Airport at 5:53 PM.
Tonight: chance light snow, with a low near 31 and a 40 percent chance of rain or snow.
Wednesday: mostly sunny, with a high near 44.
```

The first file is a station's latest observation, the second a place's forecast, saved beforehand from `api.weather.gov`
(`/stations/STATION/observations/latest` and `/gridpoints/OFFICE/X,Y/forecast`): Herbert does not fetch pages yet. The two
in this folder are made up in that form, and no file of the service itself has been tried. What the station did not
measure is `null` there and is left out of the sentence, and so is an empty word for the sky. The observation is in
Celsius, 8.9 here, and is turned into whole degrees Fahrenheit in one rounding, a half going up: 2.4999999 is 36.49999982
and so 36. That holds for a number with up to 16 places behind its point; one with more is first rounded to 16. At 922.3373
degrees and more, above zero or below, it is no weather and stops the program.

`weather.herb` is 27 lines of code on [the everyday library](../lib/README.md#the-everyday-library). `make player` holds it
to the page above, to one without a word for the sky, to degrees close under a half, and to that limit.
