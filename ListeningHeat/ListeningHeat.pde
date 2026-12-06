// Listening Heat
// Every play is a soft glowing circle. Rows are days of the week, the horizontal
// axis is time of day. Where circles overlap their light adds up, so the busiest
// listening times burn hotter (red -> orange -> yellow -> white).

ArrayList<Play> plays = new ArrayList<Play>();
String[] dayNames = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};

float leftM = 90, rightM = 50, topM = 100, bottomM = 80;
float rowH;
int startFrame = 0;
Play hovered = null;

void setup() {
  size(1100, 650);
  textFont(createFont("SansSerif", 14));
  rowH = (height - topM - bottomM) / 7.0;

  Table table = loadTable("music_history_data.csv", "header");
  println("Rows loaded: " + table.getRowCount());

  for (TableRow row : table.rows()) {
    // read columns by position (0 = date, 1 = time, 2 = title) so the BOM
    // at the start of the file can't break the "date" header name
    String dateStr = row.getString(0);   // e.g. 11/3/2026 (month/day/year)
    String timeStr = row.getString(1);   // e.g. 17:40:51
    String title   = row.getString(2);
    if (dateStr == null || timeStr == null) continue;

    String[] dmy = split(dateStr.trim(), '/');
    java.time.LocalDate date = java.time.LocalDate.of(int(dmy[2]), int(dmy[0]), int(dmy[1]));
    int day = date.getDayOfWeek().getValue() - 1;   // 0 = Monday

    String[] hms = split(timeStr.trim(), ':');
    float minutes = int(hms[0]) * 60 + int(hms[1]) + int(hms[2]) / 60.0;

    plays.add(new Play(day, minutes, title));
  }
  println("Plays created: " + plays.size());
}

void draw() {
  background(12, 8, 20);
  drawGrid();

  // additive blending: overlapping glows add together into "heat"
  blendMode(ADD);
  for (Play p : plays) {
    p.display();
  }
  blendMode(BLEND);

  // find the play closest to the mouse
  hovered = null;
  float best = 16;
  for (Play p : plays) {
    float d = dist(mouseX, mouseY, p.x, p.y);
    if (d < best) {
      best = d;
      hovered = p;
    }
  }

  drawTitle();
  if (hovered != null) drawTooltip(hovered);
}

void drawGrid() {
  stroke(255, 25);
  strokeWeight(1);
  fill(255, 140);
  textAlign(RIGHT, CENTER);
  textSize(14);
  for (int d = 0; d < 7; d++) {
    float y = topM + d * rowH + rowH / 2;
    line(leftM, y, width - rightM, y);
    text(dayNames[d], leftM - 16, y);
  }

  textAlign(CENTER, TOP);
  textSize(12);
  for (int h = 0; h <= 24; h += 3) {
    float x = map(h, 0, 24, leftM, width - rightM);
    stroke(255, 15);
    line(x, topM, x, height - bottomM);
    noStroke();
    fill(255, 140);
    text(nf(h % 24, 2) + ":00", x, height - bottomM + 12);
  }
}

void drawTitle() {
  noStroke();
  fill(255, 230);
  textAlign(CENTER, CENTER);
  textSize(22);
  text("When do I listen to music?", width / 2, 36);
  textSize(12);
  fill(255, 140);
  text(plays.size() + " plays  |  brighter = more listening  |  click to replay", width / 2, 64);
}

void drawTooltip(Play p) {
  String t = p.title + "  (" + dayNames[p.day] + " " + p.timeString() + ")";
  textSize(14);
  textAlign(CENTER, CENTER);
  float w = textWidth(t) + 24;
  float bx = constrain(mouseX, w / 2 + 10, width - w / 2 - 10);
  float by = max(mouseY - 30, 20);
  noStroke();
  fill(0, 200);
  rect(bx - w / 2, by - 14, w, 28, 6);
  fill(255);
  text(t, bx, by);
}

void mousePressed() {
  startFrame = frameCount;   // replay the fade-in
}

// ---------------------------------------------------------------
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
