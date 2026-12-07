
# Creative Coding: Dear Data 100

A Processing sketch that shows when I listen to music during the week. Every play from my YouTube Music history becomes a glowing circle, and the places where lots of circles overlap shows when I've been playing music a lot.

## The data
<<<<<<< HEAD
- **Source:** my YouTube Music listening history, saved into a CSV file
- **Period:** 20 October to 3 November 2026 (15 days)
- **Size:** 120 plays
- **Fields used:** date, time, track title and artist. There is also a genre column, which I haven't used in the sketch
- **Music only:** I left out everything else I watched on YouTube

Because the data covers about two weeks, the sketch groups plays by day of the week. For example, the Tuesday row holds three different Tuesdays.
=======
- Source: my YouTube Music play history, exported to CSV (`data.csv`)
- Period: [start date] to [end date] (7 days)
- Observations: 120 plays (at least 100)
- Fields used: [timestamp, track title, artist]
- Music only: I excluded other YouTube watching from the dataset
>>>>>>> 91835e8d6aa4c97477182a2cbfbe9298df2acca6

## The sketch
Each play is one object of the `Play` class, so there are 120 circles in total.

- **Rows:** the day of the week, Monday at the top and Sunday at the bottom
- **Left to right:** the time of day, from 00:00 to 24:00
- **Glow:** where circles overlap their light adds up, so the brightest areas are where I listen most
- **Glow size:** a track I replayed gets a bigger glow
- **Small dot:** marks the exact moment of each play. White means I heard it once and blue means it is a track I played more than once
- **Interaction:** hover over a dot to see the track name and time, click to replay the animation, and press `<` or `>` to change the glow size

## How to run
1. Install [Processing](https://processing.org/)
2. Open the `ListeningHeat` sketch (`ListeningHeat.pde`, with `Play.pde` beside it)
3. Make sure `listening_data.csv` is in the sketch's `data` folder
4. Press Run

## Creativity (SCAMPER)
- **Substitute:** instead of a bar chart or line graph, each play is a soft light made from stacked see-through circles
- **Combine:** the day, the time of day and whether I replayed a track all appear in one picture
- **Adapt:** I borrowed the idea of a heat map, but the heat comes from circles overlapping and adding their light together, not from coloured squares
- **Modify:** replayed tracks get a bigger glow, and the circles fade in from left to right so each day builds up through its hours
- **Put to another use:** music history is usually used for recommendations. I used it to see the rhythm of my own days

## Files
<<<<<<< HEAD
- `listening_data.csv`: the plays the sketch reads. It has the day of the week (0 = Monday) and the minutes since midnight as plain numbers, worked out from my original date and time columns
- `music_history_data.csv`: my original data, with the date and time as exported
- `Plan.txt`: early notes and ideas for the project
=======
- `data.csv`: the listening data used by the sketch
- `music library songs.csv`: [what this is]
- `Plan.txt`: early planning and project ideas

A Processing sketch that visualises my YouTube Music listening history.



About:

I'm collecting data on how much music I listen to daily and when I listen to them. 
I collected the songs that I played and which time and date I played them in a csv file and created a processing sketch to visualise my plays for one specific week.








How to rea


How to run
Install Processing
Open [SketchName]/[SketchName].pde
Make sure the data file is in the sketch's data folder
Press Run






Ideas:

-Use the Youtube Music or Spotify music history and use that data to present how much music I listen everyday. The data will be exported from Youtube and Spotify. Limit it to 100 pieces of data.


>>>>>>> 91835e8d6aa4c97477182a2cbfbe9298df2acca6

## What I learned
- [Write two or three honest lines in your own words, for example what was hard, what surprised you in the data, or what you would change.]