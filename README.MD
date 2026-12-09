# Creative Coding: Dear Data 100

A Processing sketch that shows when I listen to music the most during the week. Every song played from my YouTube Music history becomes a glowing circle, and the places where lots of circles overlap like a heatmap to show my busiest listening times. You can use your mouse to hover over the circles to see what song was played and at what date and time. The sketch will also say the key binds and their functions.

## The data
- Source: my YouTube Music listening history, saved into a CSV file
- Period: 20 October to 3 November 2026 (15 days)
- Size: 121 plays
- Fields used: date, time, track title and artist. There is also a genre column, which I haven't used in the sketch
- Music only: I left out everything else I watched on YouTube

Because the data covers about two weeks, the sketch groups plays by day of the week. For example, the Tuesday row holds three different Tuesdays.

## The sketch
Each play is one object of the Play class, so there are 121 circles in total.

- Rows: the day of the week, Monday at the top and Sunday at the bottom
- Left to right: the time of day, from 00:00 to 24:00
- Glow: where circles overlap their light adds up, so the brightest areas are where I listen most
- Glow size: a track I replayed gets a bigger glow
- Small dot: marks the exact moment of each play. White means I heard it once and blue means it is a track I played more than once
- Interaction: hover over a dot to see the track name and time, click to replay the animation, and press `<` or `>` to change the glow size

## How to run
1. Install [Processing](https://processing.org/)
2. Open the ListeningHeat sketch ( ListeningHeatmap.pde, with Play.pde beside it)
3. Make sure listening_data.csv is in the same ListeningHeat as the ListeningHeatmap.pde and Play.pde
4. Press Run


## Files
- README.MD
- ListeningHeat
    - listening_data.csv
    - ListeningHeatmap.pde
    - Play.pde
