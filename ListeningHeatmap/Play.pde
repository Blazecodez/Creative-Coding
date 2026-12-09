// Play.pde
// One object per play. It holds the data for a single track listen and
// knows how to work out its own position and draw itself.
// (Variables like leftM, rowH and glowScale live in the main ListeningHeatmap tab.)

class Play {
  int day;            // 0 = Monday ... 6 = Sunday
  float minutes;      // minutes since midnight
  String title;       // track title
  String genre;       // track genre
  int repeats = 1;    // how many times this track appears in the data
  PVector position;   // where it is drawn on the canvas
  float radius;       // glow size - bigger for tracks I replayed
  int delay;          // frames before this circle starts to appear

  // builds a Play from one row of the data
    Play(int d, String time, String t, String g) {
    day = d;
    String[] timeParts = split(time, ':');
    minutes = int(timeParts[0]) * 60 + int(timeParts[1]);
    title = t;
    genre = g;
    radius = 26;

    // time of day sets x, the day of the week sets the row (y) with a little jitter:
    float x = map(minutes, 0, 1440, leftM, width - rightM);
    float y = topM + day * rowH + rowH / 2 + random(-rowH * 0.18, rowH * 0.18);
    position = new PVector(x, y);

    // earlier in the day appears first, so each day plays out left to right:
    delay = int(map(minutes, 0, 1440, 0, 150));
  }

  // called from setup() once the number of replays is known:
  void setRepeats(int n) {
    repeats = n;
    radius = map(constrain(n, 1, 6), 1, 6, 26, 55);
  }

  // how far through its fade-in this play is (0 to 1):
  float growth() {
    return constrain((frameCount - startFrame - delay) / 40.0, 0, 1);
  }

  // the soft glow (drawn while additive blending is on):
  void display() {
    float grow = growth();
    if (grow <= 0) return;

    noStroke();
    // stack a few circles, big and faint to small and strong, for a soft glow
    for (int i = 0; i < 6; i++) {
      float f = 1 - i / 6.0;
      fill(255, 70, 15, 9 + i * 3);
      circle(position.x, position.y, radius * 2 * f * grow * glowScale);
    }
  }

  // the small dot at the exact time of the play (drawn after the glows):
  void displayDot() {
    if (growth() < 0.5) return;

    // colour the dot by genre if G is pressed, or blue if it was replayed, or white if it was played once:
    noStroke();
        if (showGenre) {
      fill(genreColor(genre));     // colour by genre when G is pressed
    } else if (repeats > 1) {
      fill(80, 200, 255, 230);     // blue = a track played more than once
    } else {
      fill(255, 255, 255, 220);    // white = played once
    }
    
    circle(position.x, position.y, 5);
   
    // if this is the hovered song, draw a white ring around it:
    if (this == hovered) {
      noFill();
      stroke(255);
      strokeWeight(1.5);
      circle(position.x, position.y, 14);
    }
  }
  // turns minutes back into hh:mm for the tooltip
  String timeString() {
    int h = int(minutes / 60);
    int m = int(minutes % 60);
    return nf(h, 2) + ":" + nf(m, 2);
  }
}
