// Play.pde
// One object per play. It holds the data for a single track listen and
// knows how to work out its own position and draw itself.
// (Variables like leftM, rowH and startFrame live in the main ListeningHeat tab.)

class Play {
  int day;          // 0 = Monday ... 6 = Sunday
  float minutes;    // minutes since midnight
  String title;
  float x, y;       // position on screen
  float radius;
  int delay;        // frames before this circle starts to appear

  Play(int day, float minutes, String title) {
    this.day = day;
    this.minutes = minutes;
    this.title = title;

    x = map(minutes, 0, 1440, leftM, width - rightM);
    y = topM + day * rowH + rowH / 2 + random(-rowH * 0.18, rowH * 0.18);  // small jitter
    radius = random(26, 40);
    delay = int(random(0, 150));
  }

  void display() {
    float grow = constrain((frameCount - startFrame - delay) / 40.0, 0, 1);
    if (grow <= 0) return;

    noStroke();
    // stack a few circles, big and faint to small and strong, for a soft glow
    for (int i = 0; i < 6; i++) {
      float f = 1 - i / 6.0;
      fill(255, 70, 15, 9 + i * 3);
      ellipse(x, y, radius * 2 * f * grow, radius * 2 * f * grow);
    }
    if (this == hovered) {
      fill(255, 255, 255, 120);
      ellipse(x, y, 6, 6);
    }
  }

  String timeString() {
    int h = int(minutes / 60);
    int m = int(minutes % 60);
    return nf(h, 2) + ":" + nf(m, 2);
  }
}
